import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoVideosControlsOverlay extends StatelessWidget {
  const InfoVideosControlsOverlay({super.key});

  static const List<double> _examplePlaybackRates = <double>[
    0.25,
    0.5,
    1.0,
    1.5,
    2.0,
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoVideosController>(
      builder:
          (controller) => Stack(
            children: <Widget>[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 50),
                reverseDuration: const Duration(milliseconds: 200),
                child:
                    controller
                            .infoVideosConnections
                            .controllerVideoPlayer
                            .value
                            .isCompleted
                        ? ColoredBox(
                          color: Colors.black26,
                          child: Center(
                            child: Icon(
                              Icons.restore,
                              color: MyColors.instance.redE11429,
                              size: 60.0,
                              semanticLabel: 'Completed',
                            ),
                          ),
                        )
                        : controller
                            .infoVideosConnections
                            .controllerVideoPlayer
                            .value
                            .isPlaying
                        ? const SizedBox.shrink()
                        : ColoredBox(
                          color: Colors.black26,
                          child: Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              color: MyColors.instance.redE11429,
                              size: 60.0,
                              semanticLabel: 'Play',
                            ),
                          ),
                        ),
              ),
              GestureDetector(
                onTap: () {
                  controller
                          .infoVideosConnections
                          .controllerVideoPlayer
                          .value
                          .isPlaying
                      ? controller.infoVideosConnections.controllerVideoPlayer
                          .pause()
                      : controller.infoVideosConnections.controllerVideoPlayer
                          .play();
                  // Get.find<InfoVideosController>().update();
                },
              ),
              Align(
                alignment: Alignment.topRight,
                child: PopupMenuButton<double>(
                  initialValue:
                      controller
                          .infoVideosConnections
                          .controllerVideoPlayer
                          .value
                          .playbackSpeed,
                  tooltip: 'Playback speed',
                  onSelected: (double speed) {
                    controller.infoVideosConnections.controllerVideoPlayer
                        .setPlaybackSpeed(speed);
                    //Get.find<InfoVideosController>().update();
                  },
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuItem<double>>[
                      for (final double speed in _examplePlaybackRates)
                        PopupMenuItem<double>(
                          value: speed,
                          child: Text(
                            '${speed}x',
                            style: MyStyles.instance.redE11429_16W500,
                          ),
                        ),
                    ];
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    child: Text(
                      '${controller.infoVideosConnections.controllerVideoPlayer.value.playbackSpeed}x',
                      style: MyStyles.instance.redE11429_14W500,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
