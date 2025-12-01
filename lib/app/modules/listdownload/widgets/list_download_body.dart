import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:geo_anemia/app/global_widgets/dropdown_widget.dart';
import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_detail_info.dart';
import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_filters.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListDownloadBody extends StatelessWidget {
  const ListDownloadBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListDownloadController>(
      builder:
          (controller) =>
              (controller.listDownloadConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [ListDownloadFilters(), ListDownloadDetailInfo()],
                  ),
    );
  }
}
