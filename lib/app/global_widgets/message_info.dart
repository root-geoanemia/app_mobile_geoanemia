import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../util/exports.dart';

class MessageInfo extends StatelessWidget {
  final String? text;
  final String? button;
  final void Function() onTap;
  const MessageInfo({this.text, this.button, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: 200,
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
            Text(
              text ?? "",
              style: MyStyles.instance.redEA132D_18W700,
              textAlign: TextAlign.center,
              maxLines: 4,
            ),
            Spacer(),
            InkWell(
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
