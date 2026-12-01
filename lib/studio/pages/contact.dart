import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../data/portfolio_data.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class StudioContact extends StatelessWidget {
  final ConsentService consent;
  final String? initialService;
  const StudioContact({super.key, required this.consent, this.initialService});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
          child: PageFrame(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            const SizedBox(height: 74),
            const SectionIntro(
                eyebrow: '05 / Contact',
                title: 'Tell me what\nyou’re imagining.',
                subtitle:
                    'Need a website, a custom workflow, or photography for your next event? Share the details and I’ll respond as soon as I can.'),
            const SizedBox(height: 35),
            LayoutBuilder(builder: (context, box) {
              final narrow = box.maxWidth < 850;
              final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Eyebrow('Direct contact'),
                          const SizedBox(height: 15),
                          Text('Prefer email?',
                              style:
                                  Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 10),
                          const Text(
                              'You can always reach out directly. No account needed.',
                              style: TextStyle(
                                  color: StudioPalette.muted, height: 1.6)),
                          const SizedBox(height: 18),
                          const SelectableText(StudioInfo.email,
                              style: TextStyle(
                                  color: StudioPalette.aqua,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          const SizedBox(height: 16),
                          StudioButton(
                              label: 'Open email app',
                              primary: false,
                              icon: Icons.mail_outline_rounded,
                              onTap: () => launchUrl(Uri(
                                  scheme: 'mailto', path: StudioInfo.email))),
                        ])),
                    const SizedBox(height: 16),
                    const GlassCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Eyebrow('Where I’m based'),
                          SizedBox(height: 12),
                          Row(children: [
                            Icon(Icons.location_on_outlined,
                                color: StudioPalette.violet, size: 19),
                            SizedBox(width: 9),
                            Expanded(
                                child: Text(StudioInfo.location,
                                    style: TextStyle(
                                        color: StudioPalette.text,
                                        fontWeight: FontWeight.w700)))
                          ]),
                          SizedBox(height: 12),
                          Text(
                              'For out-of-area photo coverage, transport is agreed before booking.',
                              style: TextStyle(
                                  color: StudioPalette.muted, height: 1.6)),
                        ])),
                  ]);
              final form = InquiryForm(initialService: initialService);
              if (narrow) {
                return Column(
                    children: [form, const SizedBox(height: 18), info]);
              }
              return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: form),
                    const SizedBox(width: 18),
                    Expanded(flex: 4, child: info),
                  ]);
            }),
            StudioFooter(consent: consent),
          ])));
}

/// Reusable form — can also be placed in showDialog for an inquiry modal.
/// Server verification, rate limiting and honeypot checks are handled by
/// /api/contact. No email tokens or API keys are shipped to the browser.
class InquiryForm extends StatefulWidget {
  final String? initialService;
  const InquiryForm({super.key, this.initialService});
  @override
  State<InquiryForm> createState() => _InquiryFormState();
}

