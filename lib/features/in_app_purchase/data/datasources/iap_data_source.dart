import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:logger/logger.dart';
import '../models/product_model.dart';

abstract class IAPDataSource {
  Future<List<ProductModel>> getProducts();
  Future<bool> purchaseProduct(String productId);
  Future<bool> restorePurchases();
  Future<bool> verifyPurchase(String productId);
  Stream<PurchaseStatus> get purchaseStream;
}

class IAPDataSourceImpl implements IAPDataSource {
  final InAppPurchase _inAppPurchase;
  final StreamController<PurchaseStatus> _purchaseController;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  static const _kProductIds = <String>['product_1', 'product_2'];

  IAPDataSourceImpl(this._inAppPurchase) : _purchaseController = StreamController<PurchaseStatus>.broadcast() {
    _initStoreInfo();
  }

  Future<void> _initStoreInfo() async {
    final Stream<List<PurchaseDetails>> purchaseUpdates = _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdates.listen(
      _handlePurchaseUpdates,
      onDone: () {
        _subscription.cancel();
      },
    );
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) {
    purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        _purchaseController.add(PurchaseStatus.pending);
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        _purchaseController.add(PurchaseStatus.error);
      } else if (purchaseDetails.status == PurchaseStatus.purchased || purchaseDetails.status == PurchaseStatus.restored) {
        bool valid = await _verifyPurchase(purchaseDetails);
        if (valid) {
          _purchaseController.add(purchaseDetails.status == PurchaseStatus.purchased ? PurchaseStatus.purchased : PurchaseStatus.restored);
        } else {
          _purchaseController.add(PurchaseStatus.error);
        }
      }
      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
    });
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(_kProductIds.toSet());
      if (response.error != null) {
        throw Exception('Error loading products: ${response.error}');
      }
      return response.productDetails.map((details) => ProductModel.fromProductDetails(details)).toList();
    } catch (e, s) {
      Logger().e('Failed to load products', error: e, stackTrace: s);
      throw Exception('Failed to load products');
    }
  }

  @override
  Future<bool> purchaseProduct(String productId) async {
    final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails({productId});

    if (response.error != null) {
      throw Exception('Error loading product: ${response.error}');
    }

    if (response.productDetails.isEmpty) {
      throw Exception('Product not found');
    }

    final PurchaseParam purchaseParam = PurchaseParam(productDetails: response.productDetails.first);

    return _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  @override
  Future<bool> restorePurchases() async {
    try {
      await _inAppPurchase.restorePurchases();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> verifyPurchase(String productId) async {
    // Implement your purchase verification logic here
    // This might involve checking with your backend server
    return true;
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // Add your verification logic here
    // For iOS, you might want to verify the receipt with App Store
    return true;
  }

  @override
  Stream<PurchaseStatus> get purchaseStream => _purchaseController.stream;

  void dispose() {
    _subscription.cancel();
    _purchaseController.close();
  }
}
