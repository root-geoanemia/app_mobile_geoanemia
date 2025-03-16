import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:geo_anemia/app/global_widgets/logo_geo_anemia.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
      builder: (controller) {
        controller.splashPage = this;
        return Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              color: MyColors.instance.white,
            ),
            ZoomIn(
              delay: const Duration(seconds: 1),
              duration: const Duration(seconds: 2),
              child: const Center(child: LogoGeoAnemia()),
            ),
          ],
        );
      },
    );
  }
}
