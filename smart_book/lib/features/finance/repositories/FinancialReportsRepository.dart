import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_config.dart';
import '../AccountMappingModel.dart';
import '../TrialBalance/models/TrialBalanceItem.dart';
import '../accounting/models/account_model.dart';
import '../adjustments/models/adjustment_entry.dart';
import '../ledger/models/ledger_transaction_model.dart';

class FinancialReportsRepository {
  static const String baseUrl = AppConfig.baseUrl;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    final String? token = await _storage.read(key: 'auth_token');

    debugPrint(
      '[FinancialReportsRepository] Token exists: '
          '${token != null && token.isNotEmpty}',
    );

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // ------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw FormatException(
      'Expected JSON object but received ${value.runtimeType}',
    );
  }

  dynamic _getValue(
      Map<String, dynamic> json,
      List<String> possibleKeys,
      ) {
    for (final key in possibleKeys) {
      if (json.containsKey(key)) return json[key];
    }

    // محاولة مطابقة أسماء الحقول دون اعتبار حالة الأحرف.
    for (final entry in json.entries) {
      for (final key in possibleKeys) {
        if (entry.key.toLowerCase() == key.toLowerCase()) {
          return entry.value;
        }
      }
    }

    return null;
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;

    if (decoded is! Map) {
      throw FormatException(
        'Unexpected API response type: ${decoded.runtimeType}',
      );
    }

    final map = _asMap(decoded);

    if (map['success'] == false) {
      throw Exception(
        map['message']?.toString() ?? 'فشل جلب البيانات من الخادم',
      );
    }

    dynamic data = _getValue(map, ['data', 'Data']);

    if (data is List) return data;

    if (data is Map) {
      final dataMap = _asMap(data);

      final items = _getValue(
        dataMap,
        ['items', 'Items', 'accounts', 'Accounts', 'results'],
      );

      if (items is List) return items;
    }

    final items = _getValue(
      map,
      ['items', 'Items', 'accounts', 'Accounts', 'results'],
    );

    if (items is List) return items;

    return const [];
  }

  // ------------------------------------------------------------
  // Account Mappings
  // ------------------------------------------------------------

  Future<List<AccountMappingModel>> getAccountMappings() async {
    final uri = Uri.parse('$baseUrl/Accounts/mappings');

    debugPrint('[AccountMappings] GET $uri');

    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );

    debugPrint('[AccountMappings] Status: ${response.statusCode}');
    debugPrint('[AccountMappings] Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل جلب ربط الحسابات: ${response.statusCode}',
      );
    }

    final decoded = json.decode(response.body);
    final dataList = _extractList(decoded);

    return dataList
        .map((item) => AccountMappingModel.fromJson(_asMap(item)))
        .toList();
  }

  // ------------------------------------------------------------
  // Trial Balance
  // ------------------------------------------------------------

  Future<List<TrialBalanceItem>> getTrialBalance(DateTime date) async {
    final uri = Uri.parse(
      '$baseUrl/FinancialReports/trial-balance'
          '?date=${date.toIso8601String()}',
    );

    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );

    debugPrint('[TrialBalance] Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل جلب ميزان المراجعة: ${response.statusCode}',
      );
    }

    final decoded = json.decode(response.body);
    final data = _extractList(decoded);

    return data
        .map((item) => TrialBalanceItem.fromJson(_asMap(item)))
        .toList();
  }

  // ------------------------------------------------------------
  // Adjustments
  // ------------------------------------------------------------

  Future<List<AdjustmentEntry>> getAdjustments(DateTime date) async {
    final uri = Uri.parse(
      '$baseUrl/FinancialReports/adjustments'
          '?date=${date.toIso8601String()}',
    );

    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );

    debugPrint('[Adjustments] Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل جلب التسويات: ${response.statusCode}',
      );
    }

    final decoded = json.decode(response.body);
    final data = _extractList(decoded);

    return data
        .map((item) => AdjustmentEntry.fromJson(_asMap(item)))
        .toList();
  }

  // ------------------------------------------------------------
  // Accounts
  // ------------------------------------------------------------

  Future<List<AccountModel>> getAccounts({String? businessModule}) async {
    final queryParams = <String, String>{
      if (businessModule != null && businessModule.isNotEmpty)
        'businessModule': businessModule,
    };
    final uri = Uri.parse('$baseUrl/FinancialReports/Accounts').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );



    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );

