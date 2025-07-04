import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class DetailVideoBottom extends StatelessWidget {
  const DetailVideoBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailVideoController>(
      builder:
          (_) => Image.asset(
            MyImages.instance.logoCerroVerdeNaranja,
            width: MediaQuery.of(context).size.width,
          ),
    );
  }
}
