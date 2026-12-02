import 'package:flutter/material.dart';

import '../themes/my_images.dart';

class LogoGeoAnemia extends StatelessWidget {
  const LogoGeoAnemia({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(MyImages.instance.logoBloodPrincipalPng, width: 180);
  }
}
