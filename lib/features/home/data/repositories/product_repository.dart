import '../models/category_model.dart';
import '../models/product_model.dart';

/// Contract for product catalog operations.
///
/// Implementing this interface makes it trivial to swap backends — e.g. from
/// DummyJSON (`DummyJsonProductRepository`) to `accessories-eshop.runasp.net`.
abstract class ProductRepository {
  Future<List<ProductModel>> getAllProducts({int limit = 100});

  Future<List<CategoryModel>> getCategories();

  Future<List<ProductModel>> getProductsByCategory(String categorySlug);

  Future<ProductModel> getProductById(int id);

  Future<ProductModel> addProduct({
    required String title,
    required double price,
    required String description,
    required String category,
    String? imageUrlOrPath,
    String brand = 'ShopVibe',
    double discountPercentage = 0,
    int stock = 25,
  });

  Future<void> deleteProduct(int id);
}
