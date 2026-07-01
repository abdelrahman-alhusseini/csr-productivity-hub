import 'package:flutter/material.dart';

import '../models/cross_sell.dart';
import '../services/cross_sell_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, required this.store});

  final CrossSellStore store;

  @override
  Widget build(BuildContext context) {
    final items = store.items;
    final byAgent = <String, int>{};
    for (final item in items) {
      byAgent[item.agentName] = (byAgent[item.agentName] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Reports & Export',
          subtitle: 'Supervisor view for weekly cross-sell visibility and repeated issue tracking.',
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cross-Sell Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 16),
                    _metric('Total Submitted', '${items.length}'),
                    _metric('Pending Validation', '${store.countByStatus(CrossSellStatus.pending)}'),
                    _metric('Validated Sold', '${store.countByStatus(CrossSellStatus.validatedSold)}'),
                    _metric('Validated Not Sold', '${store.countByStatus(CrossSellStatus.validatedNotSold)}'),
                    _metric('Rejected', '${store.countByStatus(CrossSellStatus.rejected)}'),
                    _metric('Estimated Bonus', '\$${store.totalBonus.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Top Agents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    ...byAgent.entries.map((entry) => _agentRow(entry.key, entry.value)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: 320,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Export Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    const Text('Demo buttons only. In the real version these can export Excel/CSV or schedule a weekly email report.', style: TextStyle(color: AppColors.muted, height: 1.4)),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.table_chart), label: const Text('Export to Excel'))),
                    const SizedBox(height: 10),
                    SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.schedule_send), label: const Text('Schedule Weekly Report'))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metric(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700))),
          Text(value, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _agentRow(String name, int submitted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const CircleAvatar(radius: 14, backgroundColor: AppColors.blue, child: Icon(Icons.person, color: Colors.white, size: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w800))),
          Text('$submitted submitted', style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
