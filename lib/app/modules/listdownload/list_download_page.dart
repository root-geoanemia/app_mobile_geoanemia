import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/others/dialogs_api.dart';
import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_appbar.dart';
import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_body.dart';
import 'package:geo_anemia/app/modules/listdownload/widgets/list_download_bottom.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class ListDownloadPage extends StatelessWidget with DialogApi {
  const ListDownloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListDownloadController>(
      builder:
          (controller) => PopScope(
            canPop: false,
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Container(
                color: MyColors.instance.backgroundColor,
                child: SafeArea(
                  child: Scaffold(
                    backgroundColor: MyColors.instance.white,
                    appBar: const PreferredSize(
                      preferredSize: Size.fromHeight(80),
                      child: ListDownloadAppbar(),
                    ),
                    body:
                        (Platform.isIOS)
                            ? /*RawScrollbar(
                              thumbColor: MyColors.instance.redEA132D,
                              radius: const Radius.circular(10),
                              thickness: 10,
                              thumbVisibility: false,
                              child: const ListDownloadBody(),
                            )*/ const ListDownloadBody()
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
                              child: const ListDownloadBody(),
                            ),
                    bottomNavigationBar: ListDownloadBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
