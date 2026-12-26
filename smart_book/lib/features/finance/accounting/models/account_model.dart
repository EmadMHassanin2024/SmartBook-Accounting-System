import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

class AccountModel extends Equatable {
  final int accountId;
  final String accountCode;
  final String accountName;
  final String accountType;
  final int? parentAccountId;
  final bool isMain;
  final double currentBalance;
  final List<AccountModel> children;

  const AccountModel({
    required this.accountId,
    required this.accountCode,
    required this.accountName,
    required this.accountType,
    this.parentAccountId,
    required this.isMain,
    required this.currentBalance,
    this.children = const [],
  });

  static dynamic _getValue(
      Map<String, dynamic> json,
      List<String> keys,
      ) {
    for (final key in keys) {
      if (json.containsKey(key)) return json[key];
    }

    for (final entry in json.entries) {
      for (final key in keys) {
        if (entry.key.toLowerCase() == key.toLowerCase()) {
          return entry.value;
        }
      }
    }

    return null;
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();

    if (value is String) {
      return int.tryParse(value.trim()) ??
          double.tryParse(value.trim())?.toInt() ??
          fallback;
    }

    return fallback;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;
    if (value is num) return value.toInt();

    if (value is String) {
      final text = value.trim();

      return int.tryParse(text) ??
          double.tryParse(text)?.toInt();
    }

    return null;
  }

  static double _parseDouble(
      dynamic value, {
        double fallback = 0.0,
      }) {
    if (value is num) return value.toDouble();

    if (value is String) {
      final normalized = value.trim().replaceAll(',', '');

      return double.tryParse(normalized) ?? fallback;
    }

    return fallback;
  }

  static bool _parseBool(
      dynamic value, {
        bool fallback = false,
      }) {
    if (value is bool) return value;
    if (value is num) return value != 0;

    if (value is String) {
      final normalized = value.trim().toLowerCase();

      if (normalized == 'true' ||
          normalized == '1' ||
          normalized == 'yes') {
        return true;
      }

      if (normalized == 'false' ||
          normalized == '0' ||
          normalized == 'no') {
        return false;
      }
    }

    return fallback;
  }

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    final rawChildren = _getValue(
      json,
      ['children', 'Children'],
    );

    final List<AccountModel> parsedChildren = [];

    if (rawChildren is List) {
      for (final item in rawChildren) {
        if (item is Map) {
          try {
            parsedChildren.add(
              AccountModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            );
          } catch (e) {
            debugPrint('[AccountModel] Child parse error: $e');
          }
        }
      }
    }

    final accountId = _parseInt(
      _getValue(
        json,
        ['accountId', 'AccountId', 'AccountID', 'id'],
      ),
    );

    final accountName = (
        _getValue(
          json,
          [
            'accountNameAr',
            'AccountNameAr',
            'accountName',
            'AccountName',
            'name',
          ],
        ) ??
            'بدون اسم'
    ).toString();

    final accountCode = (
        _getValue(
          json,
          ['accountCode', 'AccountCode', 'code'],
        ) ??
            ''
    ).toString();

    final accountType = (
        _getValue(
          json,
          ['accountType', 'AccountType', 'type'],
        ) ??
            ''
    ).toString();

    final parentAccountId = _parseNullableInt(
      _getValue(
        json,
        [
          'parentAccountId',
          'ParentAccountId',
          'ParentAccountID',
        ],
      ),
    );

    final isMain = _parseBool(
      _getValue(
        json,
        ['isMain', 'IsMain'],
      ),
    );

    final currentBalance = _parseDouble(
      _getValue(
        json,
        ['currentBalance', 'CurrentBalance', 'balance'],
      ),
    );

    if (accountId <= 0 || accountName == 'بدون اسم') {
      debugPrint(
        '[AccountModel] Suspicious account data: '
            'ID=$accountId, Name=$accountName, JSON=$json',
      );
    }

    return AccountModel(
      accountId: accountId,
      accountCode: accountCode,
      accountName: accountName,
      accountType: accountType,
      parentAccountId: parentAccountId,
      isMain: isMain,
      currentBalance: currentBalance,
      children: parsedChildren,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'AccountID': accountId,
      'AccountCode': accountCode,
      'AccountNameAr': accountName,
      'AccountType': int.tryParse(accountType) ?? accountType,
      'ParentAccountID': parentAccountId,
      'IsMain': isMain,
      'CurrentBalance': currentBalance,
      'children': children.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    accountId,
    accountCode,
    accountName,
    accountType,
    parentAccountId,
    isMain,
    currentBalance,
    children,
  ];
}