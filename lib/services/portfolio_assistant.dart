import 'firebase_service.dart';
import 'rates_service.dart';

enum AssistantTopic {
  greeting,
  services,
  rates,
  photography,
  web,
  skills,
  projects,
  education,
  certificates,
  hobbies,
  contact,
  about,
  inquiry,
  faq
}

class AssistantReply {
  final String text;
  final String? path;
  final String? action;
  final String? email;
  const AssistantReply(this.text, {this.path, this.action, this.email});
}

/// Local retrieval assistant. Only public, existing portfolio streams are used.
/// No chat data is written to Firestore or sent to an external AI service.
class PortfolioAssistant {
  const PortfolioAssistant();

  static String normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  static bool _has(String q, String pattern) => RegExp(pattern).hasMatch(q);

  static AssistantTopic topicFor(String question) {
    final q = normalize(question);
    if (_has(q,
        r'\b(password|admin|login credentials|secret|private|api key|token|database access)\b')) {
      return AssistantTopic.inquiry;
    }
    if (_has(q,
        r'^(hi|hello|hey|good morning|good afternoon|good evening|thanks|thank you)[ ]*$')) {
      return AssistantTopic.greeting;
    }
    final price = _has(q,
        r'\b(price|prices|pricing|rate|rates|cost|costs|charge|charges|package|packages|budget|how much|magkano|presyo)\b');
    final photo = _has(q,
        r'\b(photo|photos|photography|photographer|event coverage|shoot|photoshoot|picture|pictures)\b');
    final web = _has(q,
        r'\b(website|websites|web development|web app|web application|landing page|business website|maintenance|developer|development|software)\b');
    if (_has(q,
            r'\b(available|availability|booking|book|reserve|schedule|deadline|turnaround|discount|negotiate|negotiation|wedding|birthday|next week|tomorrow|contract|payment|refund|delivery date|quote for|quotation for|estimate for)\b') ||
        _has(q,
            r'\b(can you build|can you make|can you create|could you build|i need|i want|my company|my business|my event|inventory system|payment integration)\b')) {
      return AssistantTopic.inquiry;
    }
    if (photo &&
        (price || _has(q, r'\b(hour|hours|coverage|event|events)\b'))) {
      return AssistantTopic.photography;
    }
    if (web && price) return AssistantTopic.web;
    if (price) return AssistantTopic.rates;
    if (_has(q,
        r'\b(email|contact|phone|number|instagram|facebook|location|address|reach|where are you based)\b')) {
      return AssistantTopic.contact;
    }
    if (_has(q,
        r'\b(education|school|study|studied|degree|university|college|academic|graduate)\b')) {
      return AssistantTopic.education;
    }
    if (_has(q,
        r'\b(skills|skill|programming|languages|tech stack|technologies|frameworks|coding)\b')) {
      return AssistantTopic.skills;
    }
    if (_has(q,
        r'\b(certification|certifications|certificate|certificates|certified|credentials)\b')) {
      return AssistantTopic.certificates;
    }
    if (_has(q, r'\b(hobby|hobbies|interests)\b')) {
      return AssistantTopic.hobbies;
    }
    if (_has(
        q, r'\b(project|projects|portfolio work|past work|previous work)\b')) {
      return AssistantTopic.projects;
    }
    if (_has(q,
        r'\b(who are you|who is adriel|about you|about adriel|tell me about yourself)\b')) {
      return AssistantTopic.about;
    }
    if (_has(q, r'\b(services|service|offer|offers|what do you do)\b')) {
      return AssistantTopic.services;
    }
    if (photo) return AssistantTopic.photography;
    if (web) return AssistantTopic.web;
    return AssistantTopic.faq;
  }

  static const _stop = {
    'a',
    'an',
    'the',
    'is',
    'are',
    'do',
    'does',
    'can',
    'could',
    'you',
    'your',
    'i',
    'me',
    'my',
    'to',
    'of',
    'for',
    'in',
    'on',
    'what',
    'how',
    'please',
    'about',
    'and',
    'it'
  };
  static Set<String> _words(String q) => normalize(q)
      .split(' ')
      .where((s) => s.length > 1 && !_stop.contains(s))
      .toSet();

  static FaqEntry? matchFaq(String question, List<FaqEntry> entries) {
    final normalized = normalize(question);
    if (normalized.isEmpty) return null;
    for (final entry in entries) {
      if (normalize(entry.question) == normalized &&
          entry.answer.trim().isNotEmpty) {
        return entry;
      }
    }
    final query = _words(question);
    if (query.length < 2) return null;
    FaqEntry? best;
    double bestScore = 0;
    for (final entry in entries) {
      if (entry.answer.trim().isEmpty) continue;
      final tokens = _words(entry.question);
      final shared = query.intersection(tokens).length;
      if (shared < 2 ||
          shared / query.length < .85 ||
          shared / tokens.length < .75) {
        continue;
      }
      final score = shared / query.union(tokens).length;
      if (score > bestScore) {
        best = entry;
        bestScore = score;
      } else if (score == bestScore) {
        best = null;
      }
    }
    return best;
  }

