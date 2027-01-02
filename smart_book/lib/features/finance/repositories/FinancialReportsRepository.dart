
import 'dart:convert';
import 'package:flutter/material.dart'; // ضرورية لـ debugPrint
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/app_config.dart';
import '../../../core/packages.dart';
import '../AccountMappingModel.dart';
import '../TrialBalance/models/TrialBalanceItem.dart';
import '../accounting/models/account_model.dart';
import '../adjustments/models/adjustment_entry.dart';
// 💡 تأكد من استيراد الموديل الخاص بالحركات (يرجى التأكد من المسار الصحيح)
import '../ledger/models/ledger_transaction_model.dart';

class FinancialReportsRepository {
  static const String baseUrl = AppConfig.baseUrl;
  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    String? token = await _storage.read(key: 'auth_token');
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }
// 6. جلب إعدادات ربط الحسابات حسب نوع الحركة
  Future<List<AccountMappingModel>> getAccountMappings() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Accounts/mappings'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseBody = json.decode(response.body);
      final List<dynamic> dataList = responseBody['data'] as List<dynamic>? ?? [];
      return dataList
          .map((item) => AccountMappingModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception("فشل جلب ربط الحسابات: ${response.statusCode}");
    }
  }
  // 1. ميزان المراجعة
// 1. ميزان المراجعة
  Future<List<TrialBalanceItem>> getTrialBalance(DateTime date) async {
    final uri = Uri.parse('$baseUrl/FinancialReports/trial-balance').replace(
      queryParameters: {'date': date.toIso8601String()},
    );

    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final dataList = decoded is Map<String, dynamic>
          ? (decoded['data'] as List<dynamic>? ?? const [])
          : (decoded as List<dynamic>? ?? const []);

      return dataList
          .map((item) => TrialBalanceItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('فشل جلب ميزان المراجعة: ${response.statusCode}');
  }
  // 2. قيود التسويات
  Future<List<AdjustmentEntry>> getAdjustments(DateTime date) async {
    final response = await http.get(
      Uri.parse('$baseUrl/FinancialReports/adjustments?date=${date.toIso8601String()}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => AdjustmentEntry.fromJson(json)).toList();
    }
    throw Exception("فشل جلب التسويات: ${response.statusCode}");
  }

  // 3. جلب الحسابات
  Future<List<AccountModel>> getAccounts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/FinancialReports/Accounts'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseBody = json.decode(response.body);
      final List<dynamic> dataList = responseBody['data'] as List<dynamic>;
      return dataList.map((json) => AccountModel.fromJson(json as Map<String, dynamic>)).toList();
    } else {
      throw Exception("فشل جلب الحسابات: ${response.statusCode}");
    }
  }

  // 4. حفظ التسويات
  Future<void> saveAdjustment(AdjustmentEntry transaction) async {
    final response = await http.post(
      Uri.parse('$baseUrl/FinancialReports/adjustments/save'),
      headers: await _getHeaders(),
      body: json.encode(transaction.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint("Server Error: ${response.body}");
      throw Exception("فشل حفظ التسوية: ${response.statusCode}");
    }
  }

  // 5. جلب دفتر الأستاذ (تم التعديل للتعامل مع هيكل JSON الجديد)

  Future<List<LedgerTransaction>> getAccountLedger(
      int accountId, {
        String? fromDate,
        String? toDate,
      }) async {
    final queryParams = <String, String>{
      'accountId': accountId.toString(),
      if (fromDate != null && fromDate.trim().isNotEmpty) 'from': fromDate.trim(),
      if (toDate != null && toDate.trim().isNotEmpty) 'to': toDate.trim(),
    };

    final uri = Uri.parse('$baseUrl/FinancialReports/Ledger').replace(
      queryParameters: queryParams,
    );

    final response = await http.get(
      uri,
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> dataList = decoded is Map<String, dynamic>
          ? (decoded['data'] as List<dynamic>? ?? const [])
          : (decoded as List<dynamic>? ?? const []);

      return dataList
          .map((item) => LedgerTransaction.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('خطأ ${response.statusCode}: ${response.body}');
    }
  }


}

