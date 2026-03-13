import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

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
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Plan de lucha contra la Anemia",
                  style: MyStyles.instance.redEA132D_43W700,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  "Ingresar como:",
                  style: MyStyles.instance.redEA132D_20W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                /*ButtonWidget(
                      onTap: () {
                        controller.tapToLoginUser();
                      },
                      text: "USUARIO",
                      width: 200,
                    ),
                    const SizedBox(height: 20),
                    ButtonWidget(
                      onTap: () {
                        controller.tapToWelcome();
                      },
                      text: "INVITADO",
                      width: 200,
                    ),*/
                InkWell(
                  onTap: () {
                    controller.tapToLoginUser();
                  },
                  child: SvgPicture.asset(
                    MyImages.instance.buttonNurse,
                    width: 160,
                    height: 60,
                  ),
                ),
                //const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    controller.tapToWelcome();
                  },
                  child: SvgPicture.asset(
                    MyImages.instance.buttonGuest,
                    width: 160,
                    height: 50,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    controller.tapToLoginUser();
                  },
                  child: SvgPicture.asset(
                    MyImages.instance.buttonAdmin,
                    width: 160,
                    height: 50,
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
