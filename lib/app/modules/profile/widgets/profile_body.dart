import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ProfileBody extends StatelessWidget {
  const ProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical30,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(MyImages.instance.profileAnonymous),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(
                        width: 3,
                        color: MyColors.instance.redE11429,
                      ),
                      borderRadius: BorderRadius.circular(90),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                Row(
                  children: [
                    Text("Nombre:", style: MyStyles.instance.redE11429_18W700),
                    const SizedBox(width: 5),
                    Text("Rodrigo ", style: MyStyles.instance.black_16W500),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      "Apellidos:",
                      style: MyStyles.instance.redE11429_18W700,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Delgado Juarez",
                      style: MyStyles.instance.black_16W500,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text("Email:", style: MyStyles.instance.redE11429_18W700),
                    const SizedBox(width: 5),
                    Text(
                      "rodrigodelgado@yopmail.com",
                      style: MyStyles.instance.black_16W500,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      "Contraseña:",
                      style: MyStyles.instance.redE11429_18W700,
                    ),
                    const SizedBox(width: 5),
                    Text("********", style: MyStyles.instance.black_16W500),
                  ],
                ),
              ],
            ),
          ),
    );
  }
}
