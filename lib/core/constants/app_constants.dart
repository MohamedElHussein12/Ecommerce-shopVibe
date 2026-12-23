/// Application-wide branding and configuration constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'ShopVibe';
  static const String appTagline = 'Curated style, delivered fast';
  static const String appVersion = '1.0.0';
  static const String supportEmail = 'support@shopvibe.store';
  static const String supportPhone = '+1 (555) 234-5678';
  static const String companyAddress = '240 Market Street, Suite 400, San Francisco, CA';
  static const String websiteUrl = 'https://shopvibe.store';

  /// Minimum discount percentage required for a product to appear in Offers.
  static const double offerDiscountThreshold = 10.0;

  /// Fallback image used when a product is created without an image URL/photo.
  static const String fallbackProductImage =
      'https://cdn.dummyjson.com/products/images/beauty/Essence%20Mascara%20Lash%20Princess/1.png';
}