  Future<T> _read<T>(Stream<T> stream) =>
      stream.timeout(const Duration(seconds: 6)).first;

  Future<AssistantReply> _inquiry(
      [String reason =
          'That needs a personalized answer. I can help you reach Adriel directly.']) async {
    String? email;
    try {
      final contact = await _read(FirebaseService.contactStream());
      if (contact.email.trim().isNotEmpty) email = contact.email.trim();
    } catch (_) {/* Contact page remains available if data is offline. */}
    return AssistantReply(reason,
        path: '/contact', action: 'Open inquiry form', email: email);
  }

  Future<AssistantReply> _list<T>(Stream<List<T>> stream, String title,
      String path, String action, String Function(T) format) async {
    final entries = await _read(stream);
    if (entries.isEmpty) {
      return _inquiry(
          'There are no published entries for this section yet. You can check the website or ask Adriel directly.');
    }
    final lines = entries.take(6).map(format).join('\n\n');
    return AssistantReply(
        '$title\n\n$lines${entries.length > 6 ? '\n\nMore entries are available on the website.' : ''}',
        path: path,
        action: action);
  }

  Future<AssistantReply> answer(String question) async {
    final topic = topicFor(question);
    try {
      switch (topic) {
        case AssistantTopic.greeting:
          return const AssistantReply(
              'Hi! I can help you find published rates, services, projects, skills, education and contact details. What would you like to know?');
        case AssistantTopic.about:
          return const AssistantReply(
              'Adriel is a developer and photographer based in the Philippines. Explore the About page to learn more about his background and education.',
              path: '/about',
              action: 'About Adriel');
        case AssistantTopic.services:
          return const AssistantReply(
              'The portfolio offers website and web application development, UI/UX design, photography and digital content. Published packages and starting rates are on the Rates page.',
              path: '/rates',
              action: 'View rates & services');
        case AssistantTopic.inquiry:
          return await _inquiry();
        case AssistantTopic.rates:
        case AssistantTopic.photography:
        case AssistantTopic.web:
          final entries = await _read(RatesService.stream());
          final filtered = entries
              .where((entry) =>
                  topic == AssistantTopic.rates ||
                  entry.category ==
                      (topic == AssistantTopic.photography
                          ? RateEntry.photography
                          : RateEntry.web))
              .toList();
          if (filtered.isEmpty) {
            return await _inquiry(
                'No packages are currently published for that service. Please ask Adriel for details.');
          }
          final text = filtered
              .take(7)
              .map((r) => '${r.title} — ${r.price}\n${r.description}')
              .join('\n\n');
          return AssistantReply(
              'Here are the published packages:\n\n$text\n\nFor a personalized quotation or booking, please contact Adriel.',
              path: '/rates',
              action: 'View rates & packages');
        case AssistantTopic.contact:
          final c = await _read(FirebaseService.contactStream());
          return AssistantReply(
              'You can reach Adriel through these published contact details:\n\nEmail: ${c.email}\nPhone: ${c.phone}\nLocation: ${c.address}',
              path: '/contact',
              action: 'Open contact page',
              email: c.email.trim().isEmpty ? null : c.email.trim());
        case AssistantTopic.skills:
          return await _list(
              FirebaseService.skillsStream(),
              'Published skills:',
              '/skills',
              'View all skills',
              (SkillEntry s) => '${s.name} — ${s.category}');
        case AssistantTopic.projects:
          return await _list(
              FirebaseService.projectsStream(),
              'Published projects:',
              '/projects',
              'View projects',
              (ProjectEntry p) => '${p.name}\n${p.description}');
        case AssistantTopic.education:
          return await _list(
              FirebaseService.educationStream(),
              'Published education:',
              '/about',
              'View education',
              (EducationEntry e) => '${e.school}\n${e.degree} · ${e.period}');
        case AssistantTopic.certificates:
          return await _list(
              FirebaseService.certsStream(),
              'Published certificates:',
              '/certificates',
              'View certificates',
              (CertEntry c) => '${c.name} — ${c.issuer}');
        case AssistantTopic.hobbies:
          return await _list(
              FirebaseService.hobbiesStream(),
              'Published hobbies:',
              '/hobbies',
              'View hobbies',
              (HobbyEntry h) => '${h.name}\n${h.desc}');
        case AssistantTopic.faq:
          final entry =
              matchFaq(question, await _read(FirebaseService.faqsStream()));
          if (entry != null) {
            return AssistantReply(entry.answer,
                path: '/faqs', action: 'View FAQs');
          }
          return await _inquiry(
              'I couldn’t find a reliable answer in the published portfolio. Please send Adriel an inquiry for more information.');
      }
    } catch (_) {
      return _inquiry(
          'I couldn’t load the relevant information right now. Please try again or contact Adriel directly.');
    }
  }
}
