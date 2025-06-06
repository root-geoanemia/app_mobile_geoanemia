import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/scheduledetail/widgets/schedule_detail_appbar.dart';
import 'package:geo_anemia/app/modules/scheduledetail/widgets/schedule_detail_body.dart';
import 'package:geo_anemia/app/modules/scheduledetail/widgets/schedule_detail_bottom.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ScheduleDetailPage extends StatelessWidget {
  const ScheduleDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ScheduleDetailController>(
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: ScheduleDetailAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: ScrollController(),
                    child: ScheduleDetailBody(),
                  ),
                  bottomNavigationBar: ScheduleDetailBottom(),
                ),
              ),
            ),
          ),
    );
  }
}
