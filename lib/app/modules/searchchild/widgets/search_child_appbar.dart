import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class SearchChildAppbar extends StatelessWidget {
  const SearchChildAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SearchChildController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Center(
              child: Text("Buscar", style: MyStyles.instance.redEA132D_20W700),
            ),
          ),
    );
  }
}
