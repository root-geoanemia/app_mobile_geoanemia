import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/welcome/widgets/welcome_appbar.dart';
import 'package:geo_anemia/app/modules/welcome/widgets/welcome_body.dart';
import 'package:geo_anemia/app/modules/welcome/widgets/welcome_bottom.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WelcomeController>(
      builder:
          (controller) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: CustomSystemUi.setNavigationBarColor(
              navBarColor: MyColors.instance.orangeFE6800,
            ),
            child: PopScope(
              canPop: false,
              child: Container(
                color: MyColors.instance.backgroundColor,
                child: SafeArea(
                  bottom: false,
                  child: Scaffold(
                    backgroundColor: MyColors.instance.white,
                    extendBody: true,
                    /*appBar: const PreferredSize(
                      preferredSize: Size.fromHeight(65),
                      child: WelcomeAppbar(),
                    ),*/
                    body: WelcomeBody(),
                    bottomNavigationBar: WelcomeBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
