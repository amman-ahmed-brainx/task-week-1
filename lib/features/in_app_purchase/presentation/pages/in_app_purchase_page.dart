import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../bloc/in_app_purchase_bloc.dart';

class InAppPurchasePage extends StatelessWidget {
  const InAppPurchasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('In-App Purchases'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: () {
              context.read<InAppPurchaseBloc>().add(RestorePurchases());
            },
          ),
        ],
      ),
      body: BlocConsumer<InAppPurchaseBloc, InAppPurchaseState>(
        listener: (context, state) {
          if (state is PurchaseError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is PurchaseSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase successful!')));
          } else if (state is RestorePurchasesSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchases restored successfully!')));
          }
        },
        builder: (context, state) {
          if (state is InAppPurchaseLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProductsLoaded) {
            return ProductsList(products: state.products);
          } else {
            return Center(
              child: ElevatedButton(
                onPressed: () {
                  context.read<InAppPurchaseBloc>().add(LoadProducts());
                },
                child: const Text('Load Products'),
              ),
            );
          }
        },
      ),
    );
  }
}

class ProductsList extends StatelessWidget {
  final List<ProductEntity> products;

  const ProductsList({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          margin: const EdgeInsets.all(8.0),
          child: ListTile(
            title: Text(product.title),
            subtitle: Text(product.description),
            trailing: ElevatedButton(
              onPressed: () {
                context.read<InAppPurchaseBloc>().add(PurchaseProduct(product.id));
              },
              child: Text('${product.currencySymbol}${product.price}'),
            ),
          ),
        );
      },
    );
  }
}
