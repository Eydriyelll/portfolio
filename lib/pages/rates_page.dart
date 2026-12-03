import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/rates_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';
import '../widgets/portfolio_layout.dart';

class RatesPage extends StatefulWidget {
  const RatesPage({super.key});
  @override
  State<RatesPage> createState() => _RatesPageState();
}

class _RatesPageState extends State<RatesPage> {
  late final Stream<List<RateEntry>> _rates = RatesService.stream();
  @override
  Widget build(BuildContext context) => StreamBuilder<List<RateEntry>>(
      stream: _rates,
      builder: (context, snapshot) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                    horizontal: PortfolioLayout.margin(context), vertical: 48) +
                MediaQuery.paddingOf(context),
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeading(
                            label: 'SERVICES / RATES',
                            title: 'Rates',
                            subtitle:
                                'Website development and event photography. All rates are in Philippine pesos (PHP).'),
                        const SizedBox(height: 32),
                        if (snapshot.hasError)
                          const ContentState(error: true)
                        else if (!snapshot.hasData)
                          const PageSkeleton()
                        else if (snapshot.data!.isEmpty)
                          const ContentState()
                        else ...[
                          for (final category in RateEntry.categories)
                            if (snapshot.data!
                                .any((e) => e.category == category)) ...[
                              _RateGroup(
                                  category: category,
                                  entries: snapshot.data!
                                      .where((e) => e.category == category)
                                      .toList()),
                              const SizedBox(height: 32),
                            ],
                        ],
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text('Need a tailored quotation?',
                            style: TextStyle(
                                color: AppTheme.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        const Text(
                            'Final website quotations depend on the scope and integrations. Hosting, domain fees and maintenance are quoted separately unless included in the agreement. Event coverage beyond the listed packages is available by inquiry.'),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                            onPressed: () => context.go('/contact'),
                            icon: const Icon(Icons.mail_outline),
                            label: const Text('Get in touch')),
                      ],
                    ))),
          ));
}

class _RateGroup extends StatelessWidget {
  final String category;
  final List<RateEntry> entries;
  const _RateGroup({required this.category, required this.entries});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
              category == RateEntry.web
                  ? Icons.code_outlined
                  : Icons.camera_alt_outlined,
              color: AppTheme.accent),
          const SizedBox(width: 10),
          Expanded(
              child: Text(
                  category == RateEntry.web
                      ? 'Website & web application development'
                      : 'Event photography',
                  style: Theme.of(context).textTheme.headlineMedium))
        ]),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final count = PortfolioLayout.cards(context,
              phoneSpan: 4, tabletSpan: 4, desktopSpan: 4);
          final gap = PortfolioLayout.gutter(context);
          final width = (c.maxWidth - (count - 1) * gap) / count;
          return Wrap(spacing: gap, runSpacing: gap, children: [
            for (final entry in entries)
              SizedBox(width: width, child: _RateCard(entry: entry))
          ]);
        }),
      ]);
}

class _RateCard extends StatelessWidget {
  final RateEntry entry;
  const _RateCard({required this.entry});
  @override
  Widget build(BuildContext context) => HoverCard(
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(entry.title,
            style: const TextStyle(
                color: AppTheme.white,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Text(entry.price,
            style: const TextStyle(
                color: AppTheme.accent,
                fontSize: 26,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Text(entry.description,
            style: const TextStyle(color: AppTheme.grey, height: 1.6)),
        const SizedBox(height: 20),
        SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: () => context.go(Uri(
                        path: '/contact',
                        queryParameters: {
                          'service': entry.category,
                          'package': entry.title
                        }).toString()),
                child: const Text('Inquire about package'))),
      ]));
}
