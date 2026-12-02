import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class DetailVideoBottom extends StatelessWidget {
  const DetailVideoBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailVideoController>(
      builder:
          (_) => Container(
            height: 110,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: MyColors.instance.orangeFF6900,
              image: DecorationImage(image: AssetImage(MyImages.instance.logoCerroVerdeNaranjaNew),alignment: Alignment.topCenter)
            ),
          )
    );
  }
}
