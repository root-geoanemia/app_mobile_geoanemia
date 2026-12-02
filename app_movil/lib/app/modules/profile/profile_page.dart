import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/profile/widgets/profile_appbar.dart';
import 'package:geo_anemia/app/modules/profile/widgets/profile_body.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: ProfileAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: const ProfileBody(),
                ),
              ),
            ),
          ),
    );
  }
}