;

    if (response.statusCode != 200) {
      throw Exception(
        'فشل جلب الحسابات. HTTP ${response.statusCode}: '
            '${response.body}',
      );
    }

    dynamic decoded;

    try {
      decoded = json.decode(response.body);
    } catch (e) {
      debugPrint('[Accounts] JSON decode error: $e');
      throw Exception('استجابة الحسابات ليست JSON صالحًا: $e');
    }

    debugPrint('[Accounts] Decoded type: ${decoded.runtimeType}');

    final dataList = _extractList(decoded);

    debugPrint('[Accounts] Raw accounts count: ${dataList.length}');

    final List<AccountModel> accounts = [];
    final Set<int> visitedIds = {};

    void parseAccount(dynamic item, {int level = 0}) {
      try {
        final map = _asMap(item);

        final account = AccountModel.fromJson(map);



        if (account.accountId > 0 &&
            visitedIds.add(account.accountId)) {
          accounts.add(account);
        }

        // إضافة الحسابات الفرعية للقائمة أيضًا.
        for (final child in account.children) {
          parseAccount(child.toJson(), level: level + 1);
        }
      } catch (e, stack) {
        debugPrint('[Accounts] Parse error: $e');
        debugPrint('[Accounts] Invalid item: $item');
        debugPrint('$stack');
      }
    }

    for (final item in dataList) {
      parseAccount(item);
    }


    if (dataList.isNotEmpty && accounts.isEmpty) {
      throw Exception(
        'وصلت بيانات من الخادم، لكن لم يتم تحويل أي حساب بنجاح. '
            'راجع أسماء الحقول في سجل Accounts.',
      );
    }

    return accounts;
  }

  // ------------------------------------------------------------
  // Ledger
  // ------------------------------------------------------------

  Future<List<LedgerTransaction>> getAccountLedger(
      int accountId, {
        String? fromDate,
        String? toDate,
        String? businessModule,
      }) async {
    final queryParams = <String, String>{
      'accountId': accountId.toString(),
      if (fromDate != null && fromDate.isNotEmpty) 'from': fromDate,
      if (toDate != null && toDate.isNotEmpty) 'to': toDate,
      if (businessModule != null && businessModule.isNotEmpty)
        'businessModule': businessModule,
    };

    final uri = Uri.parse('$baseUrl/FinancialReports/Ledger').replace(
      queryParameters: queryParams,
    );



    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );


    if (response.statusCode != 200) {
      throw Exception(
        'خطأ ${response.statusCode}: ${response.body}',
      );
    }

    final decoded = json.decode(response.body);
    final dataList = _extractList(decoded);


    final transactions = dataList.map((item) {
      return LedgerTransaction.fromJson(_asMap(item));
    }).toList();


    return transactions;
  }

  // ------------------------------------------------------------
  // Save Adjustment
  // ------------------------------------------------------------

  Future<void> saveAdjustment(AdjustmentEntry transaction) async {
    final uri = Uri.parse(
      '$baseUrl/FinancialReports/adjustments/save',
    );

    final response = await http.post(
      uri,
      headers: await _getHeaders(),
      body: json.encode(transaction.toJson()),
    );

    debugPrint('[SaveAdjustment] Status: ${response.statusCode}');
    debugPrint('[SaveAdjustment] Body: ${response.body}');

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        'فشل حفظ التسوية: ${response.statusCode} ${response.body}',
      );
    }
  }
}