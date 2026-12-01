import 'package:flutter_test/flutter_test.dart';
import 'package:adriel_portfolio/services/firebase_service.dart';

void main() {
  test(
      'education sorts ongoing first, then most recent graduation and start date',
      () {
    const early = EducationEntry(
        school: 'A',
        degree: 'School',
        level: 'Completed',
        startYear: 2010,
        endYear: 2016);
    const later = EducationEntry(
        school: 'B',
        degree: 'School',
        level: 'Completed',
        startYear: 2016,
        endYear: 2025);
    const ongoing = EducationEntry(
        school: 'C', degree: 'College', level: 'Current', startYear: 2025);
    final entries = [early, ongoing, later]..sort(EducationEntry.compareNewest);
    expect(entries.map((e) => e.school).toList(), ['C', 'B', 'A']);
    expect(ongoing.period, '2025 – Ongoing');
    expect(later.period, '2016 – 2025');
  });
}
