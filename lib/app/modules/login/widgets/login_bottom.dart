import 'package:flutter/material.dart';

import '../../../util/exports.dart';

class LoginBottom extends StatelessWidget {
  const LoginBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      MyImages.instance.logoCerroVerde,
      width: 200,
      height: 42,
    );
  }
}
