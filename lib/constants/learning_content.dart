import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Static learning content for the Learning Hub, covering the topics
/// named in the SRS: budgeting, saving, income, necessary expenses,
/// requirements (needs vs wants), and optional expenses.
///
/// Kept as a static list for now rather than Firestore-backed, since the
/// Admin "manage learning content" panel isn't built yet. When that phase
/// comes, migrate this into a `LearningContent` Firestore collection —
/// the model shape below already matches the roadmap's schema
/// (contentId, title, topic, body), so the migration is a straight port.
class LearningTopic {
  final String id;
  final String title;
  final String teaser;
  final String body;
  final IconData icon;
  final Color color;

  const LearningTopic({
    required this.id,
    required this.title,
    required this.teaser,
    required this.body,
    required this.icon,
    required this.color,
  });
}

final List<LearningTopic> learningTopics = [
  LearningTopic(
    id: 'budgeting',
    title: 'Budgeting Basics',
    teaser: 'Plan where your money goes before you spend it',
    icon: Icons.pie_chart_rounded,
    color: AppColors.primary,
    body:
        'A budget is simply a plan for your money — deciding in advance how much you\'ll spend in each category before the month begins, instead of figuring it out after the money is already gone.\n\n'
        'A simple way to start: add up your total income for the month, then assign a limit to each category (Food, Transport, Bills, and so on) so the categories add up to less than your income, leaving room for savings.\n\n'
        'The goal isn\'t to restrict every purchase — it\'s to make sure your spending matches your priorities, so you\'re not surprised at the end of the month wondering where everything went.',
  ),
  LearningTopic(
    id: 'saving',
    title: 'Building a Savings Habit',
    teaser: 'Small, consistent amounts add up faster than you think',
    icon: Icons.savings_rounded,
    color: AppColors.gold,
    body:
        'Saving works best as a habit, not a one-time decision. Setting aside a small, consistent amount every month — even a small one — builds momentum and turns saving into something automatic rather than something you have to remember to do.\n\n'
        'A useful approach is "pay yourself first": move a set amount into savings as soon as you receive income, before spending on anything else. That way saving isn\'t whatever is left over — it\'s treated as a priority.\n\n'
        'Setting a specific goal (like a target amount and date) also makes saving easier to stick with, because you\'re working toward something concrete instead of a vague idea of "saving more."',
  ),
  LearningTopic(
    id: 'income',
    title: 'Understanding Your Income',
    teaser: 'Know exactly what\'s coming in before planning what goes out',
    icon: Icons.account_balance_wallet_rounded,
    color: AppColors.royalBlue,
    body:
        'Income is any money that comes to you — an allowance, a scholarship stipend, earnings from a part-time job, or a gift. Before you can plan spending or saving, it helps to know your total income for the month.\n\n'
        'If your income varies month to month (common with part-time or freelance work), it\'s safer to budget based on your lowest expected income rather than your highest, so you\'re not caught short in a slower month.\n\n'
        'Tracking income alongside expenses (not just expenses alone) gives you the full picture — it\'s the only way to know if you\'re actually saving or slowly running a deficit.',
  ),
  LearningTopic(
    id: 'necessary_expenses',
    title: 'Needs vs Wants',
    teaser: 'Telling necessary expenses apart from optional ones',
    icon: Icons.checklist_rounded,
    color: AppColors.rose,
    body:
        'Necessary expenses (needs) are costs you can\'t reasonably avoid — things like food, transport to school or work, and required study materials. These should usually be budgeted for first.\n\n'
        'It\'s worth periodically asking whether a "necessary" expense could be reduced without much sacrifice — for example, cooking more often instead of ordering food — since needs can still have room for smarter choices, even if they can\'t be skipped entirely.\n\n'
        'Being honest about what\'s truly a need versus what feels like one (but is actually a want) is one of the most useful budgeting skills to build early.',
  ),
  LearningTopic(
    id: 'requirements',
    title: 'Setting Financial Requirements',
    teaser: 'Defining what you actually need to cover each month',
    icon: Icons.fact_check_rounded,
    color: AppColors.primaryDark,
    body:
        'A financial requirement is the minimum amount you need to cover your essential costs for a given period — rent, food, transport, bills, and any recurring necessary payments.\n\n'
        'Knowing this number matters because it tells you the baseline your income needs to clear before anything else — savings, discretionary spending, or extra purchases — can be planned responsibly.\n\n'
        'Recalculating your requirements every few months is a good habit, since costs (and your circumstances) change over time, and a budget based on outdated numbers stops being useful.',
  ),
  LearningTopic(
    id: 'optional_expenses',
    title: 'Managing Optional Expenses',
    teaser: 'Enjoying discretionary spending without derailing your budget',
    icon: Icons.local_mall_rounded,
    color: AppColors.blush,
    body:
        'Optional (discretionary) expenses are things you choose to spend on beyond your basic needs — entertainment, eating out, subscriptions, shopping. These aren\'t "bad" spending, but they\'re the easiest place to lose track of money.\n\n'
        'A common approach is to set a fixed monthly limit for discretionary spending, separate from your needs — once it\'s used up for the month, further optional spending waits until next month.\n\n'
        'Reviewing recurring subscriptions every so often is also worth it — small monthly charges add up quietly, and it\'s easy to keep paying for something you no longer really use.',
  ),
];
