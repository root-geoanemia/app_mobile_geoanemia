import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/newwelcome/widgets/new_welcome_appbar.dart';
import 'package:geo_anemia/app/modules/newwelcome/widgets/new_welcome_body.dart';
import 'package:geo_anemia/app/modules/newwelcome/widgets/new_welcome_bottom.dart';

import 'package:get/get.dart';

import '../../util/exports.dart';

class NewWelcomePage extends StatelessWidget {
  const NewWelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewWelcomeController>(
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  backgroundColor: MyColors.instance.white,
                  /*appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: NewWelcomeAppbar(),
                  ),*/
                  body: NewWelcomeBody(),
                  bottomNavigationBar: NewWelcomeBottom(),
                ),
              ),
            ),
          ),
    );
  }
}