class _InquiryFormState extends State<InquiryForm> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  final _website = TextEditingController(); // Honeypot: should remain empty.
  late final DateTime _opened = DateTime.now().toUtc();
  late String _service = widget.initialService ?? 'General inquiry';
  bool _sending = false;
  bool _sent = false;
  String? _error;
  static const _base =
      String.fromEnvironment('PUBLIC_API_BASE_URL', defaultValue: '/api');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final raw = '${_base.replaceAll(RegExp(r'/$'), '')}/contact';
      final uri = Uri.base.resolve(raw);
      final response = await http
          .post(uri,
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'name': _name.text.trim(),
                'email': _email.text.trim(),
                'service': _service,
                'message': _message.text.trim(),
                'website': _website.text,
                'openedAt': _opened.toIso8601String(),
              }))
          .timeout(const Duration(seconds: 18));
      if (response.statusCode == 200) {
        if (mounted) setState(() => _sent = true);
      } else {
        final body = jsonDecode(response.body);
        final error = body is Map ? body['error'] : null;
        throw Exception(error is String ? error : 'Could not send message.');
      }
    } catch (error) {
      if (mounted) setState(() => _error = 'Message not sent. $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Uri get _mailto =>
      Uri(scheme: 'mailto', path: StudioInfo.email, queryParameters: {
        'subject': 'Portfolio inquiry: $_service',
        'body':
            'Name: ${_name.text.trim()}\nEmail: ${_email.text.trim()}\n\n${_message.text.trim()}'
      });

  @override
  Widget build(BuildContext context) => GlassCard(
      child: _sent
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.mark_email_read_outlined,
                  color: StudioPalette.aqua, size: 48),
              const SizedBox(height: 15),
              Text('Message received.',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text(
                  'Thanks for reaching out. I’ll reply using the email you provided.',
                  style: TextStyle(color: StudioPalette.muted, height: 1.6)),
              const SizedBox(height: 22),
              StudioButton(
                  label: 'Send another inquiry',
                  primary: false,
                  icon: Icons.refresh_rounded,
                  onTap: () => setState(() {
                        _sent = false;
                        _name.clear();
                        _email.clear();
                        _message.clear();
                      })),
            ])
          : Form(
              key: _key,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow('Inquiry form'), const SizedBox(height: 12),
                    Text('Start a conversation.',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    const Text('Fields marked * are required.',
                        style: TextStyle(
                            color: StudioPalette.muted, fontSize: 12)),
                    const SizedBox(height: 23),
                    const _FormLabel('YOUR NAME *'),
                    TextFormField(
                        controller: _name,
                        maxLength: 90,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                            hintText: 'How should I address you?',
                            counterText: ''),
                        validator: (v) {
                          final t = v?.trim() ?? '';
                          if (t.isEmpty) return 'Please enter your name';
                          if (t.length < 2) {
                            return 'Please enter at least 2 characters';
                          }
                          return null;
                        }),
                    const SizedBox(height: 17),
                    const _FormLabel('EMAIL ADDRESS *'),
                    TextFormField(
                        controller: _email,
                        maxLength: 180,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                            hintText: 'you@example.com', counterText: ''),
                        validator: (v) {
                          final t = v?.trim() ?? '';
                          if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$')
                              .hasMatch(t)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        }),
                    const SizedBox(height: 17),
                    const _FormLabel('WHAT CAN I HELP WITH?'),
                    DropdownButtonFormField<String>(
                        initialValue: _service,
                        isExpanded: true,
                        dropdownColor: StudioPalette.panel,
                        decoration: const InputDecoration(),
                        items: [
                          for (final s in <String>{
                            'General inquiry',
                            'Web development',
                            'Photography',
                            'UI/UX design',
                            'Collaboration',
                            if (widget.initialService != null)
                              widget.initialService!,
                          })
                            DropdownMenuItem(
                                value: s,
                                child:
                                    Text(s, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _service = value);
                        }),
                    const SizedBox(height: 17),
                    const _FormLabel('PROJECT DETAILS *'),
                    TextFormField(
                        controller: _message,
                        maxLines: 6,
                        minLines: 4,
                        maxLength: 3000,
                        decoration: const InputDecoration(
                            hintText:
                                'Tell me what you have in mind, where and when it’s needed, and your ideal timeline.'),
                        validator: (v) {
                          final t = v?.trim() ?? '';
                          if (t.isEmpty) return 'Please describe your inquiry';
                          if (t.length < 15) {
                            return 'Please include a little more detail (15+ characters)';
                          }
                          return null;
                        }),
                    // Never autofocus or include in the tab order. Bot submissions that
                    // populate this field are rejected server-side even if frontend checks
                    // are bypassed. Form validation alone is never an anti-spam boundary.
                    Offstage(
                        offstage: true,
                        child: TextFormField(
                            controller: _website,
                            decoration: const InputDecoration(
                                labelText: 'Leave this field empty'),
                            keyboardType: TextInputType.url)),
                    const SizedBox(height: 8),
                    const Text(
                        'By submitting, you agree to be contacted about your inquiry. Read the Privacy Policy for more information.',
                        style: TextStyle(
                            color: StudioPalette.muted,
                            fontSize: 11,
                            height: 1.6)),
                    const SizedBox(height: 18),
                    if (_error != null) ...[
                      Text(_error!,
                          style: const TextStyle(
                              color: Color(0xFFFFB1B1),
                              fontSize: 12,
                              height: 1.6)),
                      const SizedBox(height: 12),
                      TextButton.icon(
                          onPressed: () => launchUrl(_mailto),
                          label: const Text('Send via your email app instead'),
                          icon: const Icon(Icons.mail_outline_rounded)),
                      const SizedBox(height: 8),
                    ],
                    StudioButton(
                        label: _sending ? 'Sending…' : 'Send inquiry',
                        icon: _sending
                            ? Icons.hourglass_top_rounded
                            : Icons.send_rounded,
                        onTap: _sending ? null : _submit),
                  ])));
}

class _FormLabel extends StatelessWidget {
  final String text;
  const _FormLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(
              color: StudioPalette.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3)));
}

/// Call from any page to render an inquiry modal rather than navigating.
Future<void> showInquiryModal(BuildContext context, {String? service}) =>
    showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
            backgroundColor: StudioPalette.bg,
            insetPadding: const EdgeInsets.all(16),
            child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 570, maxHeight: 800),
                child: Column(children: [
                  Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                          tooltip: 'Close inquiry',
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: const Icon(Icons.close_rounded))),
                  Expanded(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: InquiryForm(initialService: service))),
                ]))));
