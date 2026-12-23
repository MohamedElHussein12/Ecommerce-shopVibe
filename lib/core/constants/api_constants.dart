/// Central API endpoint definitions.
///
/// Primary backend: DummyJSON (https://dummyjson.com).
/// To migrate to another backend (e.g. https://accessories-eshop.runasp.net/scalar/),
/// update [baseUrl] / endpoint paths and provide a new `ProductRepository` implementation.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  // Alternative backend reference for future swap.
  static const String alternateBaseUrl =
      'https://accessories-eshop.runasp.net/api';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // Products
  static const String products = '/products';
  static const String categories = '/products/categories';
  static String productsByCategory(String slug) => '/products/category/$slug';
  static String productById(int id) => '/products/$id';
  static const String addProduct = '/products/add';
  static String deleteProduct(int id) => '/products/$id';

  // Auth
  static const String login = '/auth/login';
}
