import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class MainBody extends StatelessWidget {
  const MainBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical30,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    controller.tapToWelcome();
                  },
                  child: Text(
                    "Inicio",
                    style: MyStyles.instance.redE11429_45W900,
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    controller.tapToInfoVideos();
                  },
                  child: Text(
                    "Videos",
                    style: MyStyles.instance.redE11429_45W900,
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    controller.tapToProfile();
                  },
                  child: Text(
                    "Perfil",
                    style: MyStyles.instance.redE11429_45W900,
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    controller.tapToSignOffDialog();
                  },
                  child: Text(
                    "Cerrar Sesión",
                    style: MyStyles.instance.redE11429_45W900,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
    );
  }
}
