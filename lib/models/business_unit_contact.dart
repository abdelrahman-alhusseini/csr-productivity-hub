class BusinessUnitContact {
  const BusinessUnitContact({
    required this.businessUnit,
    required this.email,
    this.title = '',
    this.taskAssignment = '',
    this.comments = '',
  });

  final String businessUnit;
  final String email;
  final String title;
  final String taskAssignment;
  final String comments;

  String get displayName => businessUnit;
}
