import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/category_chips_list.dart';
import '../widgets/offers_carousel.dart';
import '../widgets/product_card.dart';
import 'category_products_screen.dart';
import 'product_details_screen.dart';

/// Main discovery screen with search, offers carousel, categories, and product grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openProductDetails(ProductModel product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsScreen(product: product),
      ),
    );
  }

  void _openCategoryScreen(CategoryModel category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryProductsScreen(category: category),
      ),
    );
  }

  void _addToCart(ProductModel product) {
    context.read<CartCubit>().addToCart(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added "${product.title}" to cart'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userName = context.select<AuthCubit, String>(
      (cubit) => cubit.state.user?.fullName.split(' ').first ?? 'Shopper',
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, $userName',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh catalog',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<HomeCubit>().loadHomeData(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocConsumer<HomeCubit, HomeState>(
        listenWhen: (prev, curr) =>
            curr.actionError != null && curr.actionError != prev.actionError,
        listener: (context, state) {
          if (state.actionError != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.actionError!)));
            context.read<HomeCubit>().clearNotifications();
          }
        },
        builder: (context, state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const HomeShimmerLoader();
          }

          if (state.status == HomeStatus.error) {
            return ErrorStateWidget(
              message: state.errorMessage ?? 'Unable to load products.',
              onRetry: () => context.read<HomeCubit>().loadHomeData(),
            );
          }

          final offers = state.offerProducts;
          final products = state.displayedProducts;

          return RefreshIndicator(
            onRefresh: () =>
                context.read<HomeCubit>().loadHomeData(showLoader: false),
            child: CustomScrollView(
              slivers: [
                // Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: TextField(
                      controller: _searchController,
                      onChanged: context.read<HomeCubit>().updateSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Search products, brands...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  context
                                      .read<HomeCubit>()
                                      .updateSearchQuery('');
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ),

                // Offers Section
                if (offers.isNotEmpty && state.searchQuery.isEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        children: [
                          Text(
                            'Special Offers',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '10%+ OFF',
                              style: TextStyle(
                                color: theme.colorScheme.secondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: OffersCarousel(
                      offers: offers,
                      onTapOffer: _openProductDetails,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 22)),
                ],

                // Categories Header + Horizontal Chips
                if (state.categories.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Row(
                        children: [
                          Text(
                            'Categories',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          if (state.selectedCategorySlug != null)
                            TextButton(
                              onPressed: () {
                                final match = state.categories.firstWhere(
                                  (c) => c.slug == state.selectedCategorySlug,
                                  orElse: () => CategoryModel(
                                    slug: state.selectedCategorySlug!,
                                    name: Formatters.titleCase(
                                      state.selectedCategorySlug!,
                                    ),
                                  ),
                                );
                                _openCategoryScreen(match);
                              },
                              child: const Text('View Page'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: CategoryChipsList(
                      categories: state.categories,
                      selectedSlug: state.selectedCategorySlug,
                      onSelected: (slug) =>
                          context.read<HomeCubit>().selectCategory(slug),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],

                // Products Grid Title
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        Text(
                          state.selectedCategorySlug == null
                              ? 'All Products'
                              : Formatters.titleCase(
                                  state.selectedCategorySlug!,
                                ),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${products.length} items',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Grid Content
                if (state.isFiltering)
                  const SliverToBoxAdapter(
                    child: SizedBox(
                      height: 360,
                      child: ProductGridShimmer(itemCount: 4),
                    ),
                  )
                else if (products.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      title: 'No products found',
                      subtitle:
                          'Try clearing your search or selecting a different category.',
                      actionLabel: 'Show All',
                      onAction: () {
                        _searchController.clear();
                        context.read<HomeCubit>().updateSearchQuery('');
                        context.read<HomeCubit>().selectCategory(null);
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            onTap: () => _openProductDetails(product),
                            onAddToCart: () => _addToCart(product),
                          );
                        },
                        childCount: products.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
