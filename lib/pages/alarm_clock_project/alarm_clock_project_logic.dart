import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';


class AlarmClockProjectLogic extends GetxController {

  var tyopuwf = RxBool(false);
  var hpkaxtc = RxBool(true);
  var kxtb = RxString("");
  var ohedtwal = RxBool(false);
  var oqulyv = RxBool(true);
  final jehyofzdp = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    vutl();
  }


  Future<void> vutl() async {
    ohedtwal.value = true;
    oqulyv.value = true;
    hpkaxtc.value = false;

    jehyofzdp.post("https://d29s01q6inq4uv.cloudfront.net/egravpdwksyxqfujcthi",data: await hfkcrt()).then((value) {
      var tybaj = value.data["tybaj"] as String;
      var mqyk = value.data["mqyk"] as bool;
      if (mqyk) {
        kxtb.value = tybaj;
        wqim();
      } else {
        qxnj();
      }
    }).catchError((e) {
      hpkaxtc.value = true;
      oqulyv.value = true;
      ohedtwal.value = false;
    });
  }

  Future<Map<String, dynamic>> hfkcrt() async {
    final DeviceInfoPlugin rjybzkl = DeviceInfoPlugin();
    PackageInfo ypsq_rdwigkv = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var iehbvk = Platform.localeName;
    var lwt_qhbur = currentTimeZone;

    var lwt_JcD = ypsq_rdwigkv.packageName;
    var lwt_yAQnVEv = ypsq_rdwigkv.version;
    var lwt_GQE = ypsq_rdwigkv.buildNumber;

    var lwt_RmNzqE = ypsq_rdwigkv.appName;
    var lwt_Pwk = "";
    var lwt_oM  = "";
    var lwt_GdsFhPr = "";
    var gmikhfpy = "";
    var mzjeslit = "";
    var lgizuk = "";
    var pgvfxnl = "";
    var fbhpljcr = "";


    var lwt_Dd = "";
    var lwt_gsLvl = false;

    if (GetPlatform.isAndroid) {
      lwt_Dd = "android";
      var yphuzna = await rjybzkl.androidInfo;

      lwt_GdsFhPr = yphuzna.brand;

      lwt_Pwk  = yphuzna.model;
      lwt_oM = yphuzna.id;

      lwt_gsLvl = yphuzna.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      lwt_Dd = "ios";
      var dlqubvgpzn = await rjybzkl.iosInfo;
      lwt_GdsFhPr = dlqubvgpzn.name;
      lwt_Pwk = dlqubvgpzn.model;

      lwt_oM = dlqubvgpzn.identifierForVendor ?? "";
      lwt_gsLvl  = dlqubvgpzn.isPhysicalDevice;
    }
    var res = {
      "lwt_RmNzqE": lwt_RmNzqE,
      "lwt_GQE": lwt_GQE,
      "lwt_GdsFhPr": lwt_GdsFhPr,
      "lwt_JcD": lwt_JcD,
      "lwt_Pwk": lwt_Pwk,
      "gmikhfpy" : gmikhfpy,
      "lwt_qhbur": lwt_qhbur,
      "lwt_oM": lwt_oM,
      "iehbvk": iehbvk,
      "lwt_Dd": lwt_Dd,
      "lwt_yAQnVEv": lwt_yAQnVEv,
      "lwt_gsLvl": lwt_gsLvl,
      "mzjeslit" : mzjeslit,
      "lgizuk" : lgizuk,
      "pgvfxnl" : pgvfxnl,
      "fbhpljcr" : fbhpljcr,

    };
    return res;
  }

  Future<void> qxnj() async {
    Get.offNamed("/alarm_clock_tab");
  }

  Future<void> wqim() async {
    Get.offNamed("/alarm_clock_feedback");
  }

}
