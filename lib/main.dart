import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'pages/home_page.dart';
import 'pages/about_page.dart';
import 'pages/photography_page.dart';
import 'pages/projects_page.dart';
import 'pages/skills_page.dart';
import 'pages/certificates_page.dart';
import 'pages/hobbies_page.dart';
import 'pages/contact_page.dart';
import 'pages/faqs_page.dart';
import 'pages/admin_page.dart';
import 'pages/rates_page.dart';
import 'widgets/scaffold_with_sidebar.dart';
import 'widgets/web_extras.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AdrielPortfolio());
}

final _router = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => const NotFoundPage(),
  observers: [PortfolioAnalyticsObserver()],
  routes: [
    ShellRoute(
      observers: [PortfolioAnalyticsObserver()],
      builder: (context, state, child) => ScaffoldWithSidebar(child: child),
      routes: [
        GoRoute(path: '/', builder: (c, s) => const HomePage()),
        GoRoute(path: '/about', builder: (c, s) => const AboutPage()),
        GoRoute(
            path: '/photography', builder: (c, s) => const PhotographyPage()),
        GoRoute(path: '/projects', builder: (c, s) => const ProjectsPage()),
        GoRoute(path: '/skills', builder: (c, s) => const SkillsPage()),
        GoRoute(
            path: '/certificates', builder: (c, s) => const CertificatesPage()),
        GoRoute(path: '/hobbies', builder: (c, s) => const HobbiesPage()),
        GoRoute(path: '/faqs', builder: (c, s) => const FaqsPage()),
        GoRoute(path: '/rates', builder: (c, s) => const RatesPage()),
        GoRoute(
            path: '/contact',
            builder: (c, s) => ContactPage(
                key: ValueKey(s.uri.toString()),
                initialService: s.uri.queryParameters['service'],
                initialPackage: s.uri.queryParameters['package'])),
        GoRoute(
            path: '/privacy',
            builder: (c, s) => const LegalPage(privacy: true)),
        GoRoute(
            path: '/terms', builder: (c, s) => const LegalPage(privacy: false)),
      ],
    ),
    GoRoute(path: '/admin', builder: (c, s) => const AdminPage()),
  ],
);

class AdrielPortfolio extends StatelessWidget {
  const AdrielPortfolio({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Adriel Araos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}
