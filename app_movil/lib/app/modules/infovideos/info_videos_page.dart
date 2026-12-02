import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/infovideos/widgets/info_videos_appbar.dart';
import 'package:geo_anemia/app/modules/infovideos/widgets/info_videos_body.dart';
import 'package:geo_anemia/app/modules/infovideos/widgets/info_videos_bottom.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class InfoVideosPage extends StatelessWidget {
  const InfoVideosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoVideosController>(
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
                    appBar: const PreferredSize(
                      preferredSize: Size.fromHeight(80),
                      child: InfoVideosAppbar(),
                    ),
                    body:
                        (Platform.isIOS)
                            ? RawScrollbar(
                              thumbColor: MyColors.instance.redEA132D,
                              radius: const Radius.circular(10),
                              thickness: 10,
                              thumbVisibility: false,
                              child: const InfoVideosBody(),
                            )
                            : ScrollbarTheme(
                              data: ScrollbarThemeData(
                                thumbColor: WidgetStateProperty.all(
                                  MyColors.instance.redEA132D,
                                ),
                                thickness: WidgetStateProperty.all(10),
                                radius: Radius.circular(10),
                                trackColor: WidgetStateProperty.all(
                                  MyColors.instance.redEA132D,
                                ),
                              ),
                              child: const InfoVideosBody(),
                            ),
                    bottomNavigationBar: InfoVideosBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
