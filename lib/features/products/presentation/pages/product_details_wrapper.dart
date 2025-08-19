import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../di.dart';
import '../bloc/product_details_bloc.dart';
import 'product_details_page.dart';
import '../../../../config/routes/app_router.dart';
import 'product_not_found_page.dart';

class ProductDetailsWrapper extends StatefulWidget {
  final String productId;

  const ProductDetailsWrapper({super.key, required this.productId});

  @override
  State<ProductDetailsWrapper> createState() => _ProductDetailsWrapperState();
}

class _ProductDetailsWrapperState extends State<ProductDetailsWrapper> {
  late final ProductDetailsBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = sl<ProductDetailsBloc>()..add(LoadProductDetails(widget.productId));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        bloc: _bloc,
        builder: (context, state) {
          if (state is ProductDetailsLoading) {
            return const ProductDetailsLoadingPage();
          }

          if (state is ProductDetailsNotFound) {
            return const ProductNotFoundPage();
          }

          if (state is ProductDetailsError) {
            return ProductDetailsErrorPage(
              error: state.message,
              productId: widget.productId,
              onRetry: () {
                _bloc.add(RefreshProductDetails(widget.productId));
              },
            );
          }

          if (state is ProductDetailsLoaded) {
            return ProductDetailsPage(product: state.product);
          }

          if (state is ProductDetailsRefreshing) {
            return ProductDetailsPage(
              product: state.product,
              isRefreshing: true,
            );
          }

          return const ProductDetailsLoadingPage();
        },
      ),
    );
  }
}

class ProductDetailsLoadingPage extends StatelessWidget {
  const ProductDetailsLoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loading...'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(AppRouter.productsRoute),
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading product details...'),
          ],
        ),
      ),
    );
  }
}
class ProductDetailsErrorPage extends StatelessWidget {
  final String error;
  final String productId;
  final VoidCallback? onRetry;

  const ProductDetailsErrorPage({
    super.key,
    required this.error,
    required this.productId,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(AppRouter.productsRoute),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 120,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 24),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              error,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (onRetry != null) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.goNamed(AppRouter.productsRoute),
                icon: const Icon(Icons.shopping_bag),
                label: const Text('Browse Products'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
