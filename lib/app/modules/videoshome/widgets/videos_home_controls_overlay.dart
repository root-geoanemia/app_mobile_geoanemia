import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class VideosHomeControlsOverlay extends StatelessWidget {
  const VideosHomeControlsOverlay({super.key});

  static const List<double> _examplePlaybackRates = <double>[
    0.25,
    0.5,
    1.0,
    1.5,
    2.0,
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VideosHomeController>(
      builder:
          (controller) => Stack(
            children: <Widget>[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 50),
                reverseDuration: const Duration(milliseconds: 200),
                child:
                    controller
                            .videosHomeConnections
                            .controllerVideoPlayer
                            .value
                            .isCompleted
                        ? ColoredBox(
                          color: Colors.black26,
                          child: Center(
                            child: Icon(
                              Icons.restore,
                              color: MyColors.instance.redEA132D,
                              size: 40.0,
                              semanticLabel: 'Completed',
                            ),
                          ),
                        )
                        : controller
                            .videosHomeConnections
                            .controllerVideoPlayer
                            .value
                            .isPlaying
                        ? const SizedBox.shrink()
                        : ColoredBox(
                          color: Colors.black26,
                          child: Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              color: MyColors.instance.redEA132D,
                              size: 40.0,
                              semanticLabel: 'Play',
                            ),
                          ),
                        ),
              ),
              GestureDetector(
                onTap: () {
                  controller
                          .videosHomeConnections
                          .controllerVideoPlayer
                          .value
                          .isPlaying
                      ? controller.videosHomeConnections.controllerVideoPlayer
                          .pause()
                      : controller.videosHomeConnections.controllerVideoPlayer
                          .play();
                  // Get.find<InfoVideosController>().update();
                },
              ),
              Align(
                alignment: Alignment.topRight,
                child: PopupMenuButton<double>(
                  initialValue:
                      controller
                          .videosHomeConnections
                          .controllerVideoPlayer
                          .value
                          .playbackSpeed,
                  tooltip: 'Playback speed',
                  onSelected: (double speed) {
                    controller.videosHomeConnections.controllerVideoPlayer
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
                            style: MyStyles.instance.redEA132D_14W500,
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
                      '${controller.videosHomeConnections.controllerVideoPlayer.value.playbackSpeed}x',
                      style: MyStyles.instance.redEA132D_12W400,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
