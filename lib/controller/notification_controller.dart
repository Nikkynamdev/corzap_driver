import 'dart:async';
import 'package:get/get.dart';
import '../service/api_service.dart';
import '../service/firebase_service.dart';
import '../service/notification_service.dart';

class NotificationController extends GetxController {
  final ApiService api = ApiService();
  final NotificationService noti = NotificationService();

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    _timer?.cancel(); // cancel timer when controller disposed
    super.onClose();
  }

  Future<void> initialize() async {
    await noti.init();
    await FirebaseService().initFirebase();
    startAutoFetch();
  }

  Future<void> fetchAndNotify() async {
    try {
      final data = await api.getMessageFromApi();
      if (data != null) {
        String title = data["title"] ?? "New Notification";
        String body = data["body"] ?? "You have a new message";
        noti.showLocal(title, body);
      }
    } catch (e) {
      print("⚠️ Error fetching notification: $e");
    }
  }

  void startAutoFetch() {
    // Run every 30 seconds
    _timer = Timer.periodic(Duration(seconds: 30), (_) async {
      await fetchAndNotify();
    });
  }
}
