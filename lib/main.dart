import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/config/environment.dart';
import 'app/helpers/shared_preferences.dart';
import 'app/routes/app_pages.dart';
import 'app/services/notification_service.dart';
import 'app/theme/app_theme.dart';
import 'app/localization/localization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await SharedPrefsHelper.init();

  // Load date formatting symbols so DateFormat can format using Arabic locale.
  await initializeDateFormatting();

  // Firebase must be initialised before any messaging API is used.
  // Configuration comes from android/app/google-services.json.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // The app keeps working without push notifications if Firebase fails.
    debugPrint('[FIREBASE] initialization failed: $e');
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  String languageCode = await SharedPrefsHelper.getString(
    SharedPrefsHelper.languageCode,
    defaultValue: 'en',
  );
  if (languageCode.isEmpty) languageCode = 'en';

  String countryCode = await SharedPrefsHelper.getString(
    SharedPrefsHelper.countryCode,
    defaultValue: 'US',
  );
  if (countryCode.isEmpty) countryCode = 'US';

  runApp(MyApp(initialLocale: Locale(languageCode, countryCode)));

  // FCM needs a running Activity (permission dialog, notification channel),
  // so it is started right after the first frame instead of before runApp().
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Get.put(NotificationService(), permanent: true);
    NotificationService.to.init();
  });
}

class MyApp extends StatelessWidget {
  final Locale initialLocale;

  const MyApp({super.key, required this.initialLocale});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      translations: Localization(),
      fallbackLocale: Localization.fallbackLocale,
      supportedLocales: Localization.supportedLocales,
      // Flutter's default Material/Cupertino delegates only support English,
      // so the global delegates are required for the Arabic locale (otherwise
      // widgets such as BottomNavigationBar throw "No MaterialLocalizations
      // found").
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      title: Environment.appName,
      locale: initialLocale,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppPages.initialPage,
      getPages: AppPages.routes,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child!,
        );
      },
    );
  }
}
