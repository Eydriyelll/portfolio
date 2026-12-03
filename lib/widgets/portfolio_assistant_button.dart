import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/portfolio_assistant.dart';
import '../theme/app_theme.dart';

/// Mount in the public header, not the admin dashboard.
class PortfolioAssistantButton extends StatelessWidget {
  const PortfolioAssistantButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Ask portfolio assistant',
      icon:
          const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.accent),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: () async {
        final router = GoRouter.of(context);
        final path = await showDialog<String>(
          context: context,
          builder: (_) => const _AssistantDialog(),
        );
        if (path != null && context.mounted) {
          router.go(path);
        }
      },
    );
  }
}

class _Message {
  final String text;
  final bool user;
  final AssistantReply? reply;
  const _Message(this.text, {this.user = false, this.reply});
}

class _AssistantDialog extends StatefulWidget {
  const _AssistantDialog();
  @override
  State<_AssistantDialog> createState() => _AssistantDialogState();
}

class _AssistantDialogState extends State<_AssistantDialog> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _assistant = const PortfolioAssistant();
  final _messages = <_Message>[
    const _Message(
        'Hi! I’m the portfolio assistant. Ask me about published services, rates, projects or education. For custom requests, I can point you to Adriel directly.'),
  ];
  bool _busy = false;

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send(String raw) async {
    final question = raw.trim();
    if (_busy || question.isEmpty || question.length > 300) return;
    setState(() {
      if (_messages.length >= 25) {
        _messages.removeRange(1, 3);
      }
      _messages.add(_Message(question, user: true));
      _busy = true;
      _input.clear();
    });
    _toBottom();
    final reply = await _assistant.answer(question);
    if (!mounted) return;
    setState(() {
      _messages.add(_Message(reply.text, reply: reply));
      _busy = false;
    });
    _toBottom();
  }

  Future<void> _email(String address) async {
    try {
      final opened = await launchUrl(Uri(scheme: 'mailto', path: address));
      if (!opened && mounted) {
        Navigator.of(context).pop('/contact');
      }
    } catch (_) {
      if (mounted) Navigator.of(context).pop('/contact');
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final height = (size.height - keyboard - 96).clamp(180.0, 620.0).toDouble();
    return Dialog(
      backgroundColor: AppTheme.surface,
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: SizedBox(
        width: 440,
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded,
                      color: AppTheme.accent),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Portfolio Assistant',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const Text('Answers from public portfolio content',
                          style: TextStyle(color: AppTheme.grey, fontSize: 11)),
                    ],
                  )),
                  IconButton(
                      tooltip: 'Close assistant',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close)),
                ],
              ),
            ),
            const Divider(height: 1, color: AppTheme.border),
            Expanded(
                child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length + (_busy ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Finding an answer…',
                          style:
                              TextStyle(color: AppTheme.grey, fontSize: 12)));
                }
                final message = _messages[index];
                final reply = message.reply;
                return Align(
                  alignment: message.user
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    constraints: const BoxConstraints(maxWidth: 330),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: message.user ? AppTheme.accent : AppTheme.card,
                      border: Border.all(
                          color:
                              message.user ? AppTheme.accent : AppTheme.border),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SelectableText(message.text,
                            style: TextStyle(
                                color: message.user
                                    ? AppTheme.black
                                    : AppTheme.white,
                                fontSize: 14,
                                height: 1.45)),
                        if (reply != null && reply.path != null) ...[
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, runSpacing: 6, children: [
                            OutlinedButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(reply.path),
                                child: Text(reply.action ?? 'Open page')),
                            if (reply.email != null)
                              TextButton.icon(
                                  onPressed: () => _email(reply.email!),
                                  icon: const Icon(Icons.email_outlined,
                                      size: 18),
                                  label: const Text('Send email')),
                          ]),
                        ],
                      ],
                    ),
                  ),
                );
              },
            )),
            if (_messages.length == 1 && height > 360)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Wrap(spacing: 6, children: [
                  for (final prompt in [
                    'Website rates',
                    'Photography packages',
                    'View projects',
                    'Contact details'
                  ])
                    ActionChip(
                        label: Text(prompt),
                        onPressed: _busy ? null : () => _send(prompt)),
                ]),
              ),
            const Divider(height: 1, color: AppTheme.border),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Expanded(
                    child: TextField(
                  controller: _input,
                  enabled: !_busy,
                  maxLength: 300,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: const InputDecoration(
                      hintText: 'Ask a question…',
                      labelText: 'Your question',
                      counterText: '',
                      isDense: true),
                )),
                const SizedBox(width: 8),
                IconButton.filled(
                    onPressed: _busy ? null : () => _send(_input.text),
                    tooltip: 'Send question',
                    icon: const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: AppTheme.black)),
              ]),
            ),
            if (height > 300)
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Text(
                    'No chat history is saved. Please don’t enter sensitive information.',
                    style: TextStyle(color: AppTheme.grey, fontSize: 11),
                    textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }
}
