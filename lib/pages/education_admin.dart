import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';
import '../theme/portfolio_ux.dart';

class EducationAdminTab extends StatelessWidget {
  const EducationAdminTab({super.key});
  Future<void> _edit(BuildContext context, [EducationEntry? entry]) async {
    await showDialog<void>(
        context: context, builder: (_) => _EducationDialog(entry: entry));
  }

  Future<void> _delete(BuildContext context, EducationEntry entry) async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Remove education?'),
                content: Text(
                    '“${entry.school}” will be removed from the public timeline.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      style: PortfolioUx.destructiveStyle(),
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Remove education'))
                ]));
    if (confirmed != true || entry.docId == null) return;
    final error = await FirebaseService.removeEducation(entry.docId!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(error == null
              ? 'Education removed.'
              : 'Unable to remove: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<EducationEntry>>(
      stream: FirebaseService.educationStream(),
      builder: (context, snap) => ListView(
              padding: const EdgeInsets.all(24) + MediaQuery.paddingOf(context),
              children: [
                const SectionHeading(
                    label: 'MANAGE / EDUCATION',
                    title: 'Education timeline',
                    subtitle:
                        'Ongoing education first, then most recent completion dates.'),
                const SizedBox(height: 20),
                Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                        onPressed: () => _edit(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add education'))),
                const SizedBox(height: 20),
                if (snap.hasError)
                  const ContentState(error: true)
                else if (!snap.hasData)
                  const PageSkeleton()
                else if (snap.data!.isEmpty)
                  const ContentState()
                else
                  for (final e in snap.data!)
                    Card(
                        color: AppTheme.card,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.period,
                                      style: const TextStyle(
                                          color: AppTheme.accent)),
                                  const SizedBox(height: 6),
                                  Text(e.school,
                                      style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700)),
                                  Text('${e.degree} • ${e.level}',
                                      style: const TextStyle(
                                          color: AppTheme.grey)),
                                  Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                            tooltip: 'Edit education',
                                            onPressed: () => _edit(context, e),
                                            icon: const Icon(
                                                Icons.edit_outlined)),
                                        IconButton(
                                            tooltip: 'Remove education',
                                            onPressed: () =>
                                                _delete(context, e),
                                            icon: const Icon(
                                                Icons.delete_outline))
                                      ]),
                                ]))),
              ]));
}

class _EducationDialog extends StatefulWidget {
  final EducationEntry? entry;
  const _EducationDialog({this.entry});
  @override
  State<_EducationDialog> createState() => _EducationDialogState();
}

class _EducationDialogState extends State<_EducationDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController school, degree, level, start, end;
  late bool ongoing;
  bool saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    school = TextEditingController(text: e?.school);
    degree = TextEditingController(text: e?.degree);
    level = TextEditingController(text: e?.level);
    start = TextEditingController(text: e?.startYear.toString());
    end = TextEditingController(text: e?.endYear?.toString());
    ongoing = e?.endYear == null;
  }

  @override
  void dispose() {
    for (final c in [school, degree, level, start, end]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _year(String? v) {
    final n = int.tryParse(v ?? '');
    return n == null || n < 1900 || n > 2100
        ? 'Enter a year from 1900 to 2100'
        : null;
  }

  Widget _field(TextEditingController c, String label,
          {bool year = false, bool enabled = true}) =>
      Padding(
          padding: const EdgeInsets.only(bottom: PortfolioUx.fieldGap),
          child: TextFormField(
              controller: c,
              enabled: enabled,
              decoration: InputDecoration(labelText: label),
              keyboardType: year ? TextInputType.number : TextInputType.text,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: (v) => !enabled
                  ? null
                  : year
                      ? _year(v)
                      : v == null || v.trim().isEmpty
                          ? 'Required'
                          : null));
  Future<void> _save() async {
    if (saving || !_key.currentState!.validate()) return;
    final a = int.parse(start.text.trim());
    final b = ongoing ? null : int.parse(end.text.trim());
    if (b != null && b < a) {
      setState(() => error = 'End year must not be earlier than start year.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    final result = await FirebaseService.saveEducation(EducationEntry(
        docId: widget.entry?.docId,
        school: school.text.trim(),
        degree: degree.text.trim(),
        level: level.text.trim(),
        startYear: a,
        endYear: b));
    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Row(children: [
        Icon(Icons.check_circle_outline, color: PortfolioUx.success),
        SizedBox(width: 8),
        Expanded(child: Text('Education saved'))
      ])));
      Navigator.pop(context);
    } else {
      setState(() {
        saving = false;
        error = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          scrollable: true,
          title:
              Text(widget.entry == null ? 'Add education' : 'Edit education'),
          content: SizedBox(
              width: 440,
              child: Form(
                  key: _key,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _field(school, 'School / institution'),
                    _field(degree, 'Degree / strand / program'),
                    _field(level, 'Level / status'),
                    _field(start, 'Start year', year: true),
                    SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ongoing'),
                        value: ongoing,
                        onChanged:
                            saving ? null : (v) => setState(() => ongoing = v)),
                    _field(end, 'End year', year: true, enabled: !ongoing),
                    if (error != null)
                      Text(error!,
                          style: const TextStyle(color: Color(0xFFFF7777)))
                  ]))),
          actions: [
            TextButton(
                onPressed: saving ? null : () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: saving ? null : _save,
                child: Text(saving ? 'Saving…' : 'Save'))
          ]);
}
