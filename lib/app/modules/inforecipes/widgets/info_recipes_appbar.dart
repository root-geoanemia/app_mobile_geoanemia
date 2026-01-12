import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoRecipesAppbar extends StatelessWidget {
  const InfoRecipesAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoRecipesController>(
      builder:
          (controller) => Container(
            height: 80,
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    "Infografías, Libros, Recetario",
                    style: MyStyles.instance.redEA132D_24W700,
                    maxLines: 2,
                  ),
                ),

                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: MyColors.instance.redEA132D,
                    ),
                    child: Icon(Icons.menu, size: 30),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
