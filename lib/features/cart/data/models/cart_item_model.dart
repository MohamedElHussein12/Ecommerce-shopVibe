import 'package:equatable/equatable.dart';

import '../../../home/data/models/product_model.dart';

/// Represents a product line item inside the shopping cart.
class CartItemModel extends Equatable {
  const CartItemModel({
    required this.product,
    this.quantity = 1,
  });

  final ProductModel product;
  final int quantity;

  double get originalLineTotal => product.price * quantity;
  double get lineDiscount => product.discountAmount * quantity;
  double get lineTotal => product.discountedPrice * quantity;

  CartItemModel copyWith({
    ProductModel? product,
    int? quantity,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [product, quantity];
}
