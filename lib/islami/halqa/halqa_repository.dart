import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'halqa_models.dart';

class HalqaRepository {
  HalqaRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _halqas => _db.collection('halqas');
  CollectionReference<Map<String, dynamic>> get _invites => _db.collection('invites');

  String? get uid => _auth.currentUser?.uid;

  Future<User> ensureSignedIn([String? displayName]) async {
    final user = _auth.currentUser ?? (await _auth.signInAnonymously()).user!;
    if (displayName != null && displayName.isNotEmpty && user.displayName != displayName) {
      await user.updateDisplayName(displayName);
    }
    return user;
  }

  String _newCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<String> createHalqa({required String name, required String ownerName, required int juzPerMember}) async {
    final user = await ensureSignedIn(ownerName);
    if (juzPerMember < 1 || juzPerMember > 30) throw ArgumentError('juz-out-of-range'); // نرفض أي عدد خارج من ١ إلى ٣٠
    final ref = _halqas.doc();
    final code = _newCode();
    final batch = _db.batch();
    batch.set(ref, {
      'name': name,
      'ownerId': user.uid,
      'inviteCode': code,
      'juzPerMember': juzPerMember,
      'khatmaNumber': 1,
      'doneCount': 0,
      'memberCount': 0,
      'memberIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (var n = 1; n <= 30; n++) {
      batch.set(ref.collection('juz').doc('$n'), {'number': n, 'status': JuzStatus.free.name});
    }
    batch.set(_invites.doc(code), {'halqaId': ref.id});
    await batch.commit();
    await join(halqaId: ref.id, displayName: ownerName);
    return ref.id;
  }

  Future<String?> halqaIdForCode(String code) async {
    await ensureSignedIn();
    final snap = await _invites.doc(code.trim().toUpperCase()).get();
    return snap.data()?['halqaId'] as String?;
  }

  Future<List<int>> join({required String halqaId, required String displayName, int? extra}) async {
    final user = await ensureSignedIn(displayName);
    final halqaRef = _halqas.doc(halqaId);
    return _db.runTransaction<List<int>>((tx) async {
      final halqa = await tx.get(halqaRef);
      if (!halqa.exists) throw StateError('halqa-not-found');
      final memberRef = halqaRef.collection('members').doc(user.uid);
      final member = await tx.get(memberRef);
      final juzDocs = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (var n = 1; n <= 30; n++) {
        juzDocs.add(await tx.get(halqaRef.collection('juz').doc('$n')));
      }
      final mine = [
        for (final d in juzDocs)
          if (d.data()?['assigneeId'] == user.uid && d.data()?['status'] != JuzStatus.free.name)
            (d.data()!['number'] as num).toInt()
      ];
      final want = extra ?? (mine.isEmpty ? ((halqa.data()?['juzPerMember'] as num?)?.toInt() ?? 1) : 0);
      final claimed = <int>[];
      for (final d in juzDocs) {
        if (claimed.length >= want) break;
        if (d.data()?['status'] == JuzStatus.free.name) claimed.add((d.data()!['number'] as num).toInt());
      }
      if (mine.isEmpty && claimed.isEmpty) throw StateError('no-free-juz');
      for (final n in claimed) {
        tx.update(halqaRef.collection('juz').doc('$n'), {
          'status': JuzStatus.reading.name,
          'assigneeId': user.uid,
          'assigneeName': displayName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      final all = [...mine, ...claimed]..sort();
      if (member.exists) {
        tx.update(memberRef, {'displayName': displayName, 'juz': all});
      } else {
        tx.set(memberRef, {'displayName': displayName, 'juz': all, 'joinedAt': FieldValue.serverTimestamp()});
        tx.update(halqaRef, {
          'memberCount': FieldValue.increment(1),
          'memberIds': FieldValue.arrayUnion([user.uid]),
        });
      }
      return all;
    });
  }

  Future<void> markDone({required String halqaId, required int juz}) async {
    final me = _auth.currentUser!.uid;
    final halqaRef = _halqas.doc(halqaId);
    final juzRef = halqaRef.collection('juz').doc('$juz');
    await _db.runTransaction((tx) async {
      final snap = await tx.get(juzRef);
      final d = snap.data();
      if (d == null || d['assigneeId'] != me || d['status'] == JuzStatus.done.name) return;
      tx.update(juzRef, {'status': JuzStatus.done.name, 'updatedAt': FieldValue.serverTimestamp()});
      tx.update(halqaRef, {'doneCount': FieldValue.increment(1)});
    });
  }

  Stream<Halqa> watchHalqa(String halqaId) => _halqas.doc(halqaId).snapshots().map(Halqa.fromDoc);

  Stream<List<JuzSlot>> watchJuz(String halqaId) => _halqas
      .doc(halqaId)
      .collection('juz')
      .orderBy('number')
      .snapshots()
      .map((s) => s.docs.map(JuzSlot.fromDoc).toList());

  Stream<List<Halqa>> watchMyHalqas() {
    final me = _auth.currentUser?.uid;
    if (me == null) return const Stream.empty();
    return _halqas.where('memberIds', arrayContains: me).snapshots().map((s) => s.docs.map(Halqa.fromDoc).toList());
  }

  Future<void> startNextKhatma(String halqaId) async {
    final halqaRef = _halqas.doc(halqaId);
    final batch = _db.batch();
    for (var n = 1; n <= 30; n++) {
      batch.update(halqaRef.collection('juz').doc('$n'), {
        'status': JuzStatus.free.name,
        'assigneeId': null,
        'assigneeName': null,
      });
    }
    batch.update(halqaRef, {'doneCount': 0, 'khatmaNumber': FieldValue.increment(1)});
    await batch.commit();
  }

  Future<void> deleteHalqa(String halqaId) async { // حذف الحلقة بالكامل (لصاحبها فقط)
    final ref = _halqas.doc(halqaId); // مرجع الحلقة
    final snap = await ref.get(); // نقرأ الحلقة لنعرف كود الدعوة
    final data = snap.data(); // بياناتها
    if (data == null) return; // محذوفة بالفعل
    if (data['ownerId'] != uid) throw StateError('not-owner'); // لا يحذفها إلا صاحبها
    final members = await ref.collection('members').get(); // كل الأعضاء
    final batch = _db.batch(); // دفعة واحدة لتكون العملية كلها أو لا شيء
    for (var n = 1; n <= 30; n++) { // نحذف الأجزاء الثلاثين
      batch.delete(ref.collection('juz').doc('$n')); // حذف جزء
    } // نهاية الحلقة
    for (final m in members.docs) { // نحذف كل عضو
      batch.delete(m.reference); // حذف عضو
    } // نهاية الحلقة
    final code = data['inviteCode'] as String?; // كود الدعوة
    if (code != null && code.isNotEmpty) batch.delete(_invites.doc(code)); // نحذف الكود حتى لا يُستخدم
    batch.delete(ref); // وأخيرًا نحذف الحلقة نفسها
    await batch.commit(); // تنفيذ الدفعة
  } // نهاية الدالة
}
