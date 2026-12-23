import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import 'home_state.dart';

/// Shared catalog Cubit powering Home, Category browsing, and Product Management.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final ProductRepository _repository;

  Future<void> loadHomeData({bool showLoader = true}) async {
    if (showLoader) {
      emit(state.copyWith(status: HomeStatus.loading, clearError: true));
    }
    try {
      final results = await Future.wait([
        _repository.getAllProducts(limit: 100),
        _repository.getCategories(),
      ]);

      final serverProducts = results[0] as List<ProductModel>;
      final categories = results[1] as List<CategoryModel>;

      // Preserve any locally added products across refreshes.
      final localAdded = state.products.where((p) => p.isLocallyAdded).toList();
      final combined = [...localAdded, ...serverProducts];

      emit(state.copyWith(
        status: HomeStatus.loaded,
        products: combined,
        categories: categories,
        clearError: true,
        clearSelectedCategory: true,
        filteredProducts: const [],
      ));
    } catch (error) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: ErrorMapper.map(error).message,
      ));
    }
  }

  Future<void> selectCategory(String? categorySlug) async {
    if (categorySlug == null || categorySlug == state.selectedCategorySlug) {
      emit(state.copyWith(
        clearSelectedCategory: true,
        filteredProducts: const [],
        isFiltering: false,
      ));
      return;
    }

    emit(state.copyWith(
      selectedCategorySlug: categorySlug,
      isFiltering: true,
      clearActionError: true,
    ));

    try {
      final fetched = await _repository.getProductsByCategory(categorySlug);
      final localMatches = state.products
          .where((p) => p.isLocallyAdded && p.category == categorySlug)
          .toList();
      emit(state.copyWith(
        filteredProducts: [...localMatches, ...fetched],
        isFiltering: false,
      ));
    } catch (error) {
      // Fall back to local filtering so the UX stays responsive.
      final localFallback = state.products
          .where((p) => p.category.toLowerCase() == categorySlug.toLowerCase())
          .toList();
      emit(state.copyWith(
        filteredProducts: localFallback,
        isFiltering: false,
        actionError: ErrorMapper.map(error).message,
      ));
    }
  }

  Future<List<ProductModel>> fetchCategoryProducts(String categorySlug) async {
    final fetched = await _repository.getProductsByCategory(categorySlug);
    final localMatches = state.products
        .where((p) => p.isLocallyAdded && p.category == categorySlug)
        .toList();
    return [...localMatches, ...fetched];
  }

  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<bool> addProduct({
    required String title,
    required double price,
    required String description,
    required String category,
    String? imageUrlOrPath,
    String brand = 'ShopVibe',
    double discountPercentage = 0,
    int stock = 25,
  }) async {
    emit(state.copyWith(
      isMutating: true,
      clearActionError: true,
      clearActionMessage: true,
    ));
    try {
      final newProduct = await _repository.addProduct(
        title: title,
        price: price,
        description: description,
        category: category,
        imageUrlOrPath: imageUrlOrPath,
        brand: brand,
        discountPercentage: discountPercentage,
        stock: stock,
      );

      final updatedProducts = [newProduct, ...state.products];
      final updatedFiltered = state.selectedCategorySlug == category
          ? [newProduct, ...state.filteredProducts]
          : state.filteredProducts;

      emit(state.copyWith(
        status: HomeStatus.loaded,
        products: updatedProducts,
        filteredProducts: updatedFiltered,
        isMutating: false,
        actionMessage: '"${newProduct.title}" added successfully.',
      ));
      return true;
    } catch (error) {
      emit(state.copyWith(
        isMutating: false,
        actionError: ErrorMapper.map(error).message,
      ));
      return false;
    }
  }

  Future<bool> deleteProduct(ProductModel product) async {
    emit(state.copyWith(
      isMutating: true,
      clearActionError: true,
      clearActionMessage: true,
    ));
    try {
      await _repository.deleteProduct(product.id);
      final updatedProducts =
          state.products.where((p) => p.id != product.id).toList();
      final updatedFiltered =
          state.filteredProducts.where((p) => p.id != product.id).toList();

      emit(state.copyWith(
        products: updatedProducts,
        filteredProducts: updatedFiltered,
        isMutating: false,
        actionMessage: '"${product.title}" removed.',
      ));
      return true;
    } catch (error) {
      emit(state.copyWith(
        isMutating: false,
        actionError: ErrorMapper.map(error).message,
      ));
      return false;
    }
  }

  void clearNotifications() {
    if (state.actionMessage != null || state.actionError != null) {
      emit(state.copyWith(clearActionMessage: true, clearActionError: true));
    }
  }
}
