import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import 'product_details_state.dart';

/// Fetches full product details (including reviews) from `GET /products/{id}`.
class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(this._repository) : super(const ProductDetailsState());

  final ProductRepository _repository;

  Future<void> loadProduct(ProductModel initialProduct) async {
    emit(state.copyWith(
      status: ProductDetailsStatus.loading,
      product: initialProduct,
      quantity: 1,
      clearError: true,
    ));

    // Locally created products do not exist on DummyJSON backend.
    if (initialProduct.isLocallyAdded) {
      emit(state.copyWith(
        status: ProductDetailsStatus.loaded,
        product: initialProduct,
      ));
      return;
    }

    try {
      final detailed = await _repository.getProductById(initialProduct.id);
      emit(state.copyWith(
        status: ProductDetailsStatus.loaded,
        product: detailed,
        clearError: true,
      ));
    } catch (error) {
      // Keep displaying the initial product while surfacing a soft error message.
      emit(state.copyWith(
        status: ProductDetailsStatus.loaded,
        product: initialProduct,
        errorMessage: ErrorMapper.map(error).message,
      ));
    }
  }

  void incrementQuantity() {
    final maxStock = state.product?.stock ?? 99;
    final cap = maxStock > 0 ? maxStock : 99;
    if (state.quantity < cap) {
      emit(state.copyWith(quantity: state.quantity + 1));
    }
  }

  void decrementQuantity() {
    if (state.quantity > 1) {
      emit(state.copyWith(quantity: state.quantity - 1));
    }
  }
}
