/// Rule-based "AI Guidance" logic, matching the SRS site map's own
/// module label: "AI Guidance -> Rule-Based Recommendations." Matches
/// keywords in the student's message to short, educational responses.
/// No external API, no API key to manage or secure — appropriate for a
/// client-side student app.
String getBotResponse(String message) {
  final msg = message.toLowerCase();

  bool has(List<String> keywords) => keywords.any((k) => msg.contains(k));

  if (has(['hello', 'hi', 'hey', 'assalam', 'salam'])) {
    return 'Hi there! 👋 I can help with questions about budgeting, saving, income, or expenses. What would you like to know?';
  }

  if (has(['thank', 'thanks', 'shukriya'])) {
    return 'You\'re welcome! Feel free to ask me anything else about managing your money. 🪙';
  }

  if (has(['budget', 'budgeting'])) {
    return 'A budget is a plan for your money — decide how much to spend in each category before the month starts, rather than figuring it out after. Try setting up a monthly budget in the Budget & Goals tab to get started!';
  }

  if (has(['save', 'saving', 'savings'])) {
    return 'A good habit is to "pay yourself first" — move a small amount into savings as soon as you get income, before spending on anything else. Even small, consistent amounts add up over time. You can track a savings goal in the Budget & Goals tab.';
  }

  if (has(['goal', 'target'])) {
    return 'Setting a specific savings goal (an amount and a date) makes saving much easier to stick with than a vague plan to "save more." Try creating one in the Budget & Goals tab — I\'ll help you track your progress!';
  }

  if (has(['expense', 'spend', 'spending', 'expenses'])) {
    return 'Tracking every expense — even small ones — is the best way to understand where your money actually goes. Try logging your expenses regularly using the Add Expense button on your Dashboard.';
  }

  if (has(['income', 'salary', 'allowance', 'earn'])) {
    return 'Income is any money coming in — allowance, part-time work, scholarships. If your income varies month to month, it\'s safer to budget based on your lowest expected amount so you\'re not caught short.';
  }

  if (has(['debt', 'loan', 'borrow'])) {
    return 'If you\'re dealing with debt, prioritize paying off high-interest debt first, and try not to take on new debt for things that aren\'t essential. This app doesn\'t manage loans directly, but tracking your expenses here can help you find room in your budget to pay debt down faster.';
  }

  if (has(['emergency fund', 'emergency'])) {
    return 'An emergency fund is money set aside for unexpected costs (a medical bill, a broken phone, etc.) so you don\'t have to derail your budget or borrow money when something comes up. Even a small emergency fund is a great place to start.';
  }

  if (has(['need', 'want', 'necessary', 'optional'])) {
    return 'Needs are costs you can\'t really avoid (food, transport, bills). Wants are things you choose to spend on beyond that (entertainment, shopping). Being honest about which is which is one of the most useful budgeting skills — check the Learning Hub for more on this!';
  }

  if (has(['invest', 'investment', 'stocks', 'crypto'])) {
    return 'PennyPal is focused on budgeting and expense tracking rather than investing — I can\'t give investment advice. For learning the basics of saving and budgeting first, check out the Learning Hub!';
  }

  return 'I\'m not sure about that one — I can help with budgeting, saving, income, expenses, and financial goals. Try asking me something like "How do I save more?" or check the Learning Hub for more tips!';
}

/// Suggested quick-tap questions shown above the chat input.
const List<String> chatSuggestions = [
  'How do I save more?',
  'What\'s a budget?',
  'Needs vs wants?',
];
