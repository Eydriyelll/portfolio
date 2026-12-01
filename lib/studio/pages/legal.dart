import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/portfolio_data.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class StudioLegal extends StatelessWidget {
  final bool isPrivacy;
  final ConsentService consent;
  const StudioLegal(
      {super.key, required this.isPrivacy, required this.consent});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
          child: PageFrame(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            const SizedBox(height: 74),
            SectionIntro(
                eyebrow: 'Website information',
                title: isPrivacy ? 'Privacy Policy' : 'Terms and Conditions',
                subtitle:
                    'Last updated: November 17, 2026. This is a starting policy document; review it against your actual data handling and contracts before publishing.'),
            const SizedBox(height: 38),
            GlassCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  if (isPrivacy) ...const [
                    _LegalSection('1. Who runs this website',
                        'This portfolio is operated by Adriel Lewis L. Araos. For privacy questions, write to ${StudioInfo.email}.'),
                    _LegalSection('2. Information you choose to share',
                        'If you send an inquiry, the form may collect your name, email address, selected service, and message so that I can respond. Do not submit passwords, financial details, or sensitive personal information.'),
                    _LegalSection('3. Essential storage and consent',
                        'The website stores your Accept or Decline choice locally in your browser. No optional analytics or advertising trackers are enabled in this starter version. If analytics are added later, they must respect your consent.'),
                    _LegalSection('4. Services and third parties',
                        'When configured, forms are processed by the hosting provider and an email-delivery provider. Optional gallery images are delivered via Firebase and Cloudinary. These providers may process technical information according to their policies.'),
                    _LegalSection('5. Retention and your choices',
                        'Inquiry information may be retained for the period reasonably needed to communicate about your request. Contact me by email to request review or deletion of your inquiry information, subject to applicable obligations. You can also reset cookie preferences below.'),
                    _LegalSection('6. Security',
                        'Reasonable technical measures help protect submitted information, but no website can guarantee absolute security. Administrative access and uploads require authentication when configured.'),
                  ] else ...const [
                    _LegalSection('1. Using this portfolio',
                        'You may browse this website and contact its owner for legitimate inquiries. Do not attempt to interfere with its operation or access restricted areas.'),
                    _LegalSection('2. Intellectual property',
                        'Portfolio text, layouts, photographs, project descriptions, and original materials are owned by their respective creators unless stated otherwise. Please obtain permission before reuse.'),
                    _LegalSection('3. Service inquiries and pricing',
                        'Published prices are indicative starting rates in Philippine pesos, not automatic binding offers. Scope, schedule, travel, licensing, third-party costs, inclusions, and revisions are agreed in a written quotation before work begins.'),
                    _LegalSection('4. Third-party websites',
                        'Links to external projects and social platforms are provided for convenience. Their availability and privacy practices are controlled by the respective services.'),
                    _LegalSection('5. No warranties',
                        'This portfolio is provided for informational purposes as available. Project examples do not guarantee identical outcomes or features for another engagement.'),
                    _LegalSection('6. Contact',
                        'Questions about service terms may be emailed to ${StudioInfo.email}.'),
                  ],
                  const SizedBox(height: 16),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    if (isPrivacy)
                      StudioButton(
                          label: 'Reset cookie choice',
                          icon: Icons.cookie_outlined,
                          primary: false,
                          onTap: () => consent.reset()),
                    StudioButton(
                        label: 'Back home',
                        icon: Icons.home_outlined,
                        onTap: () => context.go('/')),
                  ]),
                ])),
            StudioFooter(consent: consent),
          ])));
}

class _LegalSection extends StatelessWidget {
  final String title, body;
  const _LegalSection(this.title, this.body);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                color: StudioPalette.text,
                fontSize: 17,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text(body,
            style: const TextStyle(
                color: StudioPalette.muted, fontSize: 14, height: 1.75)),
      ]));
}
