import 'package:flutter/material.dart';
import 'package:geo_anemia/app/global_widgets/loader.dart';



class DialogLoader extends StatelessWidget {
  final Color? color;
  const DialogLoader({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Loader(color: color),
    );
  }
}
