import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';

/// Plain-language starter policies. Review and adjust to actual practices before publish.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) => const _LegalLayout(
        label: 'PRIVACY',
        title: 'Privacy\nPolicy.',
        intro:
            'How information is used when you visit or contact this portfolio.',
        sections: [
          _LegalSection('Information you share',
              'When you submit an inquiry, you provide your name, email address, the selected service, and your message. A review, if you choose to submit one, may display the name and comment you enter publicly.'),
          _LegalSection('How it is used',
              'Inquiries are used to reply to your message or discuss a potential project. Gallery photographs and website content may be hosted using third-party services such as Firebase and Cloudinary.'),
          _LegalSection('Local storage and cookies',
              'Your cookie choice is stored in this browser so the banner does not appear repeatedly. This site does not intentionally load advertising or optional analytics scripts. Essential services may use their own storage to support website functionality.'),
          _LegalSection('Service providers',
              'The portfolio may rely on Firebase for content and administrator authentication, Cloudinary for images, Vercel for hosting, and an email delivery provider for inquiries if configured. Their processing may occur outside the Philippines.'),
          _LegalSection('Security and retention',
              'Reasonable safeguards are used, including access controls for administrative operations. Submitted information is kept only as needed for the stated purpose, operational records or applicable legal requirements. No online transmission is guaranteed risk-free.'),
          _LegalSection('Your choices and inquiries',
              'To request access, correction or deletion of personal information you submitted, contact araos.adriel06@gmail.com. Requests may require reasonable identity verification.'),
          _LegalSection('Changes',
              'This notice may be updated as the portfolio and its services change. Last updated: November 17, 2026.'),
        ],
      );
}

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) => const _LegalLayout(
        label: 'TERMS',
        title: 'Terms &\nConditions.',
        intro: 'Guidelines for using this portfolio and requesting services.',
        sections: [
          _LegalSection('Portfolio materials',
              'Unless indicated otherwise, photographs, text, interface designs and other original materials on this website belong to their respective rights holders. Do not republish them without permission.'),
          _LegalSection('Service quotes',
              'Published rates are indicative starting prices in Philippine pesos. An agreed scope, deliverables, timeline and written quotation determine the actual project price. Travel, editing, hosting, subscriptions and ongoing support may be charged separately.'),
          _LegalSection('Inquiries and availability',
              'Sending an inquiry does not confirm a booking or create a service agreement. Photography schedules and development projects are subject to acceptance and availability.'),
          _LegalSection('Website use',
              'Please do not misuse the contact form, interfere with website functionality, attempt unauthorized access or submit abusive or unlawful content.'),
          _LegalSection('External links and availability',
              'External websites and third-party platforms have their own terms. The website is provided as available; occasional interruptions or broken links may occur.'),
          _LegalSection('Contact',
              'For quotations, permissions or questions about these terms, email araos.adriel06@gmail.com. Last updated: November 17, 2026.'),
        ],
      );
}

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.black,
        body: Center(
          child: Container(
            width: 500,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.surface.withValues(alpha: .9),
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('404',
                  style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 72,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.white)),
              const SizedBox(height: 12),
              const Text('This page does not exist.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: AppTheme.white)),
              const SizedBox(height: 10),
              const Text(
                  'The link may be incorrect or the page may have moved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppTheme.grey)),
              const SizedBox(height: 24),
              Semantics(
                button: true,
                label: 'Return to home',
                child: ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to Home'),
                ),
              ),
            ]),
          ),
        ),
      );
}

class _LegalSection {
  final String heading;
  final String body;
  const _LegalSection(this.heading, this.body);
}

class _LegalLayout extends StatelessWidget {
  final String label, title, intro;
  final List<_LegalSection> sections;
  const _LegalLayout({
    required this.label,
    required this.title,
    required this.intro,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = width < 600 ? 28.0 : (width < 1024 ? 40.0 : 80.0);
    return AnimatedPageWrapper(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(padding, 54, padding, 100),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionHeading(label: label, title: title, subtitle: intro),
            const SizedBox(height: 38),
            ...sections.map((section) => Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(section.heading,
                            style: const TextStyle(
                                color: AppTheme.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(section.body,
                            style: const TextStyle(
                                color: AppTheme.grey,
                                fontSize: 14,
                                height: 1.8)),
                      ]),
                )),
          ]),
        ),
      ),
    );
  }
}
