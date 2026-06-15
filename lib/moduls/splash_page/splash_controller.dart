import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cts_tms/app_routes.dart';
import 'package:cts_tms/utils/pref.dart';
import 'package:cts_tms/widgets/tost.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:pub_semver/pub_semver.dart';
import '../../environments .dart';
import '../../utils/tmsapi_method.dart';
import '../../utils/tmsapp_api.dart';
import '../../widgets/tms_button.dart';

RxBool isNetOn = false.obs;

class SplashScreenController extends GetxController {
  late VideoPlayerController controller;
  final player = AudioPlayer();

  @override
  void onInit() {
    versionCheckApi();
    player.play(AssetSource('audio/welcome_tms_app.mp3'));
    Connectivity().checkConnectivity().then((value) => noInterNetDialog(value));
    Connectivity().onConnectivityChanged.listen((event) {
      noInterNetDialog(event);
    });
    super.onInit();
  }


  void noInterNetDialog(List<ConnectivityResult> result) {
    bool isConnected = (result != ConnectivityResult.none);
    if (!isConnected) {
      TmsToast.msg("please check your internet");
      Get.defaultDialog(
        title: 'No Internet Connection',
        backgroundColor: Colors.white,
        middleText: 'Please check your internet connection and try again.',
        barrierDismissible: false,
        confirm: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
          ),
          child: const Text(
            'OK',
          ),
          onPressed: () {
            Connectivity().checkConnectivity().then((value) {
              if (value == ConnectivityResult.none) {
                isNetOn = false.obs;
              } else {
                Get.back();
                isNetOn = true.obs;
              }
            });
          }
        ),
      );
    } else {
      // isNetOn = true.obs;
    }
  }

  Future checkLogin() async {
    Future.delayed(
      const Duration(seconds: 3, milliseconds: 500),
      () {
        if (Pref().getIsLogin() == false) {
          Get.offAllNamed(AppRoutes.loginScreen);
        } else {
          Get.offAllNamed(AppRoutes.dashboardScreen);
        }
      },
    );
  }


  versionCheckApi() async {
    final response = await WebService.tmsGetRequest(ApiService.versionCheck);

    var data = jsonDecode(response.data);
    if (response.statusCode == 200) {
      if (data["data"] != null) {
        String serverVersion = data['data'][0]['codeDesc'];
        String currentVersion = AppEnvironments.version;

        try {
          Version apiVersion = Version.parse(serverVersion);
          Version appVersion = Version.parse(currentVersion);

          if (apiVersion > appVersion) {
            showDialog(
              context: Get.context!,
              barrierDismissible: false,

              builder: (BuildContext context) {
                return AlertDialog(
                  contentPadding: const EdgeInsets.all(20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),

                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Update Available",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Divider(),
                      const SizedBox(height: 10),
                      Text(
                        "A new version ($serverVersion) is available. Please update the app.",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      TmsButton(
                        onPressed: () async {
                          Pref().logout();
                          var url =
                              "https://play.google.com/store/apps/details?id=com.cygnux.scorpx";
                          await launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        text: "Update Now",
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            checkLogin();
          }
        } catch (e) {
          TmsToast.msg("Invalid version format");
        }
      } else {
        TmsToast.msg("Failed to check version");
      }
    } else {
      TmsToast.msg("Failed to check version");
    }
  }
}
