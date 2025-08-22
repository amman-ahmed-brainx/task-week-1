import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/routes/app_router.dart';

class ProductNotFoundPage extends StatelessWidget {
  final String? productId;
  final String? errorMessage;

  const ProductNotFoundPage({super.key, this.productId, this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Not Found'),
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
            Icon(Icons.search_off_rounded, size: 120, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'Product Not Found',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              productId != null
                  ? 'We couldn\'t find a product with ID: $productId'
                  : errorMessage ??
                      'The product you\'re looking for doesn\'t exist.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.goNamed(AppRouter.productsRoute),
                icon: const Icon(Icons.shopping_bag),
                label: const Text('Browse All Products'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
