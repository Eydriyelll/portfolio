import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';
import '../widgets/portfolio_layout.dart';

class FaqsPage extends StatefulWidget {
  const FaqsPage({super.key});
  @override
  State<FaqsPage> createState() => _FaqsPageState();
}

class _FaqsPageState extends State<FaqsPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPageWrapper(
      child: StreamBuilder<List<FaqEntry>>(
        stream: FirebaseService.faqsStream(),
        builder: (context, snap) {
          if (snap.hasError) return const ContentState(error: true);
          if (!snap.hasData) return const PageSkeleton();
          final faqs = snap.data ?? const <FaqEntry>[];
          final showSearch = faqs.length >= 8;
          final results = !showSearch || _query.isEmpty
              ? faqs
              : faqs
                  .where((faq) => '${faq.question} ${faq.answer}'
                      .toLowerCase()
                      .contains(_query))
                  .toList();
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: PortfolioLayout.margin(context), vertical: 64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                    label: 'FAQS',
                    title: 'FAQs',
                    subtitle: 'Questions I hear most often.'),
                const SizedBox(height: 24),
                if (showSearch) ...[
                  TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                    decoration: InputDecoration(
                      labelText: 'Search FAQs',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                if (faqs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border: Border.all(color: AppTheme.border),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('No frequently asked questions yet.',
                        style: TextStyle(color: AppTheme.grey, fontSize: 13)),
                  )
                else if (results.isEmpty)
                  const Text('No matching FAQs. Try another search.')
                else
                  ...results.asMap().entries.map((entry) => KeyedSubtree(
                        key:
                            ValueKey(entry.value.docId ?? entry.value.question),
                        child: _FaqCard(faq: entry.value, index: entry.key),
                      )),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  final FaqEntry faq;
  final int index;

  const _FaqCard({required this.faq, required this.index});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 14),
          iconColor: AppTheme.white,
          collapsedIconColor: AppTheme.grey,
          title: Text(
            faq.question,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.white,
            ),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                faq.answer,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.grey, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 80 * index), duration: 400.ms)
        .slideY(begin: 0.06, end: 0);
  }
}
