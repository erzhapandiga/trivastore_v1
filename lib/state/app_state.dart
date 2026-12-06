import 'package:material_ui/material_ui.dart';
import '../data/dummy_data.dart';
import '../models/cart_item.dart';
import '../models/notification_item.dart';
import '../models/product.dart';

class TrivaStoreState extends ChangeNotifier {
  TrivaStoreState()
      : _cartItems = DummyData.initialCartItems(),
        _notifications = List<NotificationItem>.from(
          DummyData.initialNotifications,
        ),
        _wishlistIds = {'ip13pro-128-blk', 'ip14pro-256-prp', 'ip15pro-256-nat'};

  int _currentTabIndex = 0;
  String _selectedCategory = 'Semua';
  String _homeSearchQuery = '';
  String _catalogSearchQuery = '';
  String _catalogSortOption = 'Terbaru';
  final Set<String> _wishlistIds;
  final List<CartItem> _cartItems;
  final List<NotificationItem> _notifications;

  String _userName = 'Rdibuki';
  String _userEmail = 'user@trivastore.id';
  int _ordersCount = 12;
  final int _vouchersCount = 2;

  String _geminiApiKey = const String.fromEnvironment('GEMINI_API_KEY');

  int get currentTabIndex => _currentTabIndex;
  String get selectedCategory => _selectedCategory;
  String get homeSearchQuery => _homeSearchQuery;
  String get catalogSearchQuery => _catalogSearchQuery;
  String get catalogSortOption => _catalogSortOption;
  Set<String> get wishlistIds => _wishlistIds;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);

  String get userName => _userName;
  String get userEmail => _userEmail;
  int get ordersCount => _ordersCount;
  int get wishlistCount => _wishlistIds.length;
  int get vouchersCount => _vouchersCount;

  String get geminiApiKey => _geminiApiKey;
  bool get hasGeminiApiKey => _geminiApiKey.trim().isNotEmpty;

  int get totalCartBadgeCount =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get unreadNotificationCount =>
      _notifications.where((n) => n.isUnread).length;

  int get selectedCartSubtotal => _cartItems
      .where((item) => item.isSelected)
      .fold<int>(0, (sum, item) => sum + item.lineTotal);

  int get selectedCartTax => (selectedCartSubtotal * 0.11).round();

  int get selectedCartServiceFee => selectedCartSubtotal > 0 ? 2000 : 0;

  int get selectedCartShipping => 0; // Gratis Ongkir (COD)

  int get selectedCartGrandTotal =>
      selectedCartSubtotal +
      selectedCartTax +
      selectedCartServiceFee +
      selectedCartShipping;

  bool get hasCheckedCartItems =>
      _cartItems.any((item) => item.isSelected && item.quantity > 0);

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void openCategory(String category) {
    _selectedCategory = category;
    _currentTabIndex = 1;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setHomeSearchQuery(String query) {
    _homeSearchQuery = query;
    notifyListeners();
  }

  void setCatalogSearchQuery(String query) {
    _catalogSearchQuery = query;
    notifyListeners();
  }

  void setCatalogSortOption(String option) {
    _catalogSortOption = option;
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(
    IPhoneProduct product, {
    String? storage,
    String? colorName,
    Color? color,
  }) {
    final chosenStorage = storage ?? product.defaultStorage;
    final chosenColorName = colorName ?? product.colorName;
    final chosenColor = color ?? product.colorValue;

    final existingIndex = _cartItems.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedStorage == chosenStorage &&
          item.selectedColorName == chosenColorName,
    );

    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += 1;
      _cartItems[existingIndex].isSelected = true;
    } else {
      _cartItems.insert(
        0,
        CartItem(
          id: 'cart-${DateTime.now().microsecondsSinceEpoch}',
          product: product,
          selectedStorage: chosenStorage,
          selectedColorName: chosenColorName,
          selectedColor: chosenColor,
          quantity: 1,
          isSelected: true,
        ),
      );
    }
    notifyListeners();
  }

  void toggleCartSelection(String cartId) {
    final idx = _cartItems.indexWhere((e) => e.id == cartId);
    if (idx >= 0) {
      _cartItems[idx].isSelected = !_cartItems[idx].isSelected;
      notifyListeners();
    }
  }

  void updateCartQuantity(String cartId, int delta) {
    final idx = _cartItems.indexWhere((e) => e.id == cartId);
    if (idx < 0) return;

    final nextQty = _cartItems[idx].quantity + delta;
    if (nextQty <= 0) {
      _cartItems.removeAt(idx);
    } else {
      _cartItems[idx].quantity = nextQty;
    }
    notifyListeners();
  }

  void completeCheckout() {
    final checkedItems = _cartItems.where((e) => e.isSelected).toList();
    if (checkedItems.isEmpty) return;

    _cartItems.removeWhere((e) => e.isSelected);
    _ordersCount += 1;
    _notifications.insert(
      0,
      NotificationItem(
        id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
        category: NotificationCategory.transaksi,
        title: 'Pesanan Baru Berhasil Dibuat',
        message:
            '${checkedItems.length} unit iPhone sedang disiapkan untuk Quality Control & pengiriman COD Gratis Ongkir.',
        timeAgo: 'Baru saja',
        isUnread: true,
      ),
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx >= 0 && _notifications[idx].isUnread) {
      _notifications[idx] = _notifications[idx].copyWith(isUnread: false);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isUnread: false);
    }
    notifyListeners();
  }

  void updateUserProfile({String? name, String? email}) {
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      _userEmail = email.trim();
    }
    notifyListeners();
  }

  void setGeminiApiKey(String key) {
    _geminiApiKey = key.trim();
    notifyListeners();
  }
}
