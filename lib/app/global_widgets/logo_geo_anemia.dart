import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../themes/my_images.dart';

class LogoGeoAnemia extends StatelessWidget {
  const LogoGeoAnemia({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      MyImages.instance.bloodLogo1,
      width: 300.0,
      height: 250.0,
    );
  }
}
