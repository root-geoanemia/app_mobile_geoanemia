import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class NotificationsBody extends StatelessWidget {
  const NotificationsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationsController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical20,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                (false)
                    ? Column(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.32,
                        ),
                        Center(
                          child: Text(
                            "¡No cuentas con ninguna notificación!",
                            style: MyStyles.instance.black_16W700,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    )
                    : ListView.builder(
                      itemCount: 20,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            controller.tapDetailNotification();
                          },
                          child: Padding(
                            padding:
                                MyMargins.instance.marginHorizontal0Vertical12,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  padding: MyMargins.instance.marginAll8,
                                  decoration: BoxDecoration(
                                    color: MyColors.instance.redF2E8E8,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Icon(
                                    Icons.cake_outlined,
                                    size: 24,
                                    color: MyColors.instance.black,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Sofia Carter cumplirá 5 años:",
                                      style: MyStyles.instance.black_14W500,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      "5 Enero",
                                      style: MyStyles.instance.red8C5C5C_14W500,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      "Próximo cumpleaños",
                                      style: MyStyles.instance.red8C5C5C_14W500,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              ],
            ),
          ),
    );
  }
}
