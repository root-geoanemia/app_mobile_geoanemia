import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/detailvideo/widgets/detail_video_controls_overlay.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../util/exports.dart';

class DetailVideoBody extends StatelessWidget {
  const DetailVideoBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailVideoController>(
      builder:
          (controller) =>
              (controller.detailVideoConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : Container(
                    height: MediaQuery.sizeOf(context).height * 0.85,
                    padding: MyMargins.instance.marginHorizontal30Vertical25,
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 2,
                              color: MyColors.instance.redEA132D,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(20),
                              right: Radius.circular(20),
                            ),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: <Widget>[
                                  VideoPlayer(
                                    controller
                                        .detailVideoConnections
                                        .controllerVideo,
                                  ),
                                  DetailVideoControlsOverlay(
                                    videoController:
                                        controller
                                            .detailVideoConnections
                                            .controllerVideo,
                                  ),
                                  VideoProgressIndicator(
                                    controller
                                        .detailVideoConnections
                                        .controllerVideo,
                                    allowScrubbing: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          controller
                                  .detailVideoConnections
                                  .detailVideoModel
                                  .title ??
                              "",
                          style: MyStyles.instance.black_18W700,
                          textAlign: TextAlign.start,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          controller
                                  .detailVideoConnections
                                  .detailVideoModel
                                  .description ??
                              "",
                          style: MyStyles.instance.red8C5C5C_14W500,
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
    );
  }
}
