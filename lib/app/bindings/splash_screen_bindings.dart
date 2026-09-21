import 'package:get/get.dart';

import '../controllers/splash_screen_controller.dart';

class SplashScreenBindings extends Bindings {
  @override
  void dependencies() {
    // Instantiate immediately so `onInit`/`onReady` run even if the view
    // does not access the controller before navigation logic runs.
    Get.put<SplashScreenController>(SplashScreenController());
  }
}
