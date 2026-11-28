
import 'package:smart_book/features/pos/auth_exports.dart';




class PosCubit extends Cubit<PosState> {
  final PosRepository _posService;
  final InventoryCubit _inventoryCubit;

  StreamSubscription<InventoryState>? _inventorySubscription;
  Timer? _searchDebounce;

  String? _currentActivity;
  final List<CartItemModel> _currentCart = [];
  List<ProductModel> _allProducts = [];
  String _currentSearchQuery = '';

  String? get activeActivityName =>
      _inventoryCubit.activityName ?? _currentActivity;

  BusinessExtension? get activeExtension => _currentExtension;

  PosCubit(this._posService, this._inventoryCubit) : super(PosInitial()) {
    _inventorySubscription = _inventoryCubit.stream.listen((invState) {
      if (isClosed) return;
      _syncFromInventory(invState);
    });
    initialize();
  }

  @override
  Future<void> close() async {
    await _inventorySubscription?.cancel();
    _searchDebounce?.cancel();
    return super.close();
  }

  void _syncFromInventory(InventoryState invState) {
    if (isClosed) return;

    final activity = _inventoryCubit.activityName;
    if (activity != null && activity.trim().isNotEmpty) {
      _currentActivity = activity.trim();
    }

    final extension = _mapActivityToExtension(_currentActivity);

    if (invState is InventoryLoading) {
      emit(PosLoadingProducts(extension: extension));
      return;
    }

    if (invState is InventoryError) {
      emit(PosError(invState.message, extension: extension));
      return;
    }

    if (invState is InventoryLoaded) {
      _allProducts = List<ProductModel>.from(invState.allProducts);
      _emitLoaded(extension: extension);
    }
  }

  Future<void> initialize() async {
    if (isClosed) return;

    final invState = _inventoryCubit.state;
    if (invState is InventoryLoaded) {
      _syncFromInventory(invState);
      return;
    }

    final extension = _mapActivityToExtension(_inventoryCubit.activityName);
    emit(PosLoadingProducts(extension: extension));

    try {
      await _inventoryCubit.initialize();
      if (isClosed) return;
      _syncFromInventory(_inventoryCubit.state);
    } catch (e) {
      if (isClosed) return;
      emit(PosError(e.toString(), extension: extension));
    }
  }

  BusinessExtension? _mapActivityToExtension(String? activity) {
    final normalized = activity?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return null;
    if (normalized == 'pharmacy') return PharmacyExtension();
    if (normalized == 'restaurant') return RestaurantExtension();
    return null;
  }

  /// المنتجات المتاحة للبيع حسب النشاط المعتمد من المخزون والكمية المتوفرة.
  List<ProductModel> get availableProducts {
    final activity = (_currentActivity ?? _inventoryCubit.activityName)
        ?.trim()
        .toLowerCase();

    return _allProducts.where((product) {
      final hasStock = product.stock > 0;
      final matchesActivity = activity == null ||
          activity.isEmpty ||
          product.itemType.trim().toLowerCase() == activity;
      return hasStock && matchesActivity;
    }).toList();
  }

  double get _subtotalAmount {
    return _currentCart.fold<double>(
      0.0,
          (sum, item) => sum + (item.product.price * item.quantity),
    );
  }

  double get _calculatedFinalTotal {
    final withVat = _subtotalAmount * 1.15;
    return double.parse(withVat.toStringAsFixed(2));
  }

  void _emitLoaded({BusinessExtension? extension}) {
    if (isClosed) return;

    final total = _calculatedFinalTotal;
    final copiedCartItems = _currentCart
        .map(
          (item) => CartItemModel(
        product: item.product,
        quantity: item.quantity,
      ),
    )
        .toList();

    List<ProductModel> productsToEmit = availableProducts;
    if (_currentSearchQuery.trim().isNotEmpty) {
      final q = _currentSearchQuery.trim().toLowerCase();
      productsToEmit = productsToEmit
          .where((product) => product.name.toLowerCase().contains(q))
          .toList();
    }

    emit(
      PosLoaded(
        cartItems: copiedCartItems,
        products: productsToEmit,
        total: total,
        extension: extension ?? _currentExtension,
      ),
    );
  }

  Future<void> fetchInventoryProducts({BusinessExtension? extension}) async {
    if (isClosed) return;
    await _inventoryCubit.fetchProducts(
      businessModule: _currentActivity ?? _inventoryCubit.activityName,
    );
    if (isClosed) return;
    _syncFromInventory(_inventoryCubit.state);
  }

