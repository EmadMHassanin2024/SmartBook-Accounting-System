class AccountMappingModel {
  final int id;
  final String movementType;
  final int accountId;
  final String? description;

  AccountMappingModel({
    required this.id,
    required this.movementType,
    required this.accountId,
    this.description,
  });

  factory AccountMappingModel.fromJson(Map<String, dynamic> json) {
    return AccountMappingModel(
      id: (json['id'] ?? json['Id'] ?? 0) as int,
      movementType: (json['movementType'] ?? json['MovementType'] ?? '').toString(),
      accountId: (json['accountId'] ?? json['AccountId'] ?? 0) as int,
      description: (json['description'] ?? json['Description'])?.toString(),
    );
  }
}