import 'package:flutter/material.dart';

import '../models/cross_sell.dart';

class CrossSellStore extends ChangeNotifier {
  final List<CrossSell> _items = [
    CrossSell(
      id: '1',
      agentName: 'Abdelrahman H.',
      originalCallType: 'HVAC',
      crossSellType: 'Plumbing',
      jobNumber: '123456789',
      jobLink: 'https://servicetitan.com/jobs/123456789',
      originalJobLink: 'https://servicetitan.com/jobs/987654321',
      customerName: 'John Smith',
      dateBooked: DateTime(2026, 6, 12),
      notes: 'Customer called for HVAC no cooling. Asked about plumbing and booked leaking faucet.',
      status: CrossSellStatus.pending,
    ),
    CrossSell(
      id: '2',
      agentName: 'Sarah K.',
      originalCallType: 'Plumbing',
      crossSellType: 'Electrical',
      jobNumber: '123456790',
      jobLink: 'https://servicetitan.com/jobs/123456790',
      customerName: 'Lisa Ray',
      dateBooked: DateTime(2026, 6, 11),
      notes: 'Customer had a drain issue. Agent asked about electrical needs and booked outlet concern.',
      status: CrossSellStatus.validatedSold,
      validatedBy: 'Mike S.',
    ),
    CrossSell(
      id: '3',
      agentName: 'Abdelrahman H.',
      originalCallType: 'Electrical',
      crossSellType: 'HVAC',
      jobNumber: '123456791',
      jobLink: 'https://servicetitan.com/jobs/123456791',
      customerName: 'Mona A.',
      dateBooked: DateTime(2026, 6, 10),
      notes: 'Customer called for outlet issue. Agent asked about HVAC and booked maintenance visit.',
      status: CrossSellStatus.validatedNotSold,
      validatedBy: 'Bayan S.',
    ),
    CrossSell(
      id: '4',
      agentName: 'Khaled M.',
      originalCallType: 'HVAC',
      crossSellType: 'Plumbing',
      jobNumber: '123456792',
      jobLink: 'https://servicetitan.com/jobs/123456792',
      customerName: 'Robert Rose',
      dateBooked: DateTime(2026, 6, 9),
      notes: 'Rejected because customer already requested plumbing before agent offered it.',
      status: CrossSellStatus.rejected,
      validatedBy: 'Mike S.',
      rejectionReason: 'Customer already requested the second service.',
    ),
  ];

  List<CrossSell> get items => List.unmodifiable(_items);

  int countByStatus(CrossSellStatus status) => _items.where((item) => item.status == status).length;
  double get totalBonus => _items.fold(0, (total, item) => total + item.bonusAmount);

  void add(CrossSell crossSell) {
    _items.insert(0, crossSell);
    notifyListeners();
  }

  void updateStatus(String id, CrossSellStatus status, {String? validatedBy, String? reason}) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _items[index].status = status;
    _items[index].validatedBy = validatedBy;
    _items[index].rejectionReason = reason;
    notifyListeners();
  }
}
