import 'package:flutter/material.dart';
import '../data/mock_products.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  // Cart items mapped by Product ID for O(1) lookup
  final Map<String, CartItem> _items = {};

  // Search and Category filter states (Bonus requirement)
  String _searchQuery = '';
  String _selectedCategory = 'All';

  // --- Getters for Cart ---
  Map<String, CartItem> get items => {..._items};

  List<CartItem> get cartItemList => _items.values.toList();

  /// Total quantity of all items in the cart
  int get totalItemsCount {
    int total = 0;
    _items.forEach((_, item) {
      total += item.quantity;
    });
    return total;
  }

  /// Subtotal before any discount
  double get subtotal {
    double total = 0.0;
    _items.forEach((_, item) {
      total += item.totalPrice;
    });
    return total;
  }

  /// 10% discount if subtotal is strictly above ৳2000
  double get discountAmount {
    if (subtotal > 2000) {
      return subtotal * 0.10;
    }
    return 0.0;
  }

  /// Final payable amount after discount
  double get finalTotal => subtotal - discountAmount;

  // --- Getters for Search & Filter ---
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<String> get categories {
    final cats = localProducts.map((p) => p.category).toSet().toList();
    return ['All', ...cats];
  }

  List<Product> get filteredProducts {
    return localProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final matchesSearch =
      product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  // --- Cart Actions ---
  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity += 1;
      notifyListeners();
    }
  }

  void decrementQuantity(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // --- Filter & Search Actions ---
  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}