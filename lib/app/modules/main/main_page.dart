import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_body.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder:
          (controller) => Container(
            color: MyColors.instance.backgroundColor,
            child: SafeArea(
              child: Scaffold(
                backgroundColor: MyColors.instance.white,
                body: MainBody(),
              ),
            ),
          ),
    );
  }
}
