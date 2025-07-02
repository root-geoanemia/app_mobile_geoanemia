import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/videoshome/widgets/videos_home_appbar.dart';
import 'package:geo_anemia/app/modules/videoshome/widgets/videos_home_body.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class VideosHomePage extends StatelessWidget {
  const VideosHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VideosHomeController>(
      init: VideosHomeController(this),
      dispose: (_) => Get.delete<VideosHomeController>(),
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: VideosHomeAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: const VideosHomeBody(),
                ),
              ),
            ),
          ),
    );
  }
}
