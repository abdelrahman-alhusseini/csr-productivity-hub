import 'package:flutter/material.dart';

import '../models/cross_sell.dart';
import '../services/cross_sell_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

class ValidateCrossSellsScreen extends StatefulWidget {
  const ValidateCrossSellsScreen({super.key, required this.store});

  final CrossSellStore store;

  @override
  State<ValidateCrossSellsScreen> createState() => _ValidateCrossSellsScreenState();
}

class _ValidateCrossSellsScreenState extends State<ValidateCrossSellsScreen> {
  String decision = 'Validated (Sold)';
  final reason = TextEditingController();

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = widget.store.items.where((item) => item.status == CrossSellStatus.pending || item.status == CrossSellStatus.needsReview).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Validate Cross-Sells',
          subtitle: 'Supervisor view: validate, reject, or mark opportunities as sold/not sold.',
        ),
        const SizedBox(height: 22),
        if (pending.isEmpty)
          const AppCard(child: Center(child: Padding(padding: EdgeInsets.all(30), child: Text('No pending cross-sells to validate.'))))
        else
          ...pending.map(_validationCard),
      ],
    );
  }

  Widget _validationCard(CrossSell item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item.crossSellType} cross-sell from ${item.originalCallType}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  _line('Submitted by', item.agentName),
                  _line('Job Number', item.jobNumber),
                  _line('Job Link', item.jobLink),
                  _line('Customer', item.customerName ?? '-'),
                  _line('Notes', item.notes),
                ],
              ),
            ),
            const SizedBox(width: 22),
            SizedBox(
              width: 360,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: decision,
                    items: const ['Validated (Sold)', 'Validated (Not Sold)', 'Needs Review', 'Rejected']
                        .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                        .toList(),
                    onChanged: (value) => setState(() => decision = value!),
                    decoration: const InputDecoration(labelText: 'Validation Decision'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reason,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Reason / Notes (Optional)'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(onPressed: () => _apply(item, CrossSellStatus.needsReview), child: const Text('Needs Review'))),
                      const SizedBox(width: 10),
                      Expanded(child: FilledButton(onPressed: () => _apply(item, _selectedStatus()), child: const Text('Apply'))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: AppColors.text, height: 1.35),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w900)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  CrossSellStatus _selectedStatus() {
    switch (decision) {
      case 'Validated (Sold)':
        return CrossSellStatus.validatedSold;
      case 'Validated (Not Sold)':
        return CrossSellStatus.validatedNotSold;
      case 'Rejected':
        return CrossSellStatus.rejected;
      default:
        return CrossSellStatus.needsReview;
    }
  }

  void _apply(CrossSell item, CrossSellStatus status) {
    widget.store.updateStatus(item.id, status, validatedBy: 'Supervisor Demo', reason: reason.text.trim().isEmpty ? null : reason.text.trim());
    reason.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Updated ${item.jobNumber} to ${status.label}.')));
  }
}
