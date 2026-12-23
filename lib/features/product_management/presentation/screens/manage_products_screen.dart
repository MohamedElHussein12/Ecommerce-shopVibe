import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../home/presentation/cubit/home_state.dart';
import '../../../home/presentation/screens/product_details_screen.dart';
import '../widgets/manage_product_tile.dart';
import 'add_product_screen.dart';

/// Screen for adding new products and deleting existing items with confirmation.
class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
          'Are you sure you want to remove "${product.title}" from the catalog?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(96, 42),
              backgroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<HomeCubit>().deleteProduct(product);
    }
  }

  void _openAddProduct(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddProductScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        actions: [
          IconButton(
            tooltip: 'Add product',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _openAddProduct(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddProduct(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
      ),
      body: BlocConsumer<HomeCubit, HomeState>(
        listenWhen: (prev, curr) =>
            curr.actionMessage != prev.actionMessage ||
            curr.actionError != prev.actionError,
        listener: (context, state) {
          final message = state.actionMessage ?? state.actionError;
          if (message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: state.actionError != null
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
              );
            context.read<HomeCubit>().clearNotifications();
          }
        },
        builder: (context, state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == HomeStatus.error) {
            return ErrorStateWidget(
              message: state.errorMessage ?? 'Unable to load catalog.',
              onRetry: () => context.read<HomeCubit>().loadHomeData(),
            );
          }

          if (state.products.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              title: 'Catalog is empty',
              subtitle: 'Tap the button below to add your first product.',
              actionLabel: 'Add Product',
              onAction: () => _openAddProduct(context),
            );
          }

          return Stack(
            children: [
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                itemCount: state.products.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ManageProductTile(
                    product: product,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProductDetailsScreen(product: product),
                        ),
                      );
                    },
                    onDelete: () => _confirmDelete(context, product),
                  );
                },
              ),
              if (state.isMutating)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(),
                ),
            ],
          );
        },
      ),
    );
  }
}
