import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary_card.dart';

/// Shopping cart screen listing items, totals, and checkout confirmation flow.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onExploreProducts});

  final VoidCallback? onExploreProducts;

  Future<void> _handleCheckout(BuildContext context, CartState state) async {
    final paidAmount = Formatters.currency(state.totalPrice);
    final itemCount = state.totalQuantity;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 46,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Order Placed!',
              style: Theme.of(dialogCtx).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Thank you for your purchase of $itemCount item${itemCount == 1 ? '' : 's'} totaling $paidAmount. Your order is being processed.',
              textAlign: TextAlign.center,
              style: Theme.of(dialogCtx).textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                  ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              context.read<CartCubit>().clearCart();
              Navigator.of(dialogCtx).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => context.read<CartCubit>().clearCart(),
                child: const Text('Clear'),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              subtitle:
                  'Explore our curated collection and add items you love.',
              actionLabel:
                  onExploreProducts != null ? 'Start Shopping' : null,
              onAction: onExploreProducts,
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return CartItemCard(
                      item: item,
                      onIncrement: () => context
                          .read<CartCubit>()
                          .incrementQuantity(item.product.id),
                      onDecrement: () => context
                          .read<CartCubit>()
                          .decrementQuantity(item.product.id),
                      onRemove: () => context
                          .read<CartCubit>()
                          .removeItem(item.product.id),
                    );
                  },
                ),
              ),
              CartSummaryCard(
                subtotal: state.subtotal,
                discount: state.totalDiscount,
                total: state.totalPrice,
                onCheckout: () => _handleCheckout(context, state),
              ),
            ],
          );
        },
      ),
    );
  }
}
