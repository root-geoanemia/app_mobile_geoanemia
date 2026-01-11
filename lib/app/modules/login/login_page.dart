import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/data/others/dialogs_api.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/login/widgets/login_appbar.dart';
import 'package:geo_anemia/app/modules/login/widgets/login_body.dart';
import 'package:geo_anemia/app/modules/login/widgets/login_bottom.dart';

import 'package:get/get.dart';

import '../../util/exports.dart';

class LoginPage extends StatelessWidget with DialogApi {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return GetBuilder<LoginController>(
      builder:
          (_) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: CustomSystemUi.setNavigationBarColor(
              navBarColor: MyColors.instance.white,
            ),
            child: PopScope(
              canPop: false,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: Container(
                  color: MyColors.instance.backgroundColor,
                  child: SafeArea(
                    child: Scaffold(
                      backgroundColor: MyColors.instance.white,
                      /* appBar: const PreferredSize(
                        preferredSize: Size.fromHeight(65),
                        child: LoginAppbar(),
                      ),*/
                      body: SingleChildScrollView(
                        physics:
                            isKeyboardOpen
                                ? const BouncingScrollPhysics()
                                : const NeverScrollableScrollPhysics(),
                        controller: ScrollController(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: const LoginBody(),
                      ),
                      bottomNavigationBar: LoginBottom(),
                    ),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
