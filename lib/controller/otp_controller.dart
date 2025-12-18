import 'dart:async';
import 'package:get/get.dart';
import 'package:corezap_driver/apis/auth.dart';

class OtpController extends GetxController {
  final Auth authController = Get.find<Auth>();

  RxInt secondsRemaining = 59.obs;
  Timer? _timer;

  /// 🔹 Start countdown only
  void startTimer() {
    secondsRemaining.value = 59;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value > 0) {
        secondsRemaining.value--;
      } else {
        timer.cancel();
      }
    });
  }

  /// 🔹 Initial OTP send (called from login screen)
  Future<void> sendOtp(String phone) async {
    if (authController.loading.value) return;

    await authController.sendOtpApi(phone);

    if (authController.sendOtpSuccessfully.value) {
      startTimer();
    }
  }

  /// 🔹 Resend OTP
  Future<void> resendOtp(String phone) async {
    if (secondsRemaining.value > 0) return;
    if (authController.loading.value) return;

    await authController.sendOtpApi(phone);

    if (authController.sendOtpSuccessfully.value) {
      startTimer();
      print("OTP Resent Successfully");
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
