import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class MessageInfoLoading extends StatelessWidget {
  final RxDouble progress;

  const MessageInfoLoading({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        height: 210,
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
              "Borrando respuestas...",
              style: MyStyles.instance.redEA132D_18W700,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            /// Barra de progreso
            Obx(
              () => Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.value,
                      minHeight: 10,
                      backgroundColor: Colors.white,
                      valueColor: AlwaysStoppedAnimation(
                        MyColors.instance.redEA132D,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "${(progress.value * 100).toInt()}%",
                    style: MyStyles.instance.redEA132D_18W700,
                  ),
                ],
              ),
            ),

            const Spacer(),

            Text(
              "Por favor espera mientras se eliminan las respuestas.",
              style: MyStyles.instance.redEA132D_14W500,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
