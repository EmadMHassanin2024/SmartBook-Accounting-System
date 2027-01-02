import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
class TrialBalanceItem extends Equatable {
  final String accountCode;
  final String accountName;

  /// مجاميع الحركات
  final double totalDebit;
  final double totalCredit;

  /// الرصيد النهائي
  final double balanceDebit;
  final double balanceCredit;

  const TrialBalanceItem({
    required this.accountCode,
    required this.accountName,
    required this.totalDebit,
    required this.totalCredit,
    required this.balanceDebit,
    required this.balanceCredit,
  });

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  factory TrialBalanceItem.fromJson(Map<String, dynamic> json) {
    return TrialBalanceItem(
      accountCode: json['accountCode']?.toString() ?? '',
      accountName: json['accountName']?.toString() ?? '',
      totalDebit: _parseDouble(json['totalDebit']),
      totalCredit: _parseDouble(json['totalCredit']),
      balanceDebit: _parseDouble(json['balanceDebit']),
      balanceCredit: _parseDouble(json['balanceCredit']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountCode': accountCode,
      'accountName': accountName,
      'totalDebit': totalDebit,
      'totalCredit': totalCredit,
      'balanceDebit': balanceDebit,
      'balanceCredit': balanceCredit,
    };
  }

  TrialBalanceItem copyWith({
    String? accountCode,
    String? accountName,
    double? totalDebit,
    double? totalCredit,
    double? balanceDebit,
    double? balanceCredit,
  }) {
    return TrialBalanceItem(
      accountCode: accountCode ?? this.accountCode,
      accountName: accountName ?? this.accountName,
      totalDebit: totalDebit ?? this.totalDebit,
      totalCredit: totalCredit ?? this.totalCredit,
      balanceDebit: balanceDebit ?? this.balanceDebit,
      balanceCredit: balanceCredit ?? this.balanceCredit,
    );
  }

  /// هل الحساب رصيده مدين؟
  bool get hasDebitBalance => balanceDebit >= 0.005;

  /// هل الحساب رصيده دائن؟
  bool get hasCreditBalance => balanceCredit >= 0.005;

  /// هل رصيد الحساب صفري عملياً؟
  bool get isZeroBalance =>
      balanceDebit.abs() < 0.005 && balanceCredit.abs() < 0.005;

  @override
  List<Object> get props => [
    accountCode,
    accountName,
    totalDebit,
    totalCredit,
    balanceDebit,
    balanceCredit,
  ];
}