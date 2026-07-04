import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

enum LoadStatus { idle, loading, loaded, error }

class ProductsProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Product> _products = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  LoadStatus _status = LoadStatus.idle;
  String? _errorMessage;

  List<Product> get products => _products;
  List<String> get categories => ['All', ..._categories];
  String get selectedCategory => _selectedCategory;
  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    await Future.wait([loadCategories(), loadProducts()]);
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _api.fetchCategories();
      notifyListeners();
    } catch (_) {
      // categories are non-critical; ignore failure
    }
  }

  Future<void> loadProducts() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await _api.fetchProducts(category: _selectedCategory);
      _status = LoadStatus.loaded;
    } catch (e) {
      _status = LoadStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> selectCategory(String category) async {
    if (category == _selectedCategory) return;
    _selectedCategory = category;
    await loadProducts();
  }

  List<Product> search(String query) {
    if (query.trim().isEmpty) return _products;
    final lower = query.toLowerCase();
    return _products.where((p) => p.title.toLowerCase().contains(lower)).toList();
  }
}
