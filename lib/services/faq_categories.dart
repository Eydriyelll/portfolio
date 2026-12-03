import 'firebase_service.dart';

/// Category names are derived from existing FAQ records, not a new collection.
/// Empty categories do not appear; older documents are assigned General.
List<String> faqCategoryNames(Iterable<FaqEntry> entries) {
  final names = <String, String>{};
  for (final entry in entries) {
    final name = FaqEntry.normalizeCategory(entry.category);
    names.putIfAbsent(name.toLowerCase(), () => name);
  }
  final result = names.values.toList();
  result.sort((a, b) {
    if (a.toLowerCase() == 'general') {
      return b.toLowerCase() == 'general' ? 0 : -1;
    }
    if (b.toLowerCase() == 'general') {
      return 1;
    }
    return a.toLowerCase().compareTo(b.toLowerCase());
  });
  return result;
}

List<FaqEntry> filterFaqs(Iterable<FaqEntry> entries,
    {String category = '', String query = ''}) {
  final term = query.trim().toLowerCase();
  final chosen = category.trim().toLowerCase();
  return entries.where((entry) {
    final name = FaqEntry.normalizeCategory(entry.category).toLowerCase();
    return (chosen.isEmpty || name == chosen) &&
        (term.isEmpty ||
            '${entry.question} ${entry.answer} $name'
                .toLowerCase()
                .contains(term));
  }).toList();
}
