import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/childprofile/widgets/child_profile_appbar.dart';
import 'package:geo_anemia/app/modules/childprofile/widgets/child_profile_body.dart';
import 'package:geo_anemia/app/modules/childprofile/widgets/child_profile_bottom.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ChildProfilePage extends StatelessWidget {
  const ChildProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChildProfileController>(
      init: ChildProfileController(this),
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: ChildProfileAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: ScrollController(),
                    child: const ChildProfileBody(),
                  ),
                  // bottomNavigationBar: ChildProfileBottom(),
                ),
              ),
            ),
          ),
    );
  }
}
