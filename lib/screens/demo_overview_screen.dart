import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

class DemoOverviewScreen extends StatelessWidget {
  const DemoOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'CSR Productivity & Operations Support Hub',
          subtitle: 'Proof of concept for reducing manual work, improving booking accuracy, and standardizing CSR workflows.',
        ),
        const SizedBox(height: 18),
        _DemoModeBanner(),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 980;
            final cards = _overviewCards;
            return GridView.builder(
              itemCount: cards.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: wide ? 3 : constraints.maxWidth > 640 ? 2 : 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: wide ? 1.24 : 1.5,
              ),
              itemBuilder: (context, index) => _OverviewCard(item: cards[index]),
            );
          },
        ),
        const SizedBox(height: 22),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Suggested first-phase focus', style: TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w900)),
              SizedBox(height: 12),
              _FocusRow(number: '1', text: 'Validate the Booking Path Brain Map with supervisors before wider use.'),
              _FocusRow(number: '2', text: 'Keep email and ticket templates active because they can save time immediately.'),
              _FocusRow(number: '3', text: 'Use cross-sell tracking and dashboards as optional future modules, depending on supervisor priorities.'),
              _FocusRow(number: '4', text: 'If approved later, explore ServiceTitan, RingCentral, QA, or reporting connections for automated dashboards.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _DemoModeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.yellowSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.yellow.withOpacity(.55)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.yellow),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Demo Mode: This is a proof of concept. Booking path rules, templates, and sample dashboard data should be reviewed and approved before production use.',
              style: TextStyle(color: AppColors.text, height: 1.4, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewItem {
  const _OverviewItem({required this.icon, required this.title, required this.body, required this.color});

  final IconData icon;
  final String title;
  final String body;
  final Color color;
}

const _overviewCards = [
  _OverviewItem(
    icon: Icons.account_tree_rounded,
    title: 'Booking Path Brain Map',
    body: 'Helps agents choose the correct ServiceTitan booking path, see what belongs under each option, and avoid repeated supervisor questions.',
    color: AppColors.yellow,
  ),
  _OverviewItem(
    icon: Icons.question_answer_rounded,
    title: 'Probing Questions & Notes',
    body: 'Shows what to ask before booking and provides ready ServiceTitan note templates that agents can copy and adjust.',
    color: AppColors.blue,
  ),
  _OverviewItem(
    icon: Icons.outgoing_mail,
    title: 'Email Templates',
    body: 'Generates the correct To, CC, subject, and body so agents avoid manually opening contact sheets or copying separate fields.',
    color: AppColors.green,
  ),
  _OverviewItem(
    icon: Icons.sticky_note_2_rounded,
    title: 'Ticket / Note Templates',
    body: 'Standardizes repeated internal tickets and notes so supervisors receive cleaner information with fewer missing details.',
    color: AppColors.orange,
  ),
  _OverviewItem(
    icon: Icons.bar_chart_rounded,
    title: 'Future Reporting Dashboard',
    body: 'Can later support QA, AHT, conversion rate, work rate, cross-sell results, and weekly performance trends if access is approved.',
    color: AppColors.purple,
  ),
  _OverviewItem(
    icon: Icons.handyman_rounded,
    title: 'Built Around CSR Workflow',
    body: 'Starts simple: tools agents can use during and after calls without needing deep integrations at the demo stage.',
    color: AppColors.cyan,
  ),
];

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.item});

  final _OverviewItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: item.color.withOpacity(.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(item.icon, color: item.color, size: 26),
          ),
          const SizedBox(height: 16),
          Text(item.title, style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(item.body, style: const TextStyle(color: AppColors.muted, height: 1.42, fontSize: 13)),
        ],
      ),
    );
  }
}

class _FocusRow extends StatelessWidget {
  const _FocusRow({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.yellow,
            child: Text(number, style: const TextStyle(color: AppColors.deepNavy, fontSize: 12, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.text, height: 1.38, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
