import 'package:adriel_portfolio/services/firebase_service.dart';
import 'package:adriel_portfolio/services/portfolio_assistant.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Classifies rates and directs personalized inquiries to contact', () {
    expect(PortfolioAssistant.topicFor('How much is a website?'),
        AssistantTopic.web);
    expect(PortfolioAssistant.topicFor('Magkano photography packages?'),
        AssistantTopic.photography);
    expect(PortfolioAssistant.topicFor('How much for a wedding next Saturday?'),
        AssistantTopic.inquiry);
    expect(PortfolioAssistant.topicFor('Can you build an inventory system?'),
        AssistantTopic.inquiry);
    expect(PortfolioAssistant.topicFor('What is your admin password?'),
        AssistantTopic.inquiry);
    expect(PortfolioAssistant.topicFor('Where did you study?'),
        AssistantTopic.education);
    expect(
        PortfolioAssistant.topicFor('Contact details'), AssistantTopic.contact);
  });
  test('Only matches relevant FAQs', () {
    final entries = [
      FaqEntry(question: 'Do you accept remote clients?', answer: 'Yes.')
    ];
    expect(
        PortfolioAssistant.matchFaq('Do you accept remote clients?', entries)
            ?.answer,
        'Yes.');
    expect(PortfolioAssistant.matchFaq('Remote clients accepted?', entries),
        isNull);
    expect(PortfolioAssistant.matchFaq('Do you accept cash payments?', entries),
        isNull);
    expect(
        PortfolioAssistant.matchFaq('What is the weather?', entries), isNull);
  });
  test('Greeting is local and has no Firebase dependency', () async {
    final reply = await const PortfolioAssistant().answer('Hi');
    expect(reply.text, contains('published rates'));
    expect(reply.path, isNull);
  });
}
