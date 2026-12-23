import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/data/models/product_model.dart';
import '../../data/models/cart_item_model.dart';
import 'cart_state.dart';

/// Manages shopping cart items, quantities, and totals.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addToCart(ProductModel product, {int quantity = 1}) {
    final items = List<CartItemModel>.from(state.items);
    final existingIndex = items.indexWhere((i) => i.product.id == product.id);

    if (existingIndex != -1) {
      final existing = items[existingIndex];
      items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      items.add(CartItemModel(product: product, quantity: quantity));
    }

    emit(CartState(items: items));
  }

  void incrementQuantity(int productId) {
    final items = state.items.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();
    emit(CartState(items: items));
  }

  void decrementQuantity(int productId) {
    final items = <CartItemModel>[];
    for (final item in state.items) {
      if (item.product.id == productId) {
        if (item.quantity > 1) {
          items.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        items.add(item);
      }
    }
    emit(CartState(items: items));
  }

  void removeItem(int productId) {
    final items = state.items.where((i) => i.product.id != productId).toList();
    emit(CartState(items: items));
  }

  void clearCart() {
    emit(const CartState());
  }
}
