import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/products_bloc.dart';
import '../../../../config/routes/app_router.dart';
import '../widgets/product_card.dart';
import '../../../../config/widgets/shimmer_loading.dart';
import '../../../../config/widgets/animated_refresh.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductsBloc()..add(LoadProducts()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Products'),
          actions: [
            IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          ],
        ),
        body: BlocBuilder<ProductsBloc, ProductsState>(
          builder: (context, state) {
            if (state is ProductsLoading) {
              return AnimatedRefreshIndicator(
                onRefresh: () async {
                  context.read<ProductsBloc>().add(LoadProducts());
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: Theme.of(context).primaryColor,
                child: GridShimmer(
                  padding: const EdgeInsets.all(16),
                  itemShimmer: const ProductCardShimmer(),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.6,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                ),
              );
            }
            if (state is ProductsError) {
              return BouncingRefreshIndicator(
                onRefresh: () async {
                  context.read<ProductsBloc>().add(LoadProducts());
                  // Wait for the bloc to complete the loading
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: Theme.of(context).primaryColor,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height - 200,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Oops! Something went wrong',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.message,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[500]),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Pull down to refresh',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[400]),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              context.read<ProductsBloc>().add(LoadProducts());
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            if (state is ProductsLoaded) {
              return BouncingRefreshIndicator(
                onRefresh: () async {
                  context.read<ProductsBloc>().add(LoadProducts());
                  await Future.delayed(const Duration(milliseconds: 1000));
                },
                color: Theme.of(context).primaryColor,
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.61,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: state.products.length,
                  itemBuilder: (context, index) {
                    final product = state.products[index];
                    return ProductCard(
                      product: product,
                      index: index,
                      onTap:
                          () => context.goNamed(
                            AppRouter.productDetailsRoute,
                            pathParameters: {'id': product.id},
                          ),
                    );
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
