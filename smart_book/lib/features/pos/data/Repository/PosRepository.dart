
import 'dart:convert';
import '../../../../../../../core/network/base_api_service.dart';


import '../../../../core/models/product_model.dart';


import '../../../../services/AuthService.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class PosRepository {

  // 1. ترحيل الفاتورة
  Future<bool> saveInvoice(List<CartItemModel> cartItems, String paymentType, {String? businessModule}) async {
    if (cartItems.isEmpty) return false;

    final String token = await AuthService.getToken();

    final double subTotal = cartItems.fold<double>(0.0, (sum, item) => sum + item.subTotal);
    final double vatAmount = cartItems.fold<double>(0.0, (sum, item) => sum + item.vatAmount,);
    final double totalAmount = subTotal + vatAmount;

    final String? normalizedModule =
    (businessModule != null && businessModule.trim().isNotEmpty)
        ? businessModule.trim()
        : null;

    final Map<String, dynamic> requestBody = {
      "invoiceDate": DateTime.now().toIso8601String(),
      "totalAmount": totalAmount,
      "paymentType": paymentType,
      "businessModule": normalizedModule,
      "description": "فاتورة صادرة من تطبيق فلاتر - SmartBook",

      "items": cartItems.map((item) => {
        "productId": int.tryParse(item.product.id.toString()) ?? 0,
        "quantity": item.quantity,
        "unitPrice": (item.product.price as num).toDouble(),
        "vatAmount": (item.vatAmount as num).toDouble(),
      }).toList(),
    };

    try {
      final response = await BaseApiService.postRequest(
          'Pos/save-invoice',
          requestBody);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('خطأ أثناء حفظ الفاتورة: $e');
    }
  }

  // 2. جلب جميع المنتجات
  Future<List<ProductModel>> getAllProducts() async {
    await AuthService.getToken();
    try {
      final dynamic data = await BaseApiService.getRequest('Products');
      final List<dynamic> list = data is List<dynamic>
          ? data
          : (data is Map<String, dynamic> && data['data'] is List<dynamic>
          ? data['data'] as List<dynamic>
          : throw Exception('صيغة بيانات المنتجات غير متوقعة'));

      return list
          .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception("خطأ أثناء جلب المنتجات: $e");
    }
  }
  // 3. جلب الفواتير
  Future<List<dynamic>> getAllInvoices() async {
    final String token = await AuthService.getToken(); // 💡 جلب التوكين داخلياً
    try {
      final response = await BaseApiService.getRequest('Invoices');
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}