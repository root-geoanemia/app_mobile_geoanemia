import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class SearchChildBody extends StatelessWidget {
  const SearchChildBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SearchChildController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  onFieldSubmitted: (value) {
                    controller.sendSearchText(value);
                  },
                  controller:
                      controller.searchChildConnections.searchChildController,
                  cursorColor: MyColors.instance.red8C5C5C,
                  style: MyStyles.instance.red8C5C5C_16W500,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: MyColors.instance.red8C5C5C,
                    ),
                    counterText: "",
                    contentPadding:
                        MyMargins.instance.marginHorizontal20Vertical15,
                    filled: true,
                    isDense: true,
                    fillColor: MyColors.instance.greyF5F2F2,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: MyColors.instance.white,
                        width: 1.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: MyColors.instance.white,
                        width: 1.0,
                      ),
                    ),
                    focusColor: MyColors.instance.greyD9D9D9,
                    hintText: "Buscar por nombre o Id",
                    hintStyle: MyStyles.instance.red8C5C5C_16W500,
                  ),
                ),
                const SizedBox(height: 20),
                Text("Resultados", style: MyStyles.instance.black_18W700),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(MyImages.instance.hero1),
                          fit: BoxFit.cover,
                        ),
                        border: Border.all(
                          width: 0,
                          color: MyColors.instance.black,
                        ),
                        borderRadius: BorderRadius.circular(90),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Niño: AB123",
                          style: MyStyles.instance.black_16W500,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Locación: 123 Main St",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Edad: 14 meses, 20 días",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(MyImages.instance.hero2),
                          fit: BoxFit.contain,
                        ),
                        border: Border.all(
                          width: 0,
                          color: MyColors.instance.black,
                        ),
                        borderRadius: BorderRadius.circular(90),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Niño: CD456",
                          style: MyStyles.instance.black_16W500,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Locación: 456 oAK aVE",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Edad: 22 meses, 10 días",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(MyImages.instance.imageAnemia),
                          fit: BoxFit.contain,
                        ),
                        border: Border.all(
                          width: 0,
                          color: MyColors.instance.black,
                        ),
                        borderRadius: BorderRadius.circular(90),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Niño: EF789",
                          style: MyStyles.instance.black_16W500,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Locación: 789 Pine Ln",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Edad: 18 meses, 5 días",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }
}
