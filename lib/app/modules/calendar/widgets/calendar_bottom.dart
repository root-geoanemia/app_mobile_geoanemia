import 'package:flutter/material.dart';
import 'package:geo_anemia/app/themes/my_images.dart';

class CalendarBottom extends StatelessWidget {
  const CalendarBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      MyImages.instance.logoCerroVerdeNaranja,
      width: MediaQuery.of(context).size.width,
    );
  }
}
