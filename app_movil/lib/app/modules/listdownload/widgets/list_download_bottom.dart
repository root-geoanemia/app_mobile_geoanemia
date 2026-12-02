import 'package:flutter/material.dart';

import '../../../util/exports.dart';

class ListDownloadBottom extends StatelessWidget {
  const ListDownloadBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      MyImages.instance.logoCerroVerde,
      width: 200,
      height: 42,
    );
  }
}
