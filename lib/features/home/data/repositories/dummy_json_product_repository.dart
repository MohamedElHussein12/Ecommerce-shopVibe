import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import 'product_repository.dart';

/// DummyJSON implementation of [ProductRepository].
class DummyJsonProductRepository implements ProductRepository {
  DummyJsonProductRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ProductModel>> getAllProducts({int limit = 100}) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConstants.products,
      queryParameters: {'limit': limit},
    );
    final list = response.data?['products'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiConstants.categories,
    );
    final list = response.data;
    if (list == null) return [];
    return list.map(CategoryModel.fromJson).toList();
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String categorySlug) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConstants.productsByCategory(categorySlug),
    );
    final list = response.data?['products'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConstants.productById(id),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Product response was empty.');
    }
    return ProductModel.fromJson(data);
  }

  @override
  Future<ProductModel> addProduct({
    required String title,
    required double price,
    required String description,
    required String category,
    String? imageUrlOrPath,
    String brand = 'ShopVibe',
    double discountPercentage = 0,
    int stock = 25,
  }) async {
    final resolvedImage = (imageUrlOrPath != null && imageUrlOrPath.trim().isNotEmpty)
        ? imageUrlOrPath.trim()
        : AppConstants.fallbackProductImage;

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.addProduct,
      data: {
        'title': title.trim(),
        'price': price,
        'description': description.trim(),
        'category': category.trim(),
        'brand': brand.trim(),
        'discountPercentage': discountPercentage,
        'stock': stock,
        'thumbnail': resolvedImage,
        'images': [resolvedImage],
      },
    );

    final data = response.data ?? <String, dynamic>{};
    // Ensure a unique local ID because DummyJSON always returns id: 195 on POST /add.
    final serverId = (data['id'] as num?)?.toInt();
    final uniqueId = (serverId == null || serverId <= 200)
        ? DateTime.now().millisecondsSinceEpoch % 10000000 + 1000
        : serverId;

    return ProductModel(
      id: uniqueId,
      title: (data['title'] ?? title).toString(),
      description: (data['description'] ?? description).toString(),
      category: (data['category'] ?? category).toString(),
      price: (data['price'] as num?)?.toDouble() ?? price,
      discountPercentage:
          (data['discountPercentage'] as num?)?.toDouble() ?? discountPercentage,
      rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
      stock: (data['stock'] as num?)?.toInt() ?? stock,
      brand: (data['brand'] ?? brand).toString(),
      thumbnail: resolvedImage,
      images: [resolvedImage],
      availabilityStatus: 'In Stock',
      isLocallyAdded: true,
    );
  }

  @override
  Future<void> deleteProduct(int id) async {
    // DummyJSON only recognizes existing server IDs (<= 194).
    // Locally added products are removed cleanly from local state.
    if (id > 1000) return;
    await _apiClient.delete<Map<String, dynamic>>(
      ApiConstants.deleteProduct(id),
    );
  }
}
