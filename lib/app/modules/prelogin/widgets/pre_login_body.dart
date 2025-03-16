import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class PreLoginBody extends StatelessWidget {
  const PreLoginBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PreLoginController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal20Vertical30,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Luchemos contra la Anemia",
                  style: MyStyles.instance.redE11429_45W900,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                Text(
                  "Ingrese como",
                  style: MyStyles.instance.redE11429_20W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                ButtonWidget(
                  onTap: () {
                    controller.tapToLoginUser();
                  },
                  text: "USUARIO",
                  width: 200,
                ),
                const SizedBox(height: 20),
                ButtonWidget(
                  onTap: () {
                    controller.tapToGuest();
                  },
                  text: "INVITADO",
                  width: 200,
                ),
                const SizedBox(height: 40),
                Image.asset(
                  MyImages.instance.imageAnemia,

                  height: MediaQuery.of(context).size.height * 0.4,
                ),
              ],
            ),
          ),
    );
  }
}
