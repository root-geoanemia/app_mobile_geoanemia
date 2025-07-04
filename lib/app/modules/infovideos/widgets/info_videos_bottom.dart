import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoVideosBottom extends StatelessWidget {
  const InfoVideosBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoVideosController>(
      builder:
          (_) => Image.asset(
            MyImages.instance.logoCerroVerdeNaranja,
            width: MediaQuery.of(context).size.width,
          ),
    );
  }
}
