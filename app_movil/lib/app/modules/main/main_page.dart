import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/data/others/dialogs_api.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_body.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_bottom.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class MainPage extends StatelessWidget with DialogApi {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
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
                    body: MainBody(),
                    bottomNavigationBar: MainBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
