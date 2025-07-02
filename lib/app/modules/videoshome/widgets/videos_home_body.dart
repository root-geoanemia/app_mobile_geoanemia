import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/videoshome/widgets/videos_home_controls_overlay.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../util/exports.dart';

class VideosHomeBody extends StatelessWidget {
  const VideosHomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VideosHomeController>(
      builder:
          (controller) =>
              (controller.videosHomeConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : Padding(
                    padding: MyMargins.instance.marginHorizontal25Vertical20,
                    child: GridView.builder(
                      itemCount:
                          controller.videosHomeConnections.listVideos.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 0.65,
                          ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      shrinkWrap: false,
                      controller:
                          controller.videosHomeConnections.scrollController,
                      itemBuilder: (context, index) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 100,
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
                                            .videosHomeConnections
                                            .controllersVideos[index],
                                      ),
                                      VideosHomeControlsOverlay(
                                        videoController:
                                            controller
                                                .videosHomeConnections
                                                .controllersVideos[index],
                                      ),
                                      VideoProgressIndicator(
                                        controller
                                            .videosHomeConnections
                                            .controllersVideos[index],
                                        allowScrubbing: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              controller
                                      .videosHomeConnections
                                      .listVideos[index]
                                      .title ??
                                  "",
                              style: MyStyles.instance.black_14W700,
                              textAlign: TextAlign.start,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Expanded(
                              child: Text(
                                controller
                                        .videosHomeConnections
                                        .listVideos[index]
                                        .description ??
                                    "",
                                style: MyStyles.instance.red8C5C5C_12W400,
                                textAlign: TextAlign.justify,
                                maxLines: 6,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
    );
  }
}
