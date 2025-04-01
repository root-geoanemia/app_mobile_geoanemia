import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class LoginBottom extends StatelessWidget {
  const LoginBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder:
          (_) => Image.asset(MyImages.instance.logoCerroVerde, height: 105),
    );
  }
}
