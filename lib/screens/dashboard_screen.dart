import 'package:flutter/material.dart';

import '../models/cross_sell.dart';
import '../services/cross_sell_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/cross_sell_table.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.store, required this.goToAdd});

  final CrossSellStore store;
  final VoidCallback goToAdd;

  @override
  Widget build(BuildContext context) {
    final items = store.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'CSR Productivity & Sales Tracking Hub',
                subtitle: 'Track cross-sells, standardize emails/tickets, and give supervisors cleaner visibility.',
              ),
            ),
            FilledButton.icon(
              onPressed: goToAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add Cross-Sell'),
            ),
          ],
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 60) / 4;
            return Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                SizedBox(width: cardWidth, child: StatCard(title: 'Submitted', value: '${items.length}', icon: Icons.assignment_add, color: AppColors.blue)),
                SizedBox(width: cardWidth, child: StatCard(title: 'Pending', value: '${store.countByStatus(CrossSellStatus.pending)}', icon: Icons.hourglass_top, color: AppColors.orange)),
                SizedBox(width: cardWidth, child: StatCard(title: 'Validated Sold', value: '${store.countByStatus(CrossSellStatus.validatedSold)}', icon: Icons.verified, color: AppColors.green)),
                SizedBox(width: cardWidth, child: StatCard(title: 'Estimated Bonus', value: '\$${store.totalBonus.toStringAsFixed(0)}', icon: Icons.attach_money, color: AppColors.purple)),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _OpportunityCard()),
            const SizedBox(width: 20),
            Expanded(child: _ProcessCard()),
          ],
        ),
        const SizedBox(height: 22),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Recent Cross-Sells', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              CrossSellTable(items: items.take(5).toList()),
            ],
          ),
        ),
      ],
    );
  }
}

class _OpportunityCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Why it matters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          SizedBox(height: 12),
          _Bullet(text: 'Agents can track their own cross-sells instead of saving links manually.'),
          _Bullet(text: 'Supervisors keep validation control while getting a cleaner review queue.'),
          _Bullet(text: 'Templates reduce messy emails, unclear tickets, and missing details.'),
          _Bullet(text: 'Reports show opportunities, repeated issues, and documentation quality.'),
        ],
      ),
    );
  }
}

class _ProcessCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cross-sell flow', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          SizedBox(height: 12),
          _Step(number: '1', text: 'Agent submits cross-sell with job number and link.'),
          _Step(number: '2', text: 'Supervisor validates or rejects with a reason.'),
          _Step(number: '3', text: 'Sold/not sold status is tracked for bonus visibility.'),
          _Step(number: '4', text: 'Weekly report can be exported for review.'),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.text, height: 1.35))),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(radius: 13, backgroundColor: AppColors.blue, child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.text, height: 1.35))),
        ],
      ),
    );
  }
}
