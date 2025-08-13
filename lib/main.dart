import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:task_week_1/core/utils/logger/logger.dart';
import 'app.dart';
import 'di.dart' as di;
import 'core/error/error_boundary.dart';

Future<void> main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await EasyLocalization.ensureInitialized();
      await di.init();
      HydratedBloc.storage = await HydratedStorage.build(
        storageDirectory: kIsWeb ? HydratedStorageDirectory.web : HydratedStorageDirectory((await getTemporaryDirectory()).path),
      );
      runApp(
        ErrorBoundary(
          child: EasyLocalization(
            supportedLocales: const [Locale('en', 'US'), Locale('ar', 'SA')],
            path: 'assets/translations',
            fallbackLocale: const Locale('en', 'US'),
            child: const MyApp(),
          ),
        ),
      );
    },
    (error, stackTrace) {
      Log.e('Run Time', 'Error: $error\nStackTrace: $stackTrace');
    },
  );
}
