import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/calendar/widgets/calendar_appbar.dart';
import 'package:geo_anemia/app/modules/calendar/widgets/calendar_body.dart';
import 'package:geo_anemia/app/modules/calendar/widgets/calendar_bottom.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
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
                    appBar: const PreferredSize(
                      preferredSize: Size.fromHeight(65),
                      child: CalendarAppbar(),
                    ),
                    backgroundColor: MyColors.instance.white,
                    body:
                        (Platform.isIOS)
                            ? RawScrollbar(
                              thumbColor: MyColors.instance.redEA132D,
                              radius: const Radius.circular(10),
                              thickness: 10,
                              thumbVisibility: false,
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: ScrollController(),
                                child: const CalendarBody(),
                              ),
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
                              child: Scrollbar(
                                controller: ScrollController(),
                                child: SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  controller: ScrollController(),
                                  child: const CalendarBody(),
                                ),
                              ),
                            ),
                    /*SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      controller: ScrollController(),
                      child: const CalendarBody(),
                    ),*/
                    bottomNavigationBar: CalendarBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
