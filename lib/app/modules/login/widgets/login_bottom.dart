import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class LoginBottom extends StatelessWidget {
  const LoginBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical10,
            child: Column(
              children: [
                ButtonWidget(
                  onTap: () {
                    //controller.tapToLoginUser();
                  },
                  text: "INGRESAR",
                  width: 200,
                ),
                const SizedBox(height: 20),
                ButtonWidget(
                  onTap: () {
                    //controller.tapToGuest();
                  },
                  text: "OMITIR",
                  width: 200,
                ),
              ],
            ),
          ),
    );
  }
}
