import 'package:equatable/equatable.dart';

class JournalDetailModel extends Equatable {
  final int accountId;
  final String accountName;
  final double debit;
  final double credit;
  final String? description;

  const JournalDetailModel({
    required this.accountId,
    required this.accountName,
    required this.debit,
    required this.credit,
    this.description,
  });

  factory JournalDetailModel.fromJson(Map<String, dynamic> json) {
    return JournalDetailModel(
      accountId: json['accountId'] ?? 0,
      accountName: json['accountName'] ?? '',
      debit: (json['debit'] as num?)?.toDouble() ?? 0.0,
      credit: (json['credit'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'accountName': accountName,
      'debit': debit,
      'credit': credit,
      if (description != null && description!.isNotEmpty)
        'description': description,
    };
  }

  JournalDetailModel copyWith({
    int? accountId,
    String? accountName,
    double? debit,
    double? credit,
    String? description,
  }) {
    return JournalDetailModel(
      accountId: accountId ?? this.accountId,
      accountName: accountName ?? this.accountName,
      debit: debit ?? this.debit,
      credit: credit ?? this.credit,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [
    accountId,
    accountName,
    debit,
    credit,
    description,
  ];
}