import 'package:flutter/material.dart';


import '../../../util/exports.dart';

class CalendarBottom extends StatelessWidget {
  const CalendarBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
            height: 110,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: MyColors.instance.orangeFF6900,
              image: DecorationImage(image: AssetImage(MyImages.instance.logoCerroVerdeNaranjaNew),alignment: Alignment.topCenter)
            ),
          );
  }
}
