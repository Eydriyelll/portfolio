import 'package:cloud_firestore/cloud_firestore.dart';

class RateEntry {
  static const web = 'Web Development';
  static const photography = 'Photography';
  static const categories = [web, photography];
  final String id, category, title, price, description;
  final int order;
  const RateEntry(
      {required this.id,
      required this.category,
      required this.title,
      required this.price,
      required this.description,
      required this.order});

  factory RateEntry.fromMap(Map<String, dynamic> m) => RateEntry(
      id: m['id'] as String,
      category: m['category'] as String,
      title: m['title'] as String,
      price: m['price'] as String,
      description: m['description'] as String,
      order: m['order'] as int);
  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'title': title,
        'price': price,
        'description': description,
        'order': order
      };
  static int compare(RateEntry a, RateEntry b) {
    final order = a.order.compareTo(b.order);
    return order == 0 ? a.id.compareTo(b.id) : order;
  }

  // Initial catalog only. Once saved, the Firestore document is authoritative,
  // including a deliberately empty catalog. No writes occur on public visits.
  static const defaults = <RateEntry>[
    RateEntry(
        id: 'web-landing',
        category: web,
        title: 'Landing page',
        price: 'From ₱6,000',
        description:
            'Single-page responsive website for a brand, campaign or personal portfolio.',
        order: 10),
    RateEntry(
        id: 'web-business',
        category: web,
        title: 'Business website',
        price: 'From ₱12,000',
        description:
            'Multi-page responsive website for services, company information and inquiries.',
        order: 20),
    RateEntry(
        id: 'web-app',
        category: web,
        title: 'Custom web application',
        price: 'From ₱35,000',
        description:
            'Custom workflows, databases, dashboards and integrations, subject to scope.',
        order: 30),
    RateEntry(
        id: 'web-maintenance',
        category: web,
        title: 'Additional features & maintenance',
        price: 'Custom quotation',
        description:
            'New modules, updates and ongoing support, quoted according to requirements.',
        order: 40),
    RateEntry(
        id: 'photo-short',
        category: photography,
        title: 'Short event coverage',
        price: '₱1,500',
        description:
            'Up to 2 hours of event photography. RAW capture, full-resolution JPEG delivery, no manual editing.',
        order: 10),
    RateEntry(
        id: 'photo-standard',
        category: photography,
        title: 'Standard event coverage',
        price: '₱3,000',
        description:
            'Over 2 hours, up to 5 hours. RAW capture, full-resolution JPEG delivery, no manual editing.',
        order: 20),
    RateEntry(
        id: 'photo-extended',
        category: photography,
        title: 'Extended event coverage',
        price: 'Email inquiry',
        description:
            'More than 5 hours. Contact me for a quotation; photos only, RAW converted to JPEG.',
        order: 30),
  ];
  static List<RateEntry> decode(Map<String, dynamic>? data) {
    final entries = data == null
        ? defaults.toList()
        : (data['items'] as List)
            .map((m) => RateEntry.fromMap(Map<String, dynamic>.from(m as Map)))
            .toList();
    return entries..sort(compare);
  }
}

class RatesService {
  static const maxEntries = 40;
  static DocumentReference<Map<String, dynamic>> get _catalog =>
      FirebaseFirestore.instance.collection('settings').doc('rates');
  static String newId() =>
      FirebaseFirestore.instance.collection('settings').doc().id;
  static Stream<List<RateEntry>> stream() => _catalog
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => snapshot.exists || !snapshot.metadata.isFromCache)
      .map((snapshot) => RateEntry.decode(snapshot.data()));

  static Future<void> _change(
      List<RateEntry> Function(List<RateEntry>) change) async {
    await FirebaseFirestore.instance.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(_catalog);
      final entries = change(RateEntry.decode(snapshot.data()));
      if (entries.length > maxEntries) {
        throw StateError('Maximum $maxEntries packages.');
      }
      transaction
          .set(_catalog, {'items': entries.map((e) => e.toMap()).toList()});
    });
  }

  static Future<void> save(RateEntry entry, {required bool editing}) =>
      _change((entries) {
        final index = entries.indexWhere((e) => e.id == entry.id);
        if (editing && index < 0) {
          throw StateError('This package no longer exists.');
        }
        if (index >= 0) {
          entries[index] = entry;
        } else {
          entries.add(entry);
        }
        return entries;
      });
  static Future<void> remove(String id) =>
      _change((entries) => entries..removeWhere((e) => e.id == id));
}
