// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../config/constants.dart';

// Widget loader() {
//   return Container(
//       height: Get.height / 2,
//       padding: const EdgeInsets.all(10),
//       child: Center(
//         child: CircularProgressIndicator(color: Constants.primaryColor),
//       ));
// }
import 'package:car_wash_technician/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import '../config/constants.dart';

Widget loader() {
  return Container(
    height: 24,
    width: 24,
    child: CircularProgressIndicator(
      color: AppColors.secondaryLight,
      //strokeWidth: 2.5,
    ),
  );
}
