import 'package:equatable/equatable.dart';

import '../../data/models/product_model.dart';

enum ProductDetailsStatus { initial, loading, loaded, error }

class ProductDetailsState extends Equatable {
  const ProductDetailsState({
    this.status = ProductDetailsStatus.initial,
    this.product,
    this.quantity = 1,
    this.errorMessage,
  });

  final ProductDetailsStatus status;
  final ProductModel? product;
  final int quantity;
  final String? errorMessage;

  ProductDetailsState copyWith({
    ProductDetailsStatus? status,
    ProductModel? product,
    int? quantity,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailsState(
      status: status ?? this.status,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, product, quantity, errorMessage];
}
