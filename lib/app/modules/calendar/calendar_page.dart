import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/calendar/widgets/calendar_appbar.dart';
import 'package:geo_anemia/app/modules/calendar/widgets/calendar_body.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
      init: CalendarController(this),
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: CalendarAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: ScrollController(),
                    child: const CalendarBody(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
