import 'package:flutter/material.dart';

import '../services/cross_sell_store.dart';
import '../widgets/app_card.dart';
import '../widgets/cross_sell_table.dart';
import '../widgets/section_header.dart';

class MyCrossSellsScreen extends StatelessWidget {
  const MyCrossSellsScreen({super.key, required this.store});

  final CrossSellStore store;

  @override
  Widget build(BuildContext context) {
    final myItems = store.items.where((item) => item.agentName == 'Abdelrahman H.').toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'My Cross-Sells',
          subtitle: 'Agent view: track submitted cross-sells, validation status, sold status, and bonus visibility.',
        ),
        const SizedBox(height: 22),
        AppCard(child: CrossSellTable(items: myItems)),
      ],
    );
  }
}
