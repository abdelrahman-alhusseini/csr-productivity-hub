enum CrossSellStatus {
  pending,
  needsReview,
  validatedSold,
  validatedNotSold,
  rejected,
}

class CrossSell {
  CrossSell({
    required this.id,
    required this.agentName,
    required this.originalCallType,
    required this.crossSellType,
    required this.jobNumber,
    required this.jobLink,
    this.originalJobLink,
    this.customerName,
    required this.dateBooked,
    required this.notes,
    required this.status,
    this.validatedBy,
    this.rejectionReason,
  });

  final String id;
  final String agentName;
  final String originalCallType;
  final String crossSellType;
  final String jobNumber;
  final String jobLink;
  final String? originalJobLink;
  final String? customerName;
  final DateTime dateBooked;
  final String notes;
  CrossSellStatus status;
  String? validatedBy;
  String? rejectionReason;

  bool get earnsBonus => status == CrossSellStatus.validatedSold;
  double get bonusAmount => earnsBonus ? 5 : 0;
}

extension CrossSellStatusLabel on CrossSellStatus {
  String get label {
    switch (this) {
      case CrossSellStatus.pending:
        return 'Pending Validation';
      case CrossSellStatus.needsReview:
        return 'Needs Review';
      case CrossSellStatus.validatedSold:
        return 'Validated (Sold)';
      case CrossSellStatus.validatedNotSold:
        return 'Validated (Not Sold)';
      case CrossSellStatus.rejected:
        return 'Rejected';
    }
  }
}
