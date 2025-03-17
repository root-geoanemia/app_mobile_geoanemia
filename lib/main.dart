import 'package:flutter/material.dart';
import 'package:geo_anemia/app/routes/app_pages.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

import 'app/util/exports.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.instance.init(
    apiHost: AppHelpers.instance.envUrlDebug,
    debugMode: false,
    env: Environment.dev,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      locale: const Locale("es", "ES"),
      title: 'GeoAnemia',
      theme: ThemeData(
        scaffoldBackgroundColor: MyColors.instance.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
        useMaterial3: true,
        fontFamily: "BarlowSemiCondensed",
      ),
      home: const SplashPage(),
      initialBinding: SplashBinding(),
      debugShowCheckedModeBanner: false,
      getPages: AppPages.pages,
    );
  }
}
