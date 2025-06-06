import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class WelcomeBody extends StatelessWidget {
  const WelcomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WelcomeController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.3,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(MyImages.instance.hero2Position),
                        fit: BoxFit.fitHeight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                Text("Bienvenid@", style: MyStyles.instance.redEA132D_50W500),
                const SizedBox(height: 20),
                Text(
                  "El plan de lucha contra la anemia 2024-2025 este aplicativo nos ayudará con el monitoreo y seguimiento de pacientes con anemia, integrando mapas de calor para geolocalización de casos y un módulo de información educativa para invitados.",
                  style: MyStyles.instance.black_16W500,
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
          ),
    );
  }
}
