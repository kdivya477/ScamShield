class ScamReport {
  final int? id;
  final String userId;
  final int categoryId;

  final String title;
  final String description;

  final String? phoneNumber;
  final String? website;
  final String? email;
  final String? upiId;

  final String? city;
  final String? state;

  final double? lossAmount;
  final int? riskScore;

  final String status;
  final DateTime? createdAt;

  ScamReport({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.description,
    this.phoneNumber,
    this.website,
    this.email,
    this.upiId,
    this.city,
    this.state,
    this.lossAmount,
    this.riskScore,
    this.status = 'pending',
    this.createdAt,
  });
}
