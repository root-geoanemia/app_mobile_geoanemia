import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/prelogin/widgets/pre_login_body.dart';
import 'package:geo_anemia/app/modules/prelogin/widgets/pre_login_bottom.dart';

import 'package:get/get.dart';

import '../../util/exports.dart';

class PreLoginPage extends StatelessWidget {
  const PreLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PreLoginController>(
      builder:
          (controller) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: CustomSystemUi.setNavigationBarColor(
              navBarColor: MyColors.instance.white,
            ),
            child: PopScope(
              canPop: false,
              child: Container(
                color: MyColors.instance.backgroundColor,
                child: SafeArea(
                  child: Scaffold(
                    backgroundColor: MyColors.instance.white,
                    body: const PreLoginBody(),
                    bottomNavigationBar: SizedBox(
                      height: 250,
                      child: PreLoginBottom(),
                    ),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
