import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beat_therapeutics_website/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('News.fromJson retains older article compatibility', () {
    final article = News.fromJson({
      'id': 'test-article', 'category': 'NEWS', 'date': '23 NOV 2026',
      'title': 'Example', 'summary': 'Example summary', 'headline': 'Example headline',
      'standfirst': 'Example standfirst', 'image': 'assets/news/example.jpg',
      'body': ['Paragraph one'], 'links': [{'label': 'Abstract', 'url': 'https://example.org/abstract'}],
    });
    expect(article.articleImage, isNull);
    expect(article.findings, isEmpty);
    expect(article.links.first['url'], 'https://example.org/abstract');
  });
  test('Approved publication, image split, bullets, links and order', () async {
    final raw = jsonDecode(await rootBundle.loadString('assets/content/news.json')) as List;
    final items = raw.map((e) => News.fromJson(e as Map<String, dynamic>)).toList();
    expect(items.map((e) => e.id), ['molecular-cancer-2026', 'ena-2026', 'school-of-startups-2026']);
    final n = items.first;
    expect(n.title, 'BBIT20 restores treatment sensitivity in resistant ovarian cancer models');
    expect(n.summary, 'New findings published in Molecular Cancer (Impact Factor: 42.2) highlight BBIT20’s ability to overcome therapeutic resistance.');
    expect(n.findings, hasLength(5));
    expect(n.image, 'assets/news/molecular_cancer_header.png');
    expect(n.articleImage, 'assets/news/molecular_cancer_full.png');
    expect(n.links.single['url'], 'https://doi.org/10.1186/s12943-026-02847-8');
    for (final article in items) {
      expect((await rootBundle.load(article.image)).lengthInBytes, greaterThan(0));
      if (article.articleImage != null) expect((await rootBundle.load(article.articleImage!)).lengthInBytes, greaterThan(0));
    }
  });
}
