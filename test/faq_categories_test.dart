import 'package:adriel_portfolio/services/faq_categories.dart';
import 'package:adriel_portfolio/services/firebase_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Legacy FAQ defaults to General', () {
    final faq = FaqEntry(question: 'Old question', answer: 'Old answer');
    expect(faq.category, 'General');
    expect(FaqEntry.normalizeCategory(null), 'General');
    expect(FaqEntry.normalizeCategory('  '), 'General');
  });
  test('Category names are normalized and deduplicated', () {
    final entries = [
      FaqEntry(question: 'A', answer: 'A', category: ' Web  Development '),
      FaqEntry(question: 'B', answer: 'B', category: 'web development'),
      FaqEntry(question: 'C', answer: 'C'),
    ];
    expect(faqCategoryNames(entries), ['General', 'Web Development']);
    expect(entries.first.category, 'Web Development');
  });
  test('Search and category filters compose and retain order', () {
    final entries = [
      FaqEntry(
          question: 'Website rates',
          answer: 'Ask for a quote',
          category: 'Web Development'),
      FaqEntry(
          question: 'Photo rates',
          answer: 'Ask for a quote',
          category: 'Photography'),
      FaqEntry(
          question: 'Hosting',
          answer: 'Ask for a quote',
          category: 'Web Development'),
    ];
    expect(filterFaqs(entries, category: 'web development', query: 'QUOTE'),
        [entries.first, entries.last]);
    expect(filterFaqs(entries, query: 'rates'), [entries.first, entries[1]]);
    expect(filterFaqs(entries, category: 'Photography', query: 'hosting'),
        isEmpty);
  });
}
