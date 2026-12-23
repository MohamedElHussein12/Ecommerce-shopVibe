import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import 'review_model.dart';

/// Core product domain model supporting DummyJSON payloads and local additions.
class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.discountPercentage = 0,
    this.rating = 0,
    this.stock = 0,
    this.brand = '',
    this.thumbnail = '',
    this.images = const [],
    this.reviews = const [],
    this.availabilityStatus = '',
    this.isLocallyAdded = false,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;
  final List<ReviewModel> reviews;
  final String availabilityStatus;
  final bool isLocallyAdded;

  /// Effective image used on cards/lists.
  String get displayImage {
    if (thumbnail.trim().isNotEmpty) return thumbnail;
    if (images.isNotEmpty) return images.first;
    return AppConstants.fallbackProductImage;
  }

  /// All gallery images with a guaranteed fallback.
  List<String> get galleryImages {
    final cleaned = images.where((url) => url.trim().isNotEmpty).toList();
    if (cleaned.isNotEmpty) return cleaned;
    return [displayImage];
  }

  /// Final price after applying [discountPercentage].
  double get discountedPrice {
    if (discountPercentage <= 0) return price;
    return price * (1 - (discountPercentage / 100));
  }

  /// Dollar savings per unit.
  double get discountAmount => price - discountedPrice;

  bool get hasDiscount => discountPercentage > 0;

  bool get isInStock => stock > 0;

  String get stockLabel {
    if (availabilityStatus.trim().isNotEmpty) return availabilityStatus;
    if (stock <= 0) return 'Out of Stock';
    if (stock <= 10) return 'Low Stock ($stock left)';
    return 'In Stock ($stock)';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final images = rawImages is List
        ? rawImages.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final rawReviews = json['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
            .whereType<Map>()
            .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <ReviewModel>[];

    final thumbnail = (json['thumbnail'] ?? '').toString();

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      title: (json['title'] ?? 'Untitled Product').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'general').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: (json['brand'] ?? '').toString(),
      thumbnail: thumbnail.isNotEmpty
          ? thumbnail
          : (images.isNotEmpty ? images.first : AppConstants.fallbackProductImage),
      images: images,
      reviews: reviews,
      availabilityStatus: (json['availabilityStatus'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toCreatePayload() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'stock': stock,
      'brand': brand,
      'thumbnail': displayImage,
      'images': galleryImages,
    };
  }

  ProductModel copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? price,
    double? discountPercentage,
    double? rating,
    int? stock,
    String? brand,
    String? thumbnail,
    List<String>? images,
    List<ReviewModel>? reviews,
    String? availabilityStatus,
    bool? isLocallyAdded,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      brand: brand ?? this.brand,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      reviews: reviews ?? this.reviews,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      isLocallyAdded: isLocallyAdded ?? this.isLocallyAdded,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        price,
        discountPercentage,
        rating,
        stock,
        brand,
        thumbnail,
        images,
        reviews,
        availabilityStatus,
        isLocallyAdded,
      ];
}
