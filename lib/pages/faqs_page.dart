import 'package:flutter/material.dart';
import '../services/faq_categories.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';
import '../widgets/portfolio_layout.dart';
import '../widgets/portfolio_stream_builder.dart';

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
  Widget build(BuildContext context) => AnimatedPageWrapper(
        child: PortfolioStreamBuilder<List<FaqEntry>>(
          streamFactory: FirebaseService.faqsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const SafeArea(child: ContentState(error: true));
            }
            if (!snapshot.hasData) {
              return const SafeArea(child: PageSkeleton());
            }
            final items = snapshot.data!;
            final matches = filterFaqs(items, query: _query);
            final groups = faqCategoryNames(matches);
            final results = [
              for (final group in groups)
                ...filterFaqs(matches, category: group),
            ];
            final showSearch = items.length >= 8 || _query.isNotEmpty;
            return CustomScrollView(slivers: [
              SliverToBoxAdapter(
                  child: SizedBox(height: MediaQuery.paddingOf(context).top)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(PortfolioLayout.margin(context),
                    64, PortfolioLayout.margin(context), 0),
                sliver: SliverToBoxAdapter(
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
                                setState(() => _query = value),
                            decoration: InputDecoration(
                                labelText: 'Search FAQs',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _search.clear();
                                          setState(() => _query = '');
                                        }))),
                        const SizedBox(height: 16),
                      ],
                      if (items.isNotEmpty) ...[
                        Semantics(
                            liveRegion: true,
                            child: Text(
                                '${results.length} ${results.length == 1 ? 'question' : 'questions'}',
                                style: const TextStyle(color: AppTheme.grey))),
                        const SizedBox(height: 16),
                      ],
                      if (results.isEmpty)
                        Text(
                            items.isEmpty
                                ? 'No frequently asked questions yet.'
                                : 'No matching FAQs. Try another search.',
                            style: const TextStyle(color: AppTheme.grey)),
                    ])),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(PortfolioLayout.margin(context), 0,
                    PortfolioLayout.margin(context), 80),
                sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                  final entry = results[index];
                  final newGroup = index == 0 ||
                      results[index - 1].category.toLowerCase() !=
                          entry.category.toLowerCase();
                  return Column(
                      key: ValueKey(entry.docId ?? entry.question),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (newGroup)
                          Padding(
                            padding: EdgeInsets.only(
                                top: index == 0 ? 12 : 28, bottom: 16),
                            child: Semantics(
                              header: true,
                              child: Text(entry.category,
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.white)),
                            ),
                          ),
                        _FaqCard(faq: entry),
                      ]);
                }, childCount: results.length)),
              ),
              SliverToBoxAdapter(
                  child:
                      SizedBox(height: MediaQuery.paddingOf(context).bottom)),
            ]);
          },
        ),
      );
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.faq});
  final FaqEntry faq;

  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(14)),
          child: ExpansionTile(
            key: PageStorageKey(faq.docId ?? faq.question),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 16),
            iconColor: AppTheme.accent,
            collapsedIconColor: AppTheme.grey,
            title: Text(faq.question,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.white)),
            children: [
              Align(
                  alignment: Alignment.centerLeft,
                  child: Text(faq.answer,
                      style: const TextStyle(
                          fontSize: 15, height: 1.5, color: AppTheme.grey)))
            ],
          ),
        ),
      );
}