  void addToCart(ProductModel product) {
    if (isClosed) return;

    final productIndex = _allProducts.indexWhere(
          (item) => item.id == product.id,
    );
    if (productIndex == -1 || _allProducts[productIndex].stock <= 0) {
      return;
    }

    final index = _currentCart.indexWhere(
          (item) => item.product.id == product.id,
    );

    if (index != -1) {
      final existing = _currentCart[index];
      _currentCart[index] = CartItemModel(
        product: existing.product,
        quantity: existing.quantity + 1,
      );
    } else {
      _currentCart.add(
        CartItemModel(
          product: product,
          quantity: 1,
        ),
      );
    }

    _allProducts[productIndex] = _allProducts[productIndex].copyWith(
      stock: _allProducts[productIndex].stock - 1,
    );

    _emitLoaded(extension: _currentExtension);
  }

  void decreaseCartItem(ProductModel product) {
    if (isClosed) return;

    final index = _currentCart.indexWhere(
          (item) => item.product.id == product.id,
    );
    if (index == -1) return;

    if (_currentCart[index].quantity > 1) {
      final existing = _currentCart[index];
      _currentCart[index] = CartItemModel(
        product: existing.product,
        quantity: existing.quantity - 1,
      );
    } else {
      _currentCart.removeAt(index);
    }

    final productIndex = _allProducts.indexWhere(
          (item) => item.id == product.id,
    );
    if (productIndex != -1) {
      _allProducts[productIndex] = _allProducts[productIndex].copyWith(
        stock: _allProducts[productIndex].stock + 1,
      );
    }

    _emitLoaded(extension: _currentExtension);
  }

  void removeFromCart(ProductModel product) {
    if (isClosed) return;

    final index = _currentCart.indexWhere(
          (item) => item.product.id == product.id,
    );
    if (index == -1) return;

    final quantityToRemove = _currentCart[index].quantity;
    final productIndex = _allProducts.indexWhere(
          (item) => item.id == product.id,
    );
    if (productIndex != -1) {
      _allProducts[productIndex] = _allProducts[productIndex].copyWith(
        stock: _allProducts[productIndex].stock + quantityToRemove,
      );
    }

    _currentCart.removeAt(index);
    _emitLoaded(extension: _currentExtension);
  }

  BusinessExtension? get _currentExtension {
    final currentState = state;
    if (currentState is PosLoaded) return currentState.extension;
    if (currentState is PosLoadingProducts) return currentState.extension;
    if (currentState is PosSubmitting) return currentState.extension;
    if (currentState is PosSuccess) return currentState.extension;
    if (currentState is PosError) return currentState.extension;
    return _mapActivityToExtension(_currentActivity ?? _inventoryCubit.activityName);
  }

  bool _isCheckingOut = false;

  Future<void> checkoutWithMethod(PaymentMethod method) async {
    if (_isCheckingOut || _currentCart.isEmpty || isClosed) return;

    _isCheckingOut = true;
    final paymentType = method.name;
    final finalTotal = _calculatedFinalTotal;
    final extension = _currentExtension;
    final invoiceItems = List<CartItemModel>.from(_currentCart);

    emit(PosSubmitting(extension: extension));

    try {
      final success = await _posService.saveInvoice(
        invoiceItems,
        paymentType,
      );
      if (isClosed) return;

      if (!success) {
        emit(
          PosError(
            'فشل حفظ الفاتورة، يرجى المحاولة مجددًا',
            extension: extension,
          ),
        );
        return;
      }

      _currentCart.clear();

      try {
        await InvoicePdfHelper.generateAndPrintReceipt(
          invoiceItems,
          finalTotal,
          paymentType,
        );
      } catch (_) {
        // فشل الطباعة لا يوقف إتمام الفاتورة
      }
      if (isClosed) return;

      emit(PosSuccess(extension: extension));

      try {
        await fetchInventoryProducts(extension: extension);
      } catch (_) {
        // فشل تحديث المخزون لا يوقف نجاح الفاتورة
      }
    } catch (e) {
      if (isClosed) return;
      emit(PosError(e.toString(), extension: extension));
    } finally {
      _isCheckingOut = false;
    }
  }

  void searchProducts(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (isClosed) return;
      _currentSearchQuery = query;
      _emitLoaded(extension: activeExtension);
    });
  }

  int getQuantityInCart(ProductModel product) {
    final item = _currentCart.firstWhere(
          (item) => item.product.id == product.id,
      orElse: () => CartItemModel(product: product, quantity: 0),
    );
    return item.quantity;
  }
}