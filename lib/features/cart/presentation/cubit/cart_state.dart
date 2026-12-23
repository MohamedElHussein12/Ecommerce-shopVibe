import 'package:equatable/equatable.dart';

import '../../data/models/cart_item_model.dart';

class CartState extends Equatable {
  const CartState({this.items = const []});

  final List<CartItemModel> items;

  bool get isEmpty => items.isEmpty;

  /// Total quantity of all units in the cart.
  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  /// Sum of original prices before discounts.
  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.originalLineTotal);

  /// Sum of savings across discounted products.
  double get totalDiscount =>
      items.fold(0.0, (sum, item) => sum + item.lineDiscount);

  /// Final payable amount after discounts.
  double get totalPrice =>
      items.fold(0.0, (sum, item) => sum + item.lineTotal);

  @override
  List<Object?> get props => [items];
}
