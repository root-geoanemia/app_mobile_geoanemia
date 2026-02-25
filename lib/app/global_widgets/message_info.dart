import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../util/exports.dart';

class MessageInfo extends StatelessWidget {
  final String? text;
  final String? button;
  final String? button2;
  final String? typeMessage;
  final bool? isButtonSvg;
  final void Function() onTap;
  final void Function()? onTap2;
  final String? messageOne;
  final String? messageTwo;
  const MessageInfo({
    this.text,
    this.button,
    this.button2,
    this.typeMessage,
    this.isButtonSvg,
    required this.onTap,
    this.onTap2,
    this.messageOne = "Sí, estoy seguro de cancelar la encuesta.",
    this.messageTwo = "No, deseo continuar con la encuesta.",
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: (typeMessage == "TwoOptions") ? 300 : 220,
        width: 330,
        padding: MyMargins.instance.marginHorizontal30Vertical20,
        decoration: BoxDecoration(
          color: MyColors.instance.redEA132D.withValues(alpha: 0.1),
          border: Border.all(width: 2, color: MyColors.instance.redEA132D),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            SizedBox(
              height: 110,
              child: SingleChildScrollView(
                child: Text(
                  text ?? "",
                  style: MyStyles.instance.redEA132D_18W700,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Spacer(),
            (typeMessage == "TwoOptions")
                ? (isButtonSvg ?? false)
                    ? Column(
                      children: [
                        InkWell(
                          onTap: onTap,
                          child: SvgPicture.asset(
                            button ?? MyImages.instance.buttonBack,
                            width: 160,
                            height: 50,
                          ),
                        ),
                        const SizedBox(height: 15),
                        InkWell(
                          onTap: onTap2,
                          child: SvgPicture.asset(
                            button2 ?? MyImages.instance.buttonBack,
                            width: 160,
                            height: 50,
                          ),
                        ),
                      ],
                    )
                    : Column(
                      children: [
                        ButtonWidget(
                          onTap: onTap,
                          text: messageOne,
                          isRed: true,
                          isTextStyle: true,
                          textStyle: MyStyles.instance.white_14W500,
                        ),
                        const SizedBox(height: 15),
                        ButtonWidget(
                          onTap:
                              onTap2 ??
                              () {
                                Get.back();
                              },
                          text: messageTwo,
                          isTextStyle: true,
                          textStyle: MyStyles.instance.redEA132D_14W500,
                        ),
                      ],
                    )
                : InkWell(
                  onTap: onTap,
                  child: SvgPicture.asset(
                    button ?? MyImages.instance.buttonBack,
                    width: 160,
                    height: 50,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
