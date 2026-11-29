import 'dart:convert';

import 'package:flutter/foundation.dart'; // compute لفك JSON بعيدًا عن الخيط الرئيسي
import 'package:flutter/services.dart';

class Hadith {
  final int number;
  final String text;
  final String? takhrij;
  final String? book;
  const Hadith(this.number, this.text, this.takhrij, this.book);
}

class HadithBook {
  final String title;
  final String author;
  final List<Hadith> hadiths;
  const HadithBook(this.title, this.author, this.hadiths);
}

class DhikrItem {
  final int n;
  final String text;
  final int repeat;
  final List<String> notes;
  const DhikrItem(this.n, this.text, this.repeat, this.notes);
}

class DhikrSection {
  final int id;
  final String title;
  final List<DhikrItem> items;
  final List<String> sectionNotes;
  const DhikrSection(this.id, this.title, this.items, this.sectionNotes);
}

class ContentData {
  static final Map<String, HadithBook> _books = {};
  static List<DhikrSection>? _adhkar;

  static const featuredAdhkar = [
    'أذكار الصباح',
    'أذكار المساء',
    'أذكار الاستيقاظ من النوم',
    'أذكار النوم',
  ];

  static const _combinedId = 29;
  static const _morningOnly = {22};
  static const _eveningOnly = {24};

  static const _eveningText = {
    4: 'أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، ربِّ أسألك خير ما في هذه الليلة وخير ما بعدها وأعوذ بك من شر ما في هذه الليلة وشر ما بعدها، ربِّ أعوذ بك من الكسل وسوء الكبر، ربِّ أعوذ بك من عذابٍ في النار وعذابٍ في القبر',
    5: 'اللهم بك أمسينا، وبك أصبحنا، وبك نحيا وبك نموت، وإليك المصير',
    16: 'أمسينا وأمسى الملك لله رب العالمين، اللهم إني أسألك خير هذه الليلة: فتحها، ونصرها، ونورها، وبركتها، وهداها، وأعوذ بك من شر ما فيها وشر ما بعدها',
  };

  static final _eveningNote = RegExp(r'^وإذا أمس[يى]');

  static String _morningText(DhikrItem i) {
    if (i.n == 4 || i.n == 5) {
      final cut = i.text.indexOf('وإذا أمسي');
      if (cut > 0) return i.text.substring(0, cut).trim();
    }
    return i.text;
  }

  static String _eveningTextOf(DhikrItem i) {
    final fixed = _eveningText[i.n];
    if (fixed != null) return fixed;
    return switch (i.n) {
      7 => i.text.replaceFirst('أصبحت', 'أمسيت'),
      8 => i.text.replaceFirst('ما أصبح بي', 'ما أمسى بي'),
      17 => i.text.replaceFirst('أصبحنا', 'أمسينا'),
      _ => i.text,
    };
  }

  static List<DhikrSection> _splitMorningEvening(List<DhikrSection> all) {
    final out = <DhikrSection>[];
    for (final s in all) {
      if (s.id != _combinedId) {
        out.add(s);
        continue;
      }
      List<String> notesOf(DhikrItem i) => i.notes.where((n) => !_eveningNote.hasMatch(n)).toList();
      final morning = [
        for (final i in s.items)
          if (!_eveningOnly.contains(i.n)) DhikrItem(i.n, _morningText(i), i.repeat, notesOf(i)),
      ];
      final evening = [
        for (final i in s.items)
          if (!_morningOnly.contains(i.n)) DhikrItem(i.n, _eveningTextOf(i), i.repeat, notesOf(i)),
      ];
      out.add(DhikrSection(s.id, 'أذكار الصباح', morning, s.sectionNotes));
      out.add(DhikrSection(s.id + 1000, 'أذكار المساء', evening, s.sectionNotes));
    }
    return out;
  }

  static Future<HadithBook> hadithBook(String file) async {
    final cached = _books[file];
    if (cached != null) return cached;
    final json = await compute(_decode, await rootBundle.loadString('assets/islami/$file')); // فك JSON في isolate
    final meta = json['meta'] as Map<String, dynamic>;
    final list = (json['hadiths'] as List).cast<Map<String, dynamic>>().map((h) => Hadith(
          h['number'] as int,
          h['text'] as String,
          h['takhrij'] as String?,
          h['book'] as String?,
        ));
    final book = HadithBook(meta['title'] as String, meta['author'] as String, list.toList());
    _books[file] = book;
    return book;
  }

  static Future<List<DhikrSection>> adhkar() async {
    if (_adhkar != null) return _adhkar!;
    final json = await compute(_decode, await rootBundle.loadString('assets/islami/hisn_almuslim.json')); // فك JSON في isolate
    final sections = (json['sections'] as List).cast<Map<String, dynamic>>().map((s) {
      final items = (s['items'] as List).cast<Map<String, dynamic>>().map((i) => DhikrItem(
            i['n'] as int,
            i['text'] as String,
            (i['repeat'] as num?)?.toInt() ?? 1,
            ((i['notes'] as List?) ?? []).cast<String>(),
          ));
      return DhikrSection(
        s['id'] as int,
        s['title'] as String,
        items.toList(),
        ((s['footnotes_unmapped'] as List?) ?? []).cast<String>(),
      );
    }).toList();
    _adhkar = _splitMorningEvening(sections);
    return _adhkar!;
  }
}

Map<String, dynamic> _decode(String raw) => jsonDecode(raw) as Map<String, dynamic>; // فك JSON (دالة عليا لتعمل في isolate)
