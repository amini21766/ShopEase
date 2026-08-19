import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<String> _categories = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<Product> get products => _products;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<Product> get filteredProducts {
    List<Product> filtered = _products;

    if (_selectedCategory != 'All') {
      filtered = filtered
          .where((product) => product.category == _selectedCategory)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((product) =>
      product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.brand.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return filtered;
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Fetch products from Firestore
      final products = await ProductService.getProducts().first;

      _products = products;
      _categories = ['All', ..._products.map((p) => p.category).toSet()];

      // If no products in Firestore, load dummy products
      if (_products.isEmpty) {
        _products = _getDummyProducts();
        _categories = ['All', ..._products.map((p) => p.category).toSet()];
      }
    } catch (e) {
      print('Error fetching products: $e');
      // Fallback to dummy products if Firestore fails
      _products = _getDummyProducts();
      _categories = ['All', ..._products.map((p) => p.category).toSet()];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add a new product to the list
  void addProduct(Product product) {
    _products.insert(0, product);

    // Update categories if new category
    if (!_categories.contains(product.category)) {
      _categories.add(product.category);
    }

    notifyListeners();
  }

  // Remove a product from the list
  void removeProduct(String productId) {
    _products.removeWhere((product) => product.id == productId);
    notifyListeners();
  }

  // Update a product in the list
  void updateProduct(Product updatedProduct) {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      notifyListeners();
    }
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Product> _getDummyProducts() {
    return [
      Product(
        id: '1',
        name: 'Wireless Headphones',
        description:
        'Premium wireless headphones with noise cancellation technology. Features 30-hour battery life, comfortable ear cushions, and crystal clear sound quality.',
        price: 89.99,
        originalPrice: 149.99,
        imageUrl: 'https://picsum.photos/400/400?random=1',
        images: [
          'https://picsum.photos/400/400?random=1',
          'https://picsum.photos/400/400?random=2',
          'https://picsum.photos/400/400?random=3',
        ],
        category: 'Electronics',
        rating: 4.5,
        reviews: 2345,
        inStock: true,
        stockQuantity: 50,
        brand: 'AudioMax',
        sizes: ['Standard'],
        colors: ['Black', 'White', 'Blue'],
      ),
      Product(
        id: '2',
        name: 'Smart Watch Pro',
        description:
        'Advanced smartwatch with health monitoring, GPS tracking, and 7-day battery life. Compatible with iOS and Android.',
        price: 199.99,
        originalPrice: 299.99,
        imageUrl: 'https://picsum.photos/400/400?random=4',
        images: [
          'https://picsum.photos/400/400?random=4',
          'https://picsum.photos/400/400?random=5',
        ],
        category: 'Electronics',
        rating: 4.7,
        reviews: 3456,
        inStock: true,
        stockQuantity: 30,
        brand: 'TechWear',
        sizes: ['38mm', '42mm', '44mm'],
        colors: ['Black', 'Silver', 'Rose Gold'],
      ),
      Product(
        id: '3',
        name: 'Running Shoes',
        description:
        'Lightweight running shoes with responsive cushioning and breathable mesh upper. Perfect for daily training and long runs.',
        price: 79.99,
        originalPrice: 129.99,
        imageUrl: 'https://picsum.photos/400/400?random=6',
        images: [
          'https://picsum.photos/400/400?random=6',
          'https://picsum.photos/400/400?random=7',
          'https://picsum.photos/400/400?random=8',
        ],
        category: 'Fashion',
        rating: 4.3,
        reviews: 5678,
        inStock: true,
        stockQuantity: 100,
        brand: 'SportFlex',
        sizes: ['US 7', 'US 8', 'US 9', 'US 10', 'US 11'],
        colors: ['Black/White', 'Blue', 'Red', 'Grey'],
      ),
      Product(
        id: '4',
        name: 'Leather Backpack',
        description:
        'Handcrafted genuine leather backpack with laptop compartment and multiple pockets. Perfect for work, school, or travel.',
        price: 129.99,
        originalPrice: 199.99,
        imageUrl: 'https://picsum.photos/400/400?random=9',
        images: [
          'https://picsum.photos/400/400?random=9',
          'https://picsum.photos/400/400?random=10',
        ],
        category: 'Fashion',
        rating: 4.6,
        reviews: 1234,
        inStock: true,
        stockQuantity: 40,
        brand: 'UrbanCarry',
        sizes: ['Small', 'Medium', 'Large'],
        colors: ['Brown', 'Black', 'Tan'],
      ),
      Product(
        id: '5',
        name: 'Coffee Maker',
        description:
        'Programmable coffee maker with thermal carafe, 12-cup capacity, and auto-brew timer. Wake up to fresh coffee every morning.',
        price: 59.99,
        originalPrice: 89.99,
        imageUrl: 'https://picsum.photos/400/400?random=11',
        images: [
          'https://picsum.photos/400/400?random=11',
          'https://picsum.photos/400/400?random=12',
        ],
        category: 'Home & Living',
        rating: 4.4,
        reviews: 3456,
        inStock: true,
        stockQuantity: 25,
        brand: 'HomeBrew',
        sizes: ['10 Cup', '12 Cup', '14 Cup'],
        colors: ['Stainless Steel', 'Black'],
      ),
      Product(
        id: '6',
        name: 'Yoga Mat',
        description:
        'Premium non-slip yoga mat with alignment lines and carrying strap. Extra thick for comfort and joint protection.',
        price: 29.99,
        originalPrice: 49.99,
        imageUrl: 'https://picsum.photos/400/400?random=13',
        images: [
          'https://picsum.photos/400/400?random=13',
          'https://picsum.photos/400/400?random=14',
        ],
        category: 'Sports',
        rating: 4.2,
        reviews: 789,
        inStock: true,
        stockQuantity: 75,
        brand: 'FlexFit',
        sizes: ['Standard', 'Extra Long', 'Extra Wide'],
        colors: ['Purple', 'Blue', 'Green', 'Pink'],
      ),
      Product(
        id: '7',
        name: 'Bluetooth Speaker',
        description:
        'Portable Bluetooth speaker with 360° sound, deep bass, and 24-hour battery life. Waterproof design perfect for outdoor use.',
        price: 49.99,
        originalPrice: 79.99,
        imageUrl: 'https://picsum.photos/400/400?random=15',
        images: [
          'https://picsum.photos/400/400?random=15',
          'https://picsum.photos/400/400?random=16',
        ],
        category: 'Electronics',
        rating: 4.5,
        reviews: 4567,
        inStock: true,
        stockQuantity: 60,
        brand: 'SoundWave',
        sizes: ['Standard'],
        colors: ['Black', 'Red', 'Blue', 'Green'],
      ),
      Product(
        id: '8',
        name: 'Sunglasses',
        description:
        'Stylish polarized sunglasses with UV400 protection. Lightweight frame with scratch-resistant lenses.',
        price: 39.99,
        originalPrice: 69.99,
        imageUrl: 'https://picsum.photos/400/400?random=17',
        images: [
          'https://picsum.photos/400/400?random=17',
          'https://picsum.photos/400/400?random=18',
        ],
        category: 'Fashion',
        rating: 4.1,
        reviews: 890,
        inStock: true,
        stockQuantity: 45,
        brand: 'SunStyle',
        sizes: ['Small', 'Medium', 'Large'],
        colors: ['Black', 'Brown', 'Tortoise'],
      ),
    ];
  }
}