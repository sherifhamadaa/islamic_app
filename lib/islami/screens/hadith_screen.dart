import 'package:flutter/material.dart';

import '../data/content_data.dart';
import '../theme.dart';

class HadithScreen extends StatelessWidget {
  const HadithScreen({super.key});

  static const books = [
    ('nawawi40.json', 'الأربعون النووية', '٤٢ حديثاً · الإمام النووي'),
    ('riyad_assalihin.json', 'رياض الصالحين', '١٨٩٦ حديثاً · الإمام النووي'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الحديث')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          FutureBuilder<HadithBook>(
            future: ContentData.hadithBook('nawawi40.json'),
            builder: (context, snap) {
              final b = snap.data;
              if (b == null) return SizedBox(height: 160);
              final h = b.hadiths[(DateTime.now().difference(DateTime(2026)).inDays) % b.hadiths.length];
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('حديث اليوم', style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w600, fontSize: 13)),
                SizedBox(height: 8),
                Text(h.text,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: Islami.naskh, fontSize: 21, height: 1.8, color: Islami.emerald)),
                if (h.takhrij != null)
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(h.takhrij!, style: TextStyle(fontSize: 13, color: Islami.ink3)),
                  ),
                TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => HadithReader(book: b, initial: b.hadiths.indexOf(h)))),
                  child: Text('اقرأ الحديث كامل'),
                ),
              ]);
            },
          ),
          Divider(height: 28),
          Text('الكتب', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          SizedBox(height: 8),
          for (final (file, title, sub) in books)
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Card2(
                onTap: () async {
                  final b = await ContentData.hadithBook(file);
                  if (context.mounted) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => HadithList(book: b)));
                  }
                },
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 52,
                    decoration: BoxDecoration(color: Islami.emerald, borderRadius: BorderRadius.circular(8)),
                    alignment: Alignment.center,
                    child: Icon(Icons.menu_book_rounded, color: Islami.goldSoft),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      Text(sub, style: TextStyle(fontSize: 12, color: Islami.ink3)),
                    ]),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class HadithList extends StatelessWidget {
  const HadithList({super.key, required this.book});

  final HadithBook book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: ListView.separated(
        itemCount: book.hadiths.length,
        separatorBuilder: (_, __) => Divider(height: 1, indent: 16, endIndent: 16),
        itemBuilder: (context, i) {
          final h = book.hadiths[i];
          return ListTile(
            leading: Text(Islami.ar(h.number), style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w700)),
            title: Text(h.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14)),
            subtitle: h.book == null ? null : Text(h.book!, style: TextStyle(fontSize: 12, color: Islami.ink3)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HadithReader(book: book, initial: i))),
          );
        },
      ),
    );
  }
}

class HadithReader extends StatelessWidget {
  const HadithReader({super.key, required this.book, required this.initial});

  final HadithBook book;
  final int initial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: PageView.builder(
        controller: PageController(initialPage: initial),
        itemCount: book.hadiths.length,
        itemBuilder: (context, i) {
          final h = book.hadiths[i];
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(22, 12, 22, 32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('الحديث ${Islami.ar(h.number)}${h.book == null ? '' : ' · ${h.book}'}',
                  style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w600)),
              SizedBox(height: 12),
              Text(h.text, style: TextStyle(fontFamily: Islami.naskh, fontSize: 21, height: 1.9, color: Islami.ink)),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(color: Islami.sand, borderRadius: BorderRadius.circular(12)),
                child: Text(h.takhrij ?? 'التخريج غير متوفر في المصدر — يحتاج مراجعة',
                    style: TextStyle(fontSize: 13, color: Islami.ink2, height: 1.7)),
              ),
            ]),
          );
        },
      ),
    );
  }
}
