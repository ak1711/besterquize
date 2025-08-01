import 'package:get/get.dart';
import 'alert_data_controller.dart';

class MainHomeController extends GetxController {
  final emergencyDataController = Get.put(AlertDataController());
  RxInt currentIndex = 0.obs;
  RxInt adminIndex = 0.obs;
  // late Timer timer;
  // startTimer() {
  //   timer = Timer.periodic(const Duration(seconds: 10), (timer) {
  //     emergencyDataController.getEmergencyData();
  //    // setState(() {});
  //   });
  // }
  onItemTap(int value) {
    currentIndex.value = value;
  }
  onItemTap1(int value) {
    adminIndex.value = value;
  }

  @override
  void onInit() {
    super.onInit();

  }
}
