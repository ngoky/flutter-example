import 'dart:convert';
import 'package:defender/storages/models/cart_item.dart';
import 'package:defender/storages/share_prefences.dart';

class CartService {
  static const String _cartKey = 'shopping_cart';
  static final CartService _instance = CartService._internal();
  
  factory CartService() => _instance;
  CartService._internal();

  List<CartItem> _cartItems = [];
  List<Function()> _listeners = [];

  // Get current cart items
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  // Get total number of items in cart
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Get total price of all items
  double get totalPrice => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Check if cart is empty
  bool get isEmpty => _cartItems.isEmpty;

  // Check if cart has items
  bool get isNotEmpty => _cartItems.isNotEmpty;

  // Add listener for cart changes
  void addListener(Function() listener) {
    _listeners.add(listener);
  }

  // Remove listener
  void removeListener(Function() listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  // Load cart from SharedPreferences
  Future<void> loadCart() async {
    try {
      final cartJson = await SharedPreferencesService.getString(_cartKey);
      if (cartJson != null && cartJson.isNotEmpty) {
        final List<dynamic> cartList = json.decode(cartJson);
        _cartItems = cartList
            .map((item) => CartItem.fromJson(item))
            .toList();
        _notifyListeners();
      }
    } catch (e) {
      print('❌ Error loading cart: $e');
      _cartItems = [];
    }
  }

  // Save cart to SharedPreferences
  Future<void> _saveCart() async {
    try {
      final cartJson = json.encode(_cartItems.map((item) => item.toJson()).toList());
      await SharedPreferencesService.setString(_cartKey, cartJson);
    } catch (e) {
      print('❌ Error saving cart: $e');
    }
  }

  // Add item to cart
  Future<void> addItem(CartItem item) async {
    final existingIndex = _cartItems.indexWhere((cartItem) => cartItem.productId == item.productId);
    
    if (existingIndex != -1) {
      // Item already exists, increase quantity
      _cartItems[existingIndex] = _cartItems[existingIndex].copyWith(
        quantity: _cartItems[existingIndex].quantity + item.quantity,
      );
    } else {
      // New item, add to cart
      _cartItems.add(item);
    }
    
    await _saveCart();
    _notifyListeners();
  }

  // Remove item from cart
  Future<void> removeItem(String productId) async {
    _cartItems.removeWhere((item) => item.productId == productId);
    await _saveCart();
    _notifyListeners();
  }

  // Update item quantity
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }

    final existingIndex = _cartItems.indexWhere((item) => item.productId == productId);
    if (existingIndex != -1) {
      _cartItems[existingIndex] = _cartItems[existingIndex].copyWith(quantity: quantity);
      await _saveCart();
      _notifyListeners();
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    _cartItems.clear();
    await _saveCart();
    _notifyListeners();
  }

  // Get item by product ID
  CartItem? getItem(String productId) {
    try {
      return _cartItems.firstWhere((item) => item.productId == productId);
    } catch (e) {
      return null;
    }
  }

  // Check if item is in cart
  bool isInCart(String productId) {
    return _cartItems.any((item) => item.productId == productId);
  }

  // Get quantity of specific item
  int getItemQuantity(String productId) {
    final item = getItem(productId);
    return item?.quantity ?? 0;
  }

  // Add item to cart from product
  Future<void> addProductToCart(dynamic product, {int quantity = 1}) async {
    final cartItem = CartItem.fromProduct(product);
    cartItem.quantity = quantity;
    await addItem(cartItem);
  }

  // Increase item quantity by 1
  Future<void> incrementQuantity(String productId) async {
    final currentQuantity = getItemQuantity(productId);
    await updateQuantity(productId, currentQuantity + 1);
  }

  // Decrease item quantity by 1
  Future<void> decrementQuantity(String productId) async {
    final currentQuantity = getItemQuantity(productId);
    await updateQuantity(productId, currentQuantity - 1);
  }
}
