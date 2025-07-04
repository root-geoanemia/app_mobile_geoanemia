import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geo_anemia/app/modules/login/widgets/login_appbar.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class LoginBody extends StatelessWidget {
  const LoginBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder:
          (controller) => Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  MyImages.instance.backgroundCerroVerde,
                  fit: BoxFit.cover,
                  //opacity: const AlwaysStoppedAnimation(.2),
                ),
              ),
              Padding(
                padding: MyMargins.instance.marginHorizontal20Vertical30,
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LoginAppbar(),
                    const SizedBox(height: 40),
                    Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(MyImages.instance.userIconPng),
                            fit: BoxFit.cover,
                          ),
                          /*border: Border.all(
                            width: 3,
                            color: MyColors.instance.redEA132D,
                          ),
                          borderRadius: BorderRadius.circular(90),*/
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                    FormFieldWidget(
                      text: "Nombre",
                      onChanged: (value) {
                        controller.validateName(value);
                      },
                      controller: controller.loginConnections.nameController,
                      focusNode: controller.loginConnections.fieldName,
                      onSubmitted: (p0) {
                        FocusScope.of(context).requestFocus(
                          controller.loginConnections.fieldPassword,
                        );
                      },
                      isError: !controller.loginConnections.isValidName,
                      keyboardType: TextInputType.text,
                    ),
                    const SizedBox(height: 20),
                    FormFieldWidget(
                      text: "Contraseña",
                      isPassword: true,
                      isVisiblePass: controller.loginConnections.isVisiblePass,
                      tapViewPass: () {
                        controller.tapViewPassw();
                      },
                      onChanged: (value) {
                        controller.validatePassword(value);
                      },
                      controller:
                          controller.loginConnections.passwordController,
                      focusNode: controller.loginConnections.fieldPassword,
                      onSubmitted: (p0) {
                        FocusScope.of(context).unfocus();
                      },
                      isError: !controller.loginConnections.isValidPassword,
                      keyboardType: TextInputType.text,
                    ),
                    const SizedBox(height: 60),
                    /*ButtonWidget(
                      onTap: () {
                        FocusScope.of(
                          context,
                        ).requestFocus(controller.loginConnections.fieldName);
                        controller.setToLogin();
                      },
                      text: "INGRESAR",
                      width: 200,
                    ),
                    const SizedBox(height: 20),
                    ButtonWidget(
                      onTap: () {
                        controller.tapToWelcome();
                      },
                      text: "OMITIR",
                      width: 200,
                    ),*/
                    InkWell(
                      onTap: () {
                        FocusScope.of(
                          context,
                        ).requestFocus(controller.loginConnections.fieldName);
                        controller.setToLogin();
                      },
                      child: SvgPicture.asset(
                        MyImages.instance.buttonGetInto,
                        height: 60,
                      ),
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: () {
                        controller.tapToWelcome();
                      },
                      child: SvgPicture.asset(
                        MyImages.instance.buttonSkip,
                        height: 60,
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
    );
  }
}
