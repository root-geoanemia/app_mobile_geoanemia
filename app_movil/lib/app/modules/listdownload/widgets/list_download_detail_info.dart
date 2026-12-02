import 'dart:io';

import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_android.dart';
import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_ios.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class ListDownloadDetailInfo extends StatelessWidget {
  const ListDownloadDetailInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListDownloadController>(
      builder:
          (controller) => Expanded(
            child: (Platform.isIOS) ? ListDownloadIos() : ListDownloadAndroid(),
          ),
    );
  }
}
