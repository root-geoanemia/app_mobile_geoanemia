import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../util/exports.dart';

/*class VideosHomeControlsOverlay extends StatelessWidget {
  final VideoPlayerController videoController;
  const VideosHomeControlsOverlay({required this.videoController, super.key});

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
                    videoController.value.isCompleted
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
                        : videoController.value.isPlaying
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
                  videoController.value.isPlaying
                      ? videoController.pause()
                      : videoController.play();
                  // Get.find<InfoVideosController>().update();
                },
              ),
              Align(
                alignment: Alignment.topRight,
                child: PopupMenuButton<double>(
                  initialValue: videoController.value.playbackSpeed,
                  tooltip: 'Playback speed',
                  onSelected: (double speed) {
                    videoController.setPlaybackSpeed(speed);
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
                      '${videoController.value.playbackSpeed}x',
                      style: MyStyles.instance.redEA132D_12W400,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}*/
class VideosHomeControlsOverlay extends StatefulWidget {
  final VideoPlayerController videoController;
  const VideosHomeControlsOverlay({super.key, required this.videoController});

  @override
  State<VideosHomeControlsOverlay> createState() =>
      _VideosHomeControlsOverlayState();
}

class _VideosHomeControlsOverlayState extends State<VideosHomeControlsOverlay> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: widget.videoController,
      builder: (context, value, child) {
        return Stack(
          children: <Widget>[
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 50),
              reverseDuration: const Duration(milliseconds: 200),
              child:
                  value.isCompleted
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
                      : value.isPlaying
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
                value.isPlaying
                    ? widget.videoController.pause()
                    : widget.videoController.play();
              },
            ),
            Align(
              alignment: Alignment.topRight,
              child: PopupMenuButton<double>(
                initialValue: value.playbackSpeed,
                tooltip: 'Playback speed',
                onSelected: (double speed) {
                  widget.videoController.setPlaybackSpeed(speed);
                },
                itemBuilder: (BuildContext context) {
                  return _examplePlaybackRates
                      .map(
                        (speed) => PopupMenuItem<double>(
                          value: speed,
                          child: Text(
                            '${speed}x',
                            style: MyStyles.instance.redEA132D_14W500,
                          ),
                        ),
                      )
                      .toList();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  child: Text(
                    '${value.playbackSpeed}x',
                    style: MyStyles.instance.redEA132D_12W400,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static const List<double> _examplePlaybackRates = <double>[
    0.25,
    0.5,
    1.0,
    1.5,
    2.0,
  ];
}
