// import 'dart:async';
// import 'dart:developer';
// import 'dart:ui';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
// import '../session/session_manager.dart';
// import 'location_controller.dart';
//
// @pragma('vm:entry-point')
// void backgroundSocketEntry(ServiceInstance service) async {
//   DartPluginRegistrant.ensureInitialized();
//
//   final LocationController locationCtrl = Get.find<LocationController>();
//   bool isOnline = false;
//
//   final socket = IO.io(
//     "https://corezap.smarttechbros.com/",
//     IO.OptionBuilder()
//         .setTransports(['websocket','polling'])
//         .enableReconnection()
//         .setReconnectionAttempts(9999)
//         .setReconnectionDelay(3000)
//         .build(),
//   );
//
//   socket.onConnect((_) async {
//     log("🟢 BG SOCKET CONNECTED");
// print("user onlineeeeeeeeee");
//     final wasOnline = await SessionManager.getDriverStatus();
//     if (wasOnline) {
//       isOnline = true;
//       socket.emit("user:online", {
//         "latitude": locationCtrl.latitude.value,
//         "longitude": locationCtrl.longitude.value,
//         "vehicleType": SessionManager.getVehicleType(),
//       });
//     }
//   });
//
//   socket.onDisconnect((_) => log("🔴 BG SOCKET DISCONNECTED"));
//
//   socket.onAny((event, data) => print("📩 SOCKET EVENT → $event  DATA → $data"));
//
//   socket.on("ride:newRide", (data) {
//     log("🚕 NEW RIDE BG: $data");
//     service.invoke("newRide", {"ride": data});
//   });
//
//   /// UI → BG
//   service.on("goOnline").listen((_) {
//     print("onlineeeeeeeeeeee");
//     isOnline = true;
//     socket.emit("user:online", {
//       "latitude": locationCtrl.latitude.value,
//       "longitude": locationCtrl.longitude.value,
//       "vehicleType": SessionManager.getVehicleType(),
//     });
//   });
//
//   service.on("goOffline").listen((_) {
//     isOnline = false;
//     socket.emit("user:offline");
//   });
//
//   /// LOCATION LOOP
//   double? lastLat, lastLng;
//   Timer.periodic(const Duration(seconds: 5), (_) async {
//     if (!isOnline || !socket.connected) return;
//
//     try {
//       final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
//
//       if (pos.latitude != lastLat || pos.longitude != lastLng) {
//         lastLat = pos.latitude;
//         lastLng = pos.longitude;
//
//         socket.emit("driver:location:update", {
//           "latitude": pos.latitude,
//           "longitude": pos.longitude,
//         });
//       }
//     } catch (e) {
//       log("❌ LOCATION ERROR $e");
//     }
//   });
// }
//
