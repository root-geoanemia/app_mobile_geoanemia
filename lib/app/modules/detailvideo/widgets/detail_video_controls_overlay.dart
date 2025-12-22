import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/detailvideo/widgets/detail_video_fullscreen.dart';
import 'package:get/get.dart';

import 'package:video_player/video_player.dart';

import '../../../util/exports.dart';

class DetailVideoControlsOverlay extends StatefulWidget {
  final VideoPlayerController videoController;
  const DetailVideoControlsOverlay({super.key, required this.videoController});

  @override
  State<DetailVideoControlsOverlay> createState() =>
      _VideosHomeControlsOverlayState();
}

class _VideosHomeControlsOverlayState
    extends State<DetailVideoControlsOverlay> {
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
            /*Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 8),
                child: IconButton(
                  icon: const Icon(
                    Icons.fullscreen,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: () {
                    Get.to(
                      () => VideoFullScreenPage(
                        videoController: widget.videoController,
                      ),
                    );
                  },
                ),
              ),
            ),*/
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
