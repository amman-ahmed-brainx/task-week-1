import 'package:in_app_purchase/in_app_purchase.dart';
import '../../domain/entities/product.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    required super.currencyCode,
    required super.currencySymbol,
  });

  factory ProductModel.fromProductDetails(ProductDetails details) {
    return ProductModel(
      id: details.id,
      title: details.title,
      description: details.description,
      price: details.rawPrice,
      currencyCode: details.currencyCode,
      currencySymbol: details.currencySymbol,
    );
  }
}
