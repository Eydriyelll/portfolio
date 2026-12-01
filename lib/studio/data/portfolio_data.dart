/// Editable, public-facing copy and indicative Philippine peso rates.
/// Keep private client proposals and contract details outside this file.
class StudioInfo {
  static const name = 'Adriel Lewis L. Araos';
  static const email = 'araos.adriel06@gmail.com';
  static const location = 'Laguna, Philippines';
  static const instagram = 'https://www.instagram.com/iitzme_eydriyel/';
  static const facebook = 'https://www.facebook.com/adriel.araos.2024';
  static const site = 'https://adriel-araos-portfolio.vercel.app';
}

class PortfolioProject {
  final String title, category, description, year, status, illustration;
  final String? url;
  final List<String> stack;
  const PortfolioProject(
      {required this.title,
      required this.category,
      required this.description,
      required this.year,
      required this.status,
      required this.illustration,
      required this.stack,
      this.url});
}

const studioProjects = <PortfolioProject>[
  PortfolioProject(
      title: 'Eyelectric Inventory System',
      category: 'CUSTOM BUSINESS SOFTWARE',
      description:
          'A cloud-connected inventory and tool borrowing system with shared records, roles, reservations, and custody tracking.',
      year: '2026',
      status: 'Client project',
      illustration: 'inventory',
      stack: ['C# / .NET', 'Cloud Firestore', 'Web application']),
  PortfolioProject(
      title: 'MakiPrint',
      category: 'PRODUCT & WEB EXPERIENCE',
      description:
          'A printing-service platform designed to make online print requests and order workflows more approachable.',
      year: '2025–26',
      status: 'In progress',
      illustration: 'print',
      stack: ['Flutter', 'Responsive UI', 'QR workflow'],
      url: 'https://maki-print.vercel.app/'),
  PortfolioProject(
      title: 'ToGo Scheduling',
      category: 'WEB APPLICATION',
      description:
          'An accessible scheduling experience built around organizing tasks and appointments.',
      year: '2025',
      status: 'Published',
      illustration: 'schedule',
      stack: ['Web app', 'Scheduling', 'Vercel'],
      url: 'https://togo-scheduling.vercel.app/'),
  PortfolioProject(
      title: 'Games of the General',
      category: 'INTERACTIVE WEB',
      description:
          'A browser-based take on the classic Filipino strategy board game.',
      year: '2025',
      status: 'Published',
      illustration: 'games',
      stack: ['Game logic', 'Web', 'Interaction'],
      url: 'https://games-of-the-general.vercel.app/'),
];

class RatePlan {
  final String title, price, unit, lead, description;
  final List<String> includes;
  final bool highlighted;
  const RatePlan(
      {required this.title,
      required this.price,
      required this.unit,
      required this.lead,
      required this.description,
      required this.includes,
      this.highlighted = false});
}

const photographyPlans = <RatePlan>[
  RatePlan(
      title: 'Short coverage',
      price: '₱1,500',
      unit: 'up to 2 hours',
      lead: 'For portraits, small gatherings, and short school events.',
      description:
          'Photo coverage with curated straight-out-of-camera JPEG delivery.',
      includes: [
        'One photographer',
        'RAW capture → JPEG export',
        'Digital delivery',
        'No detailed retouching'
      ]),
  RatePlan(
      title: 'Half-day event',
      price: '₱2,500',
      unit: 'up to 4.5 hours',
      lead: 'For celebrations, school functions, and small events.',
      description: 'A practical photo-only package for longer event coverage.',
      includes: [
        'One photographer',
        'RAW capture → JPEG export',
        'Digital delivery',
        'Extra time: ₱500/hour'
      ],
      highlighted: true),
];

const developmentPlans = <RatePlan>[
  RatePlan(
      title: 'Landing page',
      price: '₱6,000',
      unit: 'starting at',
      lead: 'Make a strong first impression online.',
      description:
          'A focused one-page site for a person, portfolio, or campaign.',
      includes: [
        'Responsive layout',
        'Basic on-page SEO',
        'Contact links / call to action',
        '1 revision round'
      ]),
  RatePlan(
      title: 'Business website',
      price: '₱12,000',
      unit: 'starting at',
      lead: 'A professional home for a growing business.',
      description:
          'A small multi-section or multipage website with clear content and calls to action.',
      includes: [
        'Responsive design',
        'Up to 5 standard pages',
        'Contact inquiry integration',
        'Basic SEO setup'
      ],
      highlighted: true),
  RatePlan(
      title: 'Custom web app',
      price: '₱35,000',
      unit: 'starting at',
      lead: 'Turn a repeated workflow into useful software.',
      description:
          'Scoping-based web applications such as inventory, reservations, and staff tools.',
      includes: [
        'Requirements & feature scoping',
        'Data / workflow design',
        'Authentication if required',
        'Testing & handover'
      ]),
];
