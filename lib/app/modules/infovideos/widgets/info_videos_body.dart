import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/infovideos/widgets/info_videos_controls_overlay.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../util/exports.dart';

class InfoVideosBody extends StatelessWidget {
  const InfoVideosBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoVideosController>(
      builder:
          (controller) =>
              (controller.infoVideosConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.85,
                    //padding: MyMargins.instance.marginHorizontal25Vertical20,
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: ListView.builder(
                        //itemCount: controller.infoVideosConnections.allInformationModel.length,
                        itemCount: 4,
                        physics: const AlwaysScrollableScrollPhysics(),
                        shrinkWrap: false,
                        controller:
                            controller.infoVideosConnections.scrollController,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding:
                                MyMargins.instance.marginHorizontal30Vertical20,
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
                                                .infoVideosConnections
                                                .controllerVideoPlayer,
                                          ),
                                          InfoVideosControlsOverlay(),
                                          VideoProgressIndicator(
                                            controller
                                                .infoVideosConnections
                                                .controllerVideoPlayer,
                                            allowScrubbing: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "Descripción del video de anemia videos, notas, infografías y recetas, Descripcion del video de anemia videos, notas, infografías y recetas, Descripcion del video de anemia videos, notas, infografías y recetas",
                                  //controller.infoVideosConnections.allInformationModel[index].description!,
                                  style: MyStyles.instance.black_16W500,
                                  textAlign: TextAlign.justify,
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
    );
  }
}
