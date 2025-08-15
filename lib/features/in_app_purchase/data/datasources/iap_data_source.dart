import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:logger/logger.dart';
import '../models/product_model.dart';

abstract class IAPDataSource {
  Future<List<ProductModel>> getProducts();
  Future<bool> purchaseProduct(String productId);
  Future<bool> restorePurchases();
}

class IAPDataSourceImpl implements IAPDataSource {
  final InAppPurchase _inAppPurchase;
  final StreamController<PurchaseStatus> _purchaseController;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  final Map<String, ProductDetails> _cachedProductDetails = {};
  bool _isInitialized = false;
  static const _kProductIds = <String>['coins_100', 'coins_500'];

  IAPDataSourceImpl(this._inAppPurchase)
    : _purchaseController = StreamController<PurchaseStatus>.broadcast() {
    _initStoreInfo();
  }

  Future<void> _initStoreInfo() async {
    final Stream<List<PurchaseDetails>> purchaseUpdates =
        _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdates.listen(
      _handlePurchaseUpdates,
      onDone: () {
        _subscription.cancel();
      },
    );

    await _loadAndCacheProductDetails();
  }

  Future<void> _loadAndCacheProductDetails() async {
    try {
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails(_kProductIds.toSet());
      if (response.error == null) {
        for (final productDetails in response.productDetails) {
          _cachedProductDetails[productDetails.id] = productDetails;
        }
        _isInitialized = true;
        Logger().d('Product details cached: ${_cachedProductDetails.keys}');
      }
    } catch (e) {
      Logger().e('Failed to cache product details: $e');
    }
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) {
    purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {
      Logger().d(
        'Purchase Status: ${purchaseDetails.status} for ${purchaseDetails.productID}',
      );

      if (purchaseDetails.status == PurchaseStatus.pending) {
        Logger().d('Purchase pending for ${purchaseDetails.productID}');
        _purchaseController.add(PurchaseStatus.pending);
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        Logger().e(
          'Purchase Error: ${purchaseDetails.error} for ${purchaseDetails.productID}',
        );
        _purchaseController.add(PurchaseStatus.error);

        if (purchaseDetails.pendingCompletePurchase) {
          Logger().d(
            'Completing failed purchase for ${purchaseDetails.productID}',
          );
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
      } else if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        Logger().d('Purchase successful for ${purchaseDetails.productID}');

        _purchaseController.add(
          purchaseDetails.status == PurchaseStatus.purchased
              ? PurchaseStatus.purchased
              : PurchaseStatus.restored,
        );

        if (purchaseDetails.pendingCompletePurchase) {
          Logger().d('Completing purchase for ${purchaseDetails.productID}');
          await _inAppPurchase.completePurchase(purchaseDetails);
          Logger().d('Purchase completed for ${purchaseDetails.productID}');
        }
      }
    });
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails(_kProductIds.toSet());
      if (response.error != null) {
        throw Exception('Error loading products: ${response.error}');
      }
      return response.productDetails
          .map((details) => ProductModel.fromProductDetails(details))
          .toList();
    } catch (e, s) {
      Logger().e('Failed to load products', error: e, stackTrace: s);
      throw Exception('Failed to load products');
    }
  }

  @override
  Future<bool> purchaseProduct(String productId) async {
    if (!_isInitialized || !_cachedProductDetails.containsKey(productId)) {
      await _loadAndCacheProductDetails();
    }

    final productDetails = _cachedProductDetails[productId];
    if (productDetails == null) {
      throw Exception('Product not found: $productId');
    }

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: productDetails,
    );

    Logger().d('Initiating purchase for: $productId');
    return _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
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

  void dispose() {
    _subscription.cancel();
    _purchaseController.close();
    _cachedProductDetails.clear();
  }
}
