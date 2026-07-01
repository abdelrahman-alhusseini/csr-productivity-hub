import 'package:flutter/material.dart';

import '../models/cross_sell.dart';
import '../theme/app_theme.dart';

class CrossSellTable extends StatelessWidget {
  const CrossSellTable({super.key, required this.items, this.showBonus = true});

  final List<CrossSell> items;
  final bool showBonus;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.blueSoft),
        border: TableBorder.all(color: AppColors.border, borderRadius: BorderRadius.circular(12)),
        columns: [
          const DataColumn(label: Text('Date')),
          const DataColumn(label: Text('Agent')),
          const DataColumn(label: Text('Job #')),
          const DataColumn(label: Text('Original')),
          const DataColumn(label: Text('Cross-Sell')),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Validated By')),
          if (showBonus) const DataColumn(label: Text('Bonus')),
        ],
        rows: items.map((item) {
          return DataRow(cells: [
            DataCell(Text('${item.dateBooked.month}/${item.dateBooked.day}/${item.dateBooked.year}')),
            DataCell(Text(item.agentName)),
            DataCell(Text(item.jobNumber)),
            DataCell(Text(item.originalCallType)),
            DataCell(Text(item.crossSellType)),
            DataCell(_StatusPill(status: item.status)),
            DataCell(Text(item.validatedBy ?? '-')),
            if (showBonus) DataCell(Text(item.earnsBonus ? '\$5.00' : '-')),
          ]);
        }).toList(),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final CrossSellStatus status;

  Color get color {
    switch (status) {
      case CrossSellStatus.pending:
        return AppColors.orange;
      case CrossSellStatus.needsReview:
        return AppColors.purple;
      case CrossSellStatus.validatedSold:
        return AppColors.green;
      case CrossSellStatus.validatedNotSold:
        return AppColors.blue;
      case CrossSellStatus.rejected:
        return AppColors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(999)),
      child: Text(status.label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}
