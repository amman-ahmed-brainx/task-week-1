import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:task_week_1/di.dart';
import 'package:task_week_1/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:task_week_1/features/in_app_purchase/presentation/bloc/in_app_purchase_bloc.dart';
import 'package:task_week_1/features/profile/presentation/cubit/coins_cubit.dart';
import 'package:task_week_1/core/services/deeplink/deeplink_service.dart';
import 'package:task_week_1/core/handlers/deeplink_handler.dart';
import 'package:task_week_1/core/utils/logger/logger.dart';

import 'config/routes/app_router.dart';
import 'config/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'shared_features/theme/data/models/theme_model.dart';
import 'shared_features/theme/view_models/bloc/theme_cubit.dart';
import 'shared_features/localization/view_models/bloc/localization_cubit.dart';
import 'shared_features/localization/data/models/localization_model.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final DeeplinkService _deeplinkService;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _deeplinkService = sl<DeeplinkService>();
    _initializeDeeplinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _deeplinkService.dispose();
    super.dispose();
  }

  Future<void> _initializeDeeplinks() async {
    try {
      await _deeplinkService.initialize();
      final initialLink = await _deeplinkService.getInitialLink();
      if (initialLink != null && mounted) {
        Log.i('Deeplink', 'Initial link received: $initialLink');
        _handleDeeplink(initialLink);
      }
      _linkSubscription = _deeplinkService.linkStream.listen(
        (Uri uri) {
          if (mounted) {
            Log.i('Deeplink', 'Runtime link received: $uri');
            _handleDeeplink(uri);
          }
        },
        onError: (error) {
          Log.e('Deeplink', 'Error listening to deeplinks: $error');
        },
      );
    } catch (e) {
      Log.e('Deeplink', 'Failed to initialize deeplinks: $e');
    }
  }

  void _handleDeeplink(Uri uri) {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        DeeplinkHandler.handleDeeplink(uri, AppRouter.router);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
        BlocProvider<LocalizationCubit>(
          create: (context) => LocalizationCubit(),
        ),
        BlocProvider<CartBloc>(create: (context) => CartBloc()),
        BlocProvider<InAppPurchaseBloc>(
          create:
              (context) => InAppPurchaseBloc(
                getProducts: sl(),
                purchaseProduct: sl(),
                restorePurchases: sl(),
              ),
        ),
        BlocProvider<CoinsCubit>(create: (context) => CoinsCubit()),
      ],
      child: BlocBuilder<LocalizationCubit, LocalizationModel>(
        builder: (context, localization) {
          if (context.locale != localization.locale) {
            context.setLocale(localization.locale);
          }
          return BlocBuilder<ThemeCubit, ThemeModel>(
            builder: (context, theme) {
              return MaterialApp.router(
                themeMode: theme.themeMode,
                debugShowCheckedModeBanner: false,
                title: tr(AppStrings.appName),
                theme: AppTheme().light,
                darkTheme: AppTheme().dark,
                routerConfig: AppRouter.router,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
              );
            },
          );
        },
      ),
    );
  }
}
