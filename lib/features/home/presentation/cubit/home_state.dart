import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.products = const [],
    this.categories = const [],
    this.selectedCategorySlug,
    this.searchQuery = '',
    this.isFiltering = false,
    this.filteredProducts = const [],
    this.isMutating = false,
    this.errorMessage,
    this.actionMessage,
    this.actionError,
  });

  final HomeStatus status;
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final String? selectedCategorySlug;
  final String searchQuery;
  final bool isFiltering;
  final List<ProductModel> filteredProducts;
  final bool isMutating;
  final String? errorMessage;
  final String? actionMessage;
  final String? actionError;

  /// Offers section showcases discounted products (`discountPercentage > 10`).
  List<ProductModel> get offerProducts {
    final offers = products
        .where((p) => p.discountPercentage > AppConstants.offerDiscountThreshold)
        .toList()
      ..sort((a, b) => b.discountPercentage.compareTo(a.discountPercentage));
    return offers.take(10).toList();
  }

  /// Products currently displayed in the grid after category & search filters.
  List<ProductModel> get displayedProducts {
    final baseList =
        selectedCategorySlug == null ? products : filteredProducts;
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return baseList;
    return baseList.where((p) {
      return p.title.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
    }).toList();
  }

  HomeState copyWith({
    HomeStatus? status,
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    String? selectedCategorySlug,
    bool clearSelectedCategory = false,
    String? searchQuery,
    bool? isFiltering,
    List<ProductModel>? filteredProducts,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
    String? actionMessage,
    bool clearActionMessage = false,
    String? actionError,
    bool clearActionError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategorySlug: clearSelectedCategory
          ? null
          : (selectedCategorySlug ?? this.selectedCategorySlug),
      searchQuery: searchQuery ?? this.searchQuery,
      isFiltering: isFiltering ?? this.isFiltering,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        categories,
        selectedCategorySlug,
        searchQuery,
        isFiltering,
        filteredProducts,
        isMutating,
        errorMessage,
        actionMessage,
        actionError,
      ];
}
