// import 'package:get/get_rx/src/rx_types/rx_types.dart';
//
// import '../service/api_service.dart';
// import '../session/session_manager.dart';
//
// class DriverProfileController extends GetxController {
//   RxBool driverStatus = false.obs; // Local UI state
//   RxBool backendStatus = false.obs; // Status from API
//
//   @override
//   void onInit() {
//
//     loadSavedStatus(); // Load saved status on app start
//   }
//
//   void loadSavedStatus() {
//     bool? savedStatus = SessionManager.getDriverStatus(); // true=online, false=offline
//     if (savedStatus != null) {
//       driverStatus.value = savedStatus;
//       backendStatus.value = savedStatus;
//     }
//   }
//
//   Future<void> toggleDriverStatus({required String id}) async {
//     try {
//       // Call StartDuty API
//       final response = await ApiService.startDuty(id); // replace with your API call
//       backendStatus.value = response.startDuty; // true/false
//
//       driverStatus.value = backendStatus.value;
//       SessionManager.setDriverStatus(backendStatus.value); // persist locally
//     } catch (e) {
//       throw e;
//     }
//   }
// }
