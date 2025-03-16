import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class PreLoginBottom extends StatelessWidget {
  const PreLoginBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PreLoginController>(
      builder:
          (_) => Image.asset(
            MyImages.instance.imageAnemia,
            width: MediaQuery.of(context).size.height * 0.8,
            height: MediaQuery.of(context).size.height * 0.5,
          ),
    );
  }
}
