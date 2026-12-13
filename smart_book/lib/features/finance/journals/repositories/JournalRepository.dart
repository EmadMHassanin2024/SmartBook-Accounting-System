
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_config.dart';
import '../../../invoices/models/invoice_model.dart';

import '../models/JournalDetailModel.dart';
import '../models/JournalModel.dart';

class JournalRepository {
  static const String baseUrl = AppConfig.baseUrl;

  static const double _tolerance = 0.01;

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    webOptions: WebOptions(
      dbName: 'SmartBookAuth',
      publicKey: 'SmartBookSecretKey',
    ),
  );

  // =========================================================
  // HTTP HEADERS
  // =========================================================

  Future<Map<String, String>> _buildHeaders({
    bool includeJson = true,
  }) async {
    final String? token = await _storage.read(key: 'auth_token');

    return {
      if (includeJson) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // =========================================================
  // RESPONSE HANDLING
  // =========================================================

  void _checkResponse(
      http.Response response, {
        List<int> successCodes = const [200],
      }) {
    if (!successCodes.contains(response.statusCode)) {
      String message = 'فشل تنفيذ الطلب';

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          message = decoded['message']?.toString() ??
              decoded['title']?.toString() ??
              decoded['error']?.toString() ??
              message;
        }
      } catch (_) {
        if (response.body.isNotEmpty) {
          message = response.body;
        }
      }

      throw Exception(
        '$message (HTTP ${response.statusCode})',
      );
    }
  }

  // =========================================================
  // ACCOUNT MAPPINGS
  // =========================================================

  Future<Map<String, int>> _getAccountMappingsMap() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/Accounts/mappings'),
        headers: await _buildHeaders(),
      );

      if (response.statusCode != 200) {
        return {};
      }

      final Map<String, dynamic> decoded =
      jsonDecode(response.body) as Map<String, dynamic>;

      final List<dynamic> dataList =
          decoded['data'] as List<dynamic>? ?? [];

      final Map<String, int> result = {};

      for (final item in dataList) {
        if (item is! Map) continue;

        final String movementType =
        (item['movementType'] ??
            item['MovementType'] ??
            '')
            .toString()
            .trim();

        final accountValue =
            item['accountId'] ?? item['AccountId'];

        final int? accountId =
        accountValue is num ? accountValue.toInt() : null;

        if (movementType.isNotEmpty &&
            accountId != null &&
            accountId > 0) {
          result[movementType] = accountId;
        }
      }

      return result;
    } catch (_) {
      return {};
    }
  }

  // =========================================================
  // JOURNAL DETAILS VALIDATION
  // =========================================================

  void _validateJournalDetails(
      List<JournalDetailModel> details,
      ) {
    if (details.isEmpty) {
      throw Exception('القيد يجب أن يحتوي على تفاصيل.');
    }

    for (final detail in details) {
      if (detail.accountId == null || detail.accountId! <= 0) {
        throw Exception('يوجد حساب غير صالح داخل القيد.');
      }

      if (detail.debit < 0 || detail.credit < 0) {
        throw Exception(
          'لا يمكن أن تكون قيمة المدين أو الدائن سالبة.',
        );
      }

      if (detail.debit > 0 && detail.credit > 0) {
        throw Exception(
          'لا يمكن تسجيل مدين ودائن في نفس سطر القيد.',
        );
      }
    }

    final double totalDebit = details.fold<double>(
      0,
          (sum, item) => sum + item.debit,
    );

    final double totalCredit = details.fold<double>(
      0,
          (sum, item) => sum + item.credit,
    );

    if ((totalDebit - totalCredit).abs() > _tolerance) {
      throw Exception(
        'القيد غير متوازن. '
            'المدين: $totalDebit '
            'والدائن: $totalCredit',
      );
    }
  }

  // =========================================================
  // JOURNAL REQUEST BODY
  // =========================================================

  Map<String, dynamic> _buildJournalBody(
      JournalModel journal,
      ) {
    _validateJournalDetails(journal.details);

    return {
      'entryDate': journal.entryDate,
      if (journal.referenceNo != null &&
          journal.referenceNo!.trim().isNotEmpty)
        'referenceNo': journal.referenceNo,
      'description': journal.description,
      if (journal.businessModule != null &&
          journal.businessModule!.trim().isNotEmpty)
        'businessModule': journal.businessModule,
      'details': journal.details.map((d) => d.toJson()).toList(),
    };
  }

  // =========================================================
  // POST JOURNAL
  // =========================================================

  Future<bool> postJournal(int entryId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/JournalEntries/$entryId/post'),
        headers: await _buildHeaders(),
      );

      _checkResponse(
        response,
        successCodes: [200, 204],
      );

      return true;
    } catch (e) {
      throw Exception('خطأ أثناء ترحيل القيد: $e');
    }
  }

  // =========================================================
  // GET ALL JOURNALS
  // =========================================================

  Future<List<JournalModel>> getAllJournals({
    String? businessModule,
  }) async {
    try {
      final String cleanModule = businessModule?.trim() ?? '';

      final Uri uri = Uri.parse(
        '$baseUrl/JournalEntries',
      ).replace(
        queryParameters: cleanModule.isNotEmpty
            ? {'businessModule': cleanModule}
            : null,
      );

      final response = await http.get(
        uri,
        headers: await _buildHeaders(),
      );

      _checkResponse(response);

      final Map<String, dynamic> responseData =
      jsonDecode(response.body) as Map<String, dynamic>;

      final List<dynamic> data =
          responseData['data'] as List<dynamic>? ?? [];

      return data
          .map(
            (item) => JournalModel.fromJson(
          item as Map<String, dynamic>,
        ),
      )
          .toList();
    } catch (e) {
      throw Exception('خطأ أثناء جلب القيود: $e');
    }
  }

  // =========================================================
  // CREATE AUTOMATIC JOURNAL FROM INVOICE
  // =========================================================

  Future<void> createAutomaticJournalFromInvoice(
      InvoiceModel invoice, {
        String? businessModule,
        int? cashAccountId,
        int? salesAccountId,
        int? taxAccountId,
      }) async {
    try {
      if (invoice.totalAmount <= 0) {
        throw Exception(
          'قيمة الفاتورة يجب أن تكون أكبر من صفر.',
        );
      }

      final Map<String, int> mappings =
      (cashAccountId == null || salesAccountId == null)
          ? await _getAccountMappingsMap()
          : {};

      final int? resolvedCashAccountId =
          cashAccountId ?? mappings['CashCollection'];

      final int? resolvedSalesAccountId =
          salesAccountId ?? mappings['SalesRevenue'];

      // التحقق من حساب الصندوق
      if (resolvedCashAccountId == null) {
        throw Exception(
          'لم يتم تحديد حساب الصندوق. يرجى ضبط خريطة الحسابات.',
        );
      }

      if (resolvedCashAccountId <= 0) {
        throw Exception('رقم حساب الصندوق غير صالح.');
      }

      // التحقق من حساب المبيعات
      if (resolvedSalesAccountId == null) {
        throw Exception(
          'لم يتم تحديد حساب المبيعات. يرجى ضبط خريطة الحسابات.',
        );
      }

      if (resolvedSalesAccountId <= 0) {
        throw Exception('رقم حساب المبيعات غير صالح.');
      }

      final List<JournalDetailModel> journalDetails = [];

      // الصندوق: مدين
      journalDetails.add(
        JournalDetailModel(
          accountId: resolvedCashAccountId,
          accountName: 'الصندوق',
          debit: invoice.totalAmount,
          credit: 0.0,
          description:
          'تحصيل فاتورة رقم ${invoice.invoiceNumber}',
        ),
      );

      // المبيعات: دائن
      final double salesAmount = invoice.tax > 0
          ? invoice.subTotal
          : invoice.totalAmount;

      journalDetails.add(
        JournalDetailModel(
          accountId: resolvedSalesAccountId,
          accountName: 'المبيعات',
          debit: 0.0,
          credit: salesAmount,
          description:
          'مبيعات فاتورة رقم ${invoice.invoiceNumber}',
        ),
      );

      // ضريبة القيمة المضافة: دائن
      if (invoice.tax > 0) {
        if (taxAccountId == null) {
          throw Exception(
            'يجب تحديد حساب ضريبة القيمة المضافة.',
          );
        }

        if (taxAccountId <= 0) {
          throw Exception(
            'رقم حساب ضريبة القيمة المضافة غير صالح.',
          );
        }

        journalDetails.add(
          JournalDetailModel(
            accountId: taxAccountId,
            accountName: 'ضريبة القيمة المضافة',
            debit: 0.0,
            credit: invoice.tax,
            description:
            'ضريبة فاتورة رقم ${invoice.invoiceNumber}',
          ),
        );
      }

      final double totalDebit = journalDetails.fold<double>(
        0,
            (sum, item) => sum + item.debit,
      );

      final double totalCredit = journalDetails.fold<double>(
        0,
            (sum, item) => sum + item.credit,
      );

      final journal = JournalModel(
        entryId: 0,
        referenceNo: invoice.invoiceNumber,
        description:
        'مبيعات فاتورة رقم ${invoice.invoiceNumber}',
        businessModule: businessModule,
        entryDate: invoice.date,
        totalDebit: totalDebit,
        totalCredit: totalCredit,
        details: journalDetails,
      );

      await saveJournal(journal);
    } catch (e) {
      throw Exception(
        'خطأ في إنشاء القيد التلقائي: $e',
      );
    }
  }

  // =========================================================
  // SAVE JOURNAL
  // =========================================================

  Future<bool> saveJournal(JournalModel journal) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/JournalEntries'),
        headers: await _buildHeaders(),
        body: jsonEncode(_buildJournalBody(journal)),
      );

      _checkResponse(
        response,
        successCodes: [200, 201],
      );

      return true;
    } catch (e) {
      throw Exception('خطأ أثناء حفظ القيد: $e');
    }
  }

  // =========================================================
  // UPDATE JOURNAL
  // =========================================================

  Future<bool> updateJournal(
      int entryId,
      JournalModel journal,
      ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/JournalEntries/$entryId'),
        headers: await _buildHeaders(),
        body: jsonEncode(_buildJournalBody(journal)),
      );

      _checkResponse(
        response,
        successCodes: [200, 204],
      );

      return true;
    } catch (e) {
      throw Exception('خطأ أثناء تعديل القيد: $e');
    }
  }

  // =========================================================
  // DELETE JOURNAL
  // =========================================================

  Future<bool> deleteJournal(int entryId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/JournalEntries/$entryId'),
        headers: await _buildHeaders(
          includeJson: false,
        ),
      );

      _checkResponse(
        response,
        successCodes: [200, 204],
      );

      return true;
    } catch (e) {
      throw Exception('خطأ أثناء حذف القيد: $e');
    }
  }
}
