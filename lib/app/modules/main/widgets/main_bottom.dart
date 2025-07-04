import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class MainBottom extends StatelessWidget {
  const MainBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder:
          (_) => Image.asset(
            MyImages.instance.logoCerroVerde,
            width: 200,
            height: 42,
          ),
    );
  }
}
