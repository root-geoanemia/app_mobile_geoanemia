import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoVideosBottom extends StatelessWidget {
  const InfoVideosBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoVideosController>(
      builder:
          (_) => Container(
            height: 100,
            decoration: BoxDecoration(
              color: MyColors.instance.orangeFF6900,
              image: DecorationImage(
                scale: 2,
                image: AssetImage(MyImages.instance.logoCerroVerdeNaranja),
              ),
            ),
          ),
    );
  }
}
