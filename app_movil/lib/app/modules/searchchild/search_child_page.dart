import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/searchchild/widgets/search_child_appbar.dart';
import 'package:geo_anemia/app/modules/searchchild/widgets/search_child_body.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class SearchChildPage extends StatelessWidget {
  const SearchChildPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SearchChildController>(
      init: SearchChildController(this),
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: SearchChildAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: ScrollController(),
                    child: const SearchChildBody(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
