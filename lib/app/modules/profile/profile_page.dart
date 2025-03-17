import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder:
          (controller) => Container(
            color: MyColors.instance.backgroundColor,
            child: SafeArea(
              child: Scaffold(
                backgroundColor: MyColors.instance.white,
                body: const Text("Profile"),
              ),
            ),
          ),
    );
  }
}
