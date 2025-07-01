import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class DialogOneButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final bool hasX;
  final VoidCallback? onTap;
  final bool isOnlyTap;

  const DialogOneButton({
    super.key,
    this.title = "Error",
    this.subtitle = "Ocurrió un error. Intente nuevamente",
    this.buttonText = "Aceptar",
    this.hasX = true,
    this.onTap,
    this.isOnlyTap = false,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: MyMargins.instance.marginAll16,
        child: Center(
          child: Wrap(
            children: [
              Container(
                padding: MyMargins.instance.marginAll16,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(30.0)),
                ),
                child: Material(
                  color: Colors.white,
                  child: Column(
                    children: [
                      if (hasX)
                        GestureDetector(
                          onTap: (isOnlyTap) ? Get.back : onTap,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(
                                Icons.close,
                                size: 24.0,
                                color: MyColors.instance.redEA132D,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 50.0),
                      Text(
                        title,
                        style: MyStyles.instance.black_22W700,
                        textAlign: TextAlign.center,
                      ),
                      if (subtitle != '') const SizedBox(height: 5.0),
                      if (subtitle != '')
                        Padding(
                          padding:
                              MyMargins.instance.marginHorizontal25Vertical20,
                          child: Text(
                            subtitle,
                            style: MyStyles.instance.black_14W700,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 40.0),
                      ButtonWidget(
                        text: buttonText,
                        onTap: onTap!,
                        isRed: true,
                      ),
                      const SizedBox(height: 15.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
