import 'package:app_links/app_links.dart';
import 'dart:async';

import '../../utils/logger/logger.dart';

abstract class DeeplinkService {
  Stream<Uri> get linkStream;

  Future<void> initialize();

  Future<Uri?> getInitialLink();

  void dispose();
}

class DeeplinkServiceImpl implements DeeplinkService {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  late final StreamController<Uri> _linkController;

  DeeplinkServiceImpl() {
    _linkController = StreamController<Uri>.broadcast();
  }

  @override
  Stream<Uri> get linkStream => _linkController.stream;

  @override
  Future<void> initialize() async {
    try {
      _linkSubscription = _appLinks.uriLinkStream.listen(
        (Uri uri) {
          _linkController.add(uri);
        },
        onError: (error) {
          Log.e('Deeplink', 'Deeplink stream error: $error');
        },
      );
    } catch (e) {
      Log.e('Deeplink', 'Failed to initialize deeplink service: $e');
    }
  }

  @override
  Future<Uri?> getInitialLink() async {
    Log.i('Deeplink', 'Getting initial link');
    Log.i('Deeplink', 'Initial link: ${await _appLinks.getInitialLink()}');
    try {
      return await _appLinks.getInitialLink();
    } catch (e) {
      Log.e('Deeplink', 'Failed to get initial link: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _linkController.close();
  }
}
