import 'dart:ui' show PlatformDispatcher;
import 'core/crash/crash_reporting.dart';
import 'core/network/api_client.dart';
import 'core/analytics/screen_tracking.dart';
import 'core/analytics/activity_tracker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/push/push_background.dart';
import 'core/l10n/failure_text.dart';
import 'l10n/app_localizations.dart';
import 'core/widgets/language_choice.dart';
import 'core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'core/widgets/splash_overlay.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;
import 'dart:async';
import 'dart:io';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'features/payments/data/store_billing.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'core/di/injection_container.dart' as di;
import 'core/utils/app_logger.dart';
import 'core/navigation/app_router.dart';
import 'core/push/push_service.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/bloc/bloc.dart';
import 'features/dashboard/presentation/bloc/bloc.dart';
import 'features/jobs/presentation/bloc/bloc.dart';
import 'features/cv_optimization/presentation/bloc/cv_optimization_bloc.dart';
import 'core/network/app_identity.dart';

void main() {
  // To make zone errors fatal (as suggested in the error message)
  // BindingBase.debugZoneErrorsAreFatal = true;

  // Run the app inside a zone to catch any errors
  runZonedGuarded(() async {
    // Initialize WebView platform before Flutter is initialized
    if (WebViewPlatform.instance == null) {
      if (Platform.isAndroid) {
        WebViewPlatform.instance = AndroidWebViewPlatform();
      } else if (Platform.isIOS) {
        WebViewPlatform.instance = WebKitWebViewPlatform();
      }
    }

    // Ensure Flutter is initialized - MUST be in the same zone as runApp
    WidgetsFlutterBinding.ensureInitialized();

    // Crash reports (Crashlytics, release builds), before anything else can fail
    await CrashReporting.init();

    // Catch any errors that occur during initialization
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      appLogger.e('Flutter error',
          error: details.exception, stackTrace: details.stack);
      CrashReporting.flutterError(details);
    };
    // Errors outside Flutter's frames (platform channels, async gaps)
    PlatformDispatcher.instance.onError = (error, stack) {
      CrashReporting.error(error, stack, fatal: true);
      return true;
    };

    // Set preferred orientations
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Initialize dependencies
    await di.init();
    // What people do in the app, sent in batches (Admin > App Activity). Never blocks start-up.
    unawaited(ActivityTracker.instance.init(api: di.sl<ApiClient>()).then((_) => startScreenTracking()));
    await di.sl<ThemeController>().load();
    await di.sl<LocaleController>().load();
    // Standard error messages are made far from any screen, so they read the language from here.
    final language = di.sl<LocaleController>();
    FailureText.languageCode = language.value.languageCode;
    language.addListener(() => FailureText.languageCode = language.value.languageCode);
    // Read once, before the first request, so app-config already carries the install headers
    await AppIdentity.headers();
    await di.sl<AppConfig>().load();
    // Store payments: deliver any Google Play purchase that was paid but not yet confirmed
    // (app closed mid-payment, no network). Also started on the first purchase.
    if (di.sl<AppConfig>().paymentMode == PaymentMode.store) {
      unawaited(di.sl<StoreBilling>().start());
    }

    // Pushes arriving while the app is in the background or closed: shown with their buttons.
    FirebaseMessaging.onBackgroundMessage(onPushInBackground);

    // Push notifications (no-op on platforms without Firebase config)
    await di.sl<PushService>().init(onOpenPath: AppRouter.router.go);

    // Run the app in the same zone as the Flutter binding initialization
    runApp(const AjiriwaApp());
  }, (error, stackTrace) {
    appLogger.e('Unhandled zone error', error: error, stackTrace: stackTrace);
    CrashReporting.error(error, stackTrace);
  });
}

/// The main app widget
class AjiriwaApp extends StatelessWidget {
  /// Constructor
  const AjiriwaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => di.sl<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<DashboardBloc>(
          create: (context) => di.sl<DashboardBloc>(),
        ),
        BlocProvider<JobsBloc>(
          create: (context) => di.sl<JobsBloc>(),
        ),
        BlocProvider<CvOptimizationBloc>(
          create: (context) => di.sl<CvOptimizationBloc>(),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) => current is Authenticated && !current.switching,
        listener: (context, state) {
          if (state is Authenticated) CrashReporting.setUser(state.user.id);
          final push = di.sl<PushService>();
          // A tap that opened the app waits in AppRouter.deferredLocation; the router opens it.
          push.registerDevice();
        },
        child: ValueListenableBuilder<Locale>(
          valueListenable: di.sl<LocaleController>(),
          builder: (context, locale, _) => ValueListenableBuilder<ThemeMode>(
          valueListenable: di.sl<ThemeController>(),
          builder: (context, themeMode, _) => MaterialApp.router(
            title: 'Ajiriwa',
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeMode,
            locale: locale,
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              final dark = Theme.of(context).brightness == Brightness.dark;
              // Keep the status and navigation bar icons readable on either theme.
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness:
                      dark ? Brightness.light : Brightness.dark,
                  statusBarBrightness:
                      dark ? Brightness.dark : Brightness.light,
                  systemNavigationBarColor:
                      Theme.of(context).colorScheme.surface,
                  systemNavigationBarIconBrightness:
                      dark ? Brightness.light : Brightness.dark,
                ),
                // The opening animation plays over the app while it loads (see SplashOverlay).
                child: Stack(
                  children: [
                    // Until a language is picked, ask for one before anything else.
                    ValueListenableBuilder<bool>(
                      valueListenable: di.sl<LocaleController>().hasChosen,
                      builder: (context, chosen, _) => chosen
                          ? (child ?? const SizedBox.shrink())
                          : LanguageChoiceScreen(controller: di.sl<LocaleController>()),
                    ),
                    const Positioned.fill(child: SplashOverlay()),
                  ],
                ),
              );
            },
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              FlutterQuillLocalizations.delegate,
              AppLocalizations.delegate,
            ],
            supportedLocales: const [Locale('sw'), Locale('en')],
          ),
        ),
        ),
      ),
    );
  }
}
