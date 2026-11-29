import 'package:cloud_firestore/cloud_firestore.dart';

enum JuzStatus { free, reading, done }

JuzStatus juzStatusFrom(String? v) => JuzStatus.values.firstWhere(
      (s) => s.name == v,
      orElse: () => JuzStatus.free,
    );

class Halqa {
  final String id;
  final String name;
  final String ownerId;
  final String inviteCode;
  final int juzPerMember;
  final int khatmaNumber;
  final int doneCount;
  final int memberCount;
  final DateTime? targetDate;
  final DateTime? createdAt;

  const Halqa({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.inviteCode,
    required this.juzPerMember,
    required this.khatmaNumber,
    required this.doneCount,
    required this.memberCount,
    this.targetDate,
    this.createdAt,
  });

  double get progress => doneCount / 30;

  factory Halqa.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Halqa(
      id: doc.id,
      name: d['name'] as String? ?? '',
      ownerId: d['ownerId'] as String? ?? '',
      inviteCode: d['inviteCode'] as String? ?? '',
      juzPerMember: (d['juzPerMember'] as num?)?.toInt() ?? 3,
      khatmaNumber: (d['khatmaNumber'] as num?)?.toInt() ?? 1,
      doneCount: (d['doneCount'] as num?)?.toInt() ?? 0,
      memberCount: (d['memberCount'] as num?)?.toInt() ?? 0,
      targetDate: (d['targetDate'] as Timestamp?)?.toDate(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

class JuzSlot {
  final int number;
  final JuzStatus status;
  final String? assigneeId;
  final String? assigneeName;
  final int? lastPage;

  const JuzSlot({
    required this.number,
    required this.status,
    this.assigneeId,
    this.assigneeName,
    this.lastPage,
  });

  factory JuzSlot.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return JuzSlot(
      number: (d['number'] as num?)?.toInt() ?? int.parse(doc.id),
      status: juzStatusFrom(d['status'] as String?),
      assigneeId: d['assigneeId'] as String?,
      assigneeName: d['assigneeName'] as String?,
      lastPage: (d['lastPage'] as num?)?.toInt(),
    );
  }
}

class HalqaMember {
  final String uid;
  final String displayName;
  final List<int> juz;

  const HalqaMember({required this.uid, required this.displayName, required this.juz});

  factory HalqaMember.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return HalqaMember(
      uid: doc.id,
      displayName: d['displayName'] as String? ?? '',
      juz: ((d['juz'] as List?) ?? const []).map((e) => (e as num).toInt()).toList(),
    );
  }
}
