import 'package:flutter/material.dart';
import '../services/rates_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';
import '../theme/portfolio_ux.dart';

class RatesAdminTab extends StatefulWidget {
  const RatesAdminTab({super.key});
  @override
  State<RatesAdminTab> createState() => _RatesAdminTabState();
}

class _RatesAdminTabState extends State<RatesAdminTab> {
  late final Stream<List<RateEntry>> _rates = RatesService.stream();
  bool _deleting = false;
  Future<void> _edit([RateEntry? entry]) async {
    await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _RateEditor(entry: entry));
  }

  Future<void> _remove(RateEntry entry) async {
    if (_deleting) return;
    final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Remove package?'),
                content: Text(
                    '“${entry.title}” will be removed from your public rates.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      style: PortfolioUx.destructiveStyle(),
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Remove package'))
                ]));
    if (!mounted || yes != true) return;
    setState(() => _deleting = true);
    try {
      await RatesService.remove(entry.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Package removed.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unable to remove: $e')));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<RateEntry>>(
      stream: _rates,
      builder: (context, snapshot) => ListView(
              padding: const EdgeInsets.all(24) + MediaQuery.paddingOf(context),
              children: [
                const SectionHeading(
                    label: 'MANAGE / RATES',
                    title: 'Rates & services',
                    subtitle:
                        'Add, edit or remove packages. Lower display order appears first in each category. Changes are published when saved.'),
                const SizedBox(height: 20),
                Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                        onPressed: snapshot.hasData &&
                                !snapshot.hasError &&
                                !_deleting &&
                                snapshot.data!.length < RatesService.maxEntries
                            ? () => _edit()
                            : null,
                        icon: const Icon(Icons.add),
                        label: const Text('Add package'))),
                const SizedBox(height: 20),
                if (snapshot.hasError)
                  const ContentState(error: true)
                else if (!snapshot.hasData)
                  const PageSkeleton()
                else if (snapshot.data!.isEmpty)
                  const ContentState()
                else
                  for (final category in RateEntry.categories) ...[
                    Text(category,
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 10),
                    for (final e
                        in snapshot.data!.where((e) => e.category == category))
                      Card(
                          color: AppTheme.card,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.title,
                                        style: const TextStyle(
                                            color: AppTheme.white,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700)),
                                    Text(e.price,
                                        style: const TextStyle(
                                            color: AppTheme.accent,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700)),
                                    Text(e.description),
                                    Text('Display order: ${e.order}'),
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          IconButton(
                                              tooltip: 'Edit package',
                                              onPressed: _deleting
                                                  ? null
                                                  : () => _edit(e),
                                              icon: const Icon(
                                                  Icons.edit_outlined)),
                                          IconButton(
                                              tooltip: 'Remove package',
                                              onPressed: _deleting
                                                  ? null
                                                  : () => _remove(e),
                                              icon: const Icon(
                                                  Icons.delete_outline))
                                        ]),
                                  ]))),
                    const SizedBox(height: 14),
                  ],
              ]));
}

class _RateEditor extends StatefulWidget {
  final RateEntry? entry;
  const _RateEditor({this.entry});
  @override
  State<_RateEditor> createState() => _RateEditorState();
}

class _RateEditorState extends State<_RateEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _price, _description, _order;
  late String _category;
  bool _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _title = TextEditingController(text: e?.title);
    _price = TextEditingController(text: e?.price);
    _description = TextEditingController(text: e?.description);
    _order = TextEditingController(text: (e?.order ?? 50).toString());
    _category = e?.category ?? RateEntry.web;
  }

  @override
  void dispose() {
    for (final c in [_title, _price, _description, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(TextEditingController c, String label, int limit,
          {int lines = 1, String? hint}) =>
      Padding(
          padding: const EdgeInsets.only(bottom: PortfolioUx.fieldGap),
          child: TextFormField(
              controller: c,
              enabled: !_saving,
              maxLength: limit,
              maxLines: lines,
              decoration: InputDecoration(labelText: label, hintText: hint),
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Required'
                  : v.trim().length > limit
                      ? 'Too long'
                      : null));
  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await RatesService.save(
          RateEntry(
              id: widget.entry?.id ?? RatesService.newId(),
              category: _category,
              title: _title.text.trim(),
              price: _price.text.trim(),
              description: _description.text.trim(),
              order: int.parse(_order.text.trim())),
          editing: widget.entry != null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Row(children: [
          Icon(Icons.check_circle_outline, color: PortfolioUx.success),
          SizedBox(width: 8),
          Expanded(child: Text('Package saved'))
        ])));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Unable to save: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !_saving,
      child: AlertDialog(
          scrollable: true,
          title: Text(widget.entry == null ? 'Add package' : 'Edit package'),
          content: SizedBox(
              width: 440,
              child: Form(
                  key: _form,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                            labelText: 'Service category'),
                        items: [
                          for (final c in RateEntry.categories)
                            DropdownMenuItem(value: c, child: Text(c))
                        ],
                        onChanged: _saving
                            ? null
                            : (v) {
                                if (v != null) setState(() => _category = v);
                              }),
                    const SizedBox(height: 12),
                    _field(_title, 'Package title', 100),
                    _field(_price, 'Displayed rate (PHP)', 60,
                        hint: 'From ₱6,000 / Email inquiry'),
                    _field(_description, 'Coverage / inclusions / details', 700,
                        lines: 4),
                    TextFormField(
                        controller: _order,
                        enabled: !_saving,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Display order'),
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          return n == null || n < 0 || n > 9999
                              ? 'Enter a number from 0 to 9999'
                              : null;
                        }),
                    if (_error != null)
                      Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(_error!,
                              style:
                                  const TextStyle(color: Color(0xFFFF7777)))),
                  ]))),
          actions: [
            TextButton(
                onPressed: _saving ? null : () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save & publish'))
          ]));
}
