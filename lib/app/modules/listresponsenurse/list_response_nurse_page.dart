import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/others/dialogs_api.dart';
import 'package:geo_anemia/app/modules/listresponsenurse/widgets/list_response_nurse_appbar.dart';
import 'package:geo_anemia/app/modules/listresponsenurse/widgets/list_response_nurse_body.dart';
import 'package:geo_anemia/app/modules/listresponsenurse/widgets/list_response_nurse_bottom.dart';

import 'package:get/get.dart';

import '../../util/exports.dart';

class ListResponseNursePage extends StatelessWidget with DialogApi {
  const ListResponseNursePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListResponseNurseController>(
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
                      child: ListResponseNurseAppbar(),
                    ),
                    body:
                        (Platform.isIOS)
                            ? const ListResponseNurseBody()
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
                              child: const ListResponseNurseBody(),
                            ),
                    bottomNavigationBar: ListResponseNurseBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
