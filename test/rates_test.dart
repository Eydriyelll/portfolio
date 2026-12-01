import 'package:flutter_test/flutter_test.dart';
import 'package:adriel_portfolio/services/rates_service.dart';

void main() {
  test(
      'starter catalog preserves agreed photography rates and suggested web rates',
      () {
    final entries = RateEntry.decode(null);
    final photos =
        entries.where((e) => e.category == RateEntry.photography).toList();
    expect(photos.map((e) => e.price), ['₱1,500', '₱3,000', 'Email inquiry']);
    expect(
        entries.where((e) => e.category == RateEntry.web).map((e) => e.price),
        ['From ₱6,000', 'From ₱12,000', 'From ₱35,000', 'Custom quotation']);
    expect(entries.map((e) => e.id).toSet().length, entries.length);
  });
  test('saved empty catalog never re-seeds starter packages', () {
    expect(RateEntry.decode({'items': []}), isEmpty);
  });
  test('saved rates round-trip and sort by display order', () {
    const a = RateEntry(
        id: 'a',
        category: RateEntry.web,
        title: 'A',
        price: 'Custom quotation',
        description: 'Details',
        order: 20);
    const b = RateEntry(
        id: 'b',
        category: RateEntry.web,
        title: 'B',
        price: '₱500',
        description: 'Details',
        order: 1);
    final decoded = RateEntry.decode({
      'items': [a.toMap(), b.toMap()]
    });
    expect(decoded.map((e) => e.id), ['b', 'a']);
    expect(decoded.last.toMap(), a.toMap());
  });
}
