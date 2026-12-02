import 'package:flutter/material.dart';
import 'package:geo_anemia/app/routes/app_pages.dart';
import 'package:geo_anemia/app/util/preferences.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

import 'app/util/exports.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.instance.init(
    apiHost: AppHelpers.instance.envUrlProd,
    debugMode: false,
    env: Environment.prod,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      onInit: () {
        Prefs.init();
      },
      locale: const Locale("es", "ES"),
      title: 'GeoAnemia',
      theme: ThemeData(
        scaffoldBackgroundColor: MyColors.instance.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
        useMaterial3: true,
        fontFamily: "Aileron",
      ),
      home: const SplashPage(),
      initialBinding: SplashBinding(),
      debugShowCheckedModeBanner: false,
      getPages: AppPages.pages,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(1.0)),
          child: child!,
        );
      },
    );
  }
}
