import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class PreLoginBottom extends StatelessWidget {
  const PreLoginBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PreLoginController>(
      builder:
          (_) => Column(
            children: [
              Image.asset(
                MyImages.instance.groupHeros,
                height: MediaQuery.of(context).size.height * 0.25,
              ),
              Spacer(),
              Image.asset(MyImages.instance.logoCerroVerde, width: 200),
            ],
          ),
    );
  }
}
