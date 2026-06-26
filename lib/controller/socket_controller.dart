import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui';

import 'package:corezap_driver/apis/driver_detail_apis.dart';
import 'package:corezap_driver/controller/ride_data_controller.dart';
import 'package:corezap_driver/controller/storage_key.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../session/session_manager.dart';


import 'dart:async';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

import '../session/session_manager.dart';
import 'ride_data_controller.dart';

// class SocketController extends GetxController {
//   late IO.Socket socket;
//   final DashBoardApis dashBoardApis = Get.find<DashBoardApis>();
//   final GetStorage box = GetStorage();
//   RxDouble currentLatitude = 0.0.obs;
//   RxDouble currentLongitude = 0.0.obs;
//   RxBool isDriverOnline = false.obs;
//
//   Rxn<Map<String, dynamic>> newRideData = Rxn<Map<String, dynamic>>();
//   Timer? _locationTimer;
//
//   @override
//   void onInit() {
//     super.onInit();
//     connectSocket();
//     startBackgroundService(); // Start background location service
//   }
//
//   void connectSocket() {
//     socket = IO.io(
//       "https://corezap.smarttechbros.com",
//       IO.OptionBuilder()
//           .setTransports(['websocket', 'polling'])
//           .setAuth({"token": SessionManager.getToken()})
//           .enableReconnection()
//           .setReconnectionAttempts(9999)
//           .setReconnectionDelay(3000)
//           .build(),
//     );
//
//     socket.onConnect((_) {
//       print("🟢 SOCKET CONNECTED");
//       if (isDriverOnline.value) goOnline();
//       if (isDriverOnline.value) {
//         goOnline(); // 🔥 restore state
//       }
//     });
//
//     socket.onAny((event, data) {
//       print("📩 SERVER EVENT → $event  DATA → $data");
//     });
//
//     socket.on("ride:newRide", (data) {
//       print("ride:newRide socket on $data");
//       final rideCtrl = Get.find<RideDataController>();
//       rideCtrl.setRideData(Map<String, dynamic>.from(data));
//     });
//
//     socket.on('user:online', (data) {
//       print("📩 SERVER ONLINE RESPONSE → $data");
//     });
//
//     socket.onDisconnect((_) {
//       print("🔴 SOCKET DISCONNECTED");
//       isDriverOnline.value = false;
//       _stopSendingLocation();
//     });
//   }
//
//   void updateDriverLocation(double lat, double lng) async {
//     currentLatitude.value = lat;
//     currentLongitude.value = lng;
//
//     if (isDriverOnline.value && socket.connected) {
//       _sendLocationToServer(lat, lng);
//     }
//   }
//
//   void goOnline() {
//     if (!socket.connected || isDriverOnline.value) return;
//
//     isDriverOnline.value = true;
//
//     // 🔹 SAVE STATE
//     box.write(StorageKeys.driverOnline, true);
//
//     socket.emit('user:online', {
//       "latitude": currentLatitude.value,
//       "longitude": currentLongitude.value,
//       "vehicleType": dashBoardApis.vehicleId.value,
//     });
//
//     // 🔹 Notify background service
//     FlutterBackgroundService().invoke("goOnline", {
//       "vehicleType": dashBoardApis.vehicleId.value,
//     });
//
//     _startSendingLocation();
//   }
//
//   void goOffline() {
//     if (!isDriverOnline.value) return;
//
//     isDriverOnline.value = false;
//
//     // 🔹 SAVE STATE
//     box.write(StorageKeys.driverOnline, false);
//
//     socket.emit('user:offline', {});
//
//     // 🔹 Notify background service
//     FlutterBackgroundService().invoke("goOffline");
//
//     _stopSendingLocation();
//   }
//
//   void _startSendingLocation() {
//     _locationTimer?.cancel();
//     _locationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
//       if (isDriverOnline.value && socket.connected) {
//         _sendLocationToServer(currentLatitude.value, currentLongitude.value);
//       }
//     });
//   }
//
//   void _stopSendingLocation() {
//     _locationTimer?.cancel();
//   }
//
//   void _sendLocationToServer(double lat, double lng) {
//     socket.emit('driver:location:update', {"latitude": lat, "longitude": lng});
//   }
//
//   /// ---------------- Background Service ----------------
//   void startBackgroundService() async {
//     final service = FlutterBackgroundService();
//     if (await service.isRunning()) return;
//
//     await service.configure(
//       androidConfiguration: AndroidConfiguration(
//         onStart: backgroundTask,
//         autoStart: true,
//         isForegroundMode: true,
//         notificationChannelId: 'driver_location',
//         initialNotificationTitle: 'Driver Online',
//         initialNotificationContent: 'Sending location',
//         foregroundServiceNotificationId: 777,
//       ),
//       iosConfiguration: IosConfiguration(
//         onForeground: (_) {},
//         onBackground: (_) async => true,
//       ),
//     );
//
//     service.startService();
//   }
//
//   @pragma('vm:entry-point')
//   void backgroundTask(ServiceInstance service) async {
//     DartPluginRegistrant.ensureInitialized();
//
//     bool isOnline = false;
//
//     final socket = IO.io(
//       "http://api.corezap.framekarts.com:1505",
//       IO.OptionBuilder()
//           .setTransports(['websocket'])
//           .enableReconnection()
//           .setReconnectionAttempts(9999)
//           .setReconnectionDelay(3000)
//           .build(),
//     );
//
//     socket.onConnect((_) {
//       print("🟢 BG SOCKET CONNECTED");
//       if (isDriverOnline.value) {
//         goOnline(); // 🔥 restore state
//       }
//     });
//
//     service.on("goOnline").listen((event) {
//       isOnline = true;
//       socket.emit("user:online", {"vehicleType": event?['vehicleType']});
//     });
//
//     service.on("goOffline").listen((_) {
//       isOnline = false;
//       socket.emit("user:offline");
//     });
//
//     Timer.periodic(const Duration(seconds: 5), (_) async {
//       if (!isOnline || !socket.connected) return;
//
//       try {
//         final pos = await Geolocator.getCurrentPosition(
//           desiredAccuracy: LocationAccuracy.high,
//         );
//
//         socket.emit("driver:location:update", {
//           "latitude": pos.latitude,
//           "longitude": pos.longitude,
//         });
//
//         developer.log("📍 BG LOCATION ${pos.latitude}, ${pos.longitude}");
//       } catch (e) {
//         print("❌ BG ERROR $e");
//       }
//     });
//   }
//
//   @override
//   void onClose() {
//     _locationTimer?.cancel();
//     socket.dispose();
//     super.onClose();
//   }
// }
import 'dart:async';
import 'dart:developer' as developer;
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:get_storage/get_storage.dart';

import '../session/session_manager.dart';
import 'ride_data_controller.dart';

class SocketController extends GetxController {
  late IO.Socket socket;
  final GetStorage box = GetStorage();

  RxDouble currentLatitude = 0.0.obs;
  RxDouble currentLongitude = 0.0.obs;
  RxBool isDriverOnline = false.obs;

  Rxn<Map<String, dynamic>> newRideData = Rxn<Map<String, dynamic>>();
  Timer? _locationTimer;

  @override
  void onInit() {
    super.onInit();
    connectSocket();
    startBackgroundService();
  }
  void connectSocket() async {
    socket = IO.io(
      "https://corezap.smarttechbros.com",
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setAuth({"token": SessionManager.getToken()})
          .enableReconnection()
          .setReconnectionAttempts(9999)
          .setReconnectionDelay(3000)
          .build(),
    );

    socket.onConnect((_) async {
      print("🟢 SOCKET CONNECTED");

      bool wasOnline = await SessionManager.getDriverStatus();

      if (wasOnline && !isDriverOnline.value) {
        print("🔄 RESTORING ONLINE STATUS");

        isDriverOnline.value = true;

        socket.emit('user:online', {
          "latitude": currentLatitude.value,
          "longitude": currentLongitude.value,
          "vehicleType": SessionManager.getVehicleType() ?? "unknown",
        });

        _startSendingLocation();
      }
    });


    socket.onDisconnect((_) {
      print("🔴 ssssssssssssssSOCKET DISCONNECTED");
      // Keep isDriverOnline state - don't reset it
      // This preserves the driver's intent to stay online
      _stopSendingLocation();
    });

    // Listen for ride events
    socket.on("ride:newRide", (data) {
      print("ride:newRide socket on $data");
      final rideCtrl = Get.find<RideDataController>();
      rideCtrl.setRideData(Map<String, dynamic>.from(data));
    });

    socket.onAny((event, data) {
      print("📩 SERVER EVENT → $event  DATA → $data");
    });
  }

  void goOnline() {
    if (!socket.connected) {
      print("⚠️ Cannot go online - socket not connected");
      return;
    }

    if (isDriverOnline.value) {
      print("⚠️ Already online");
      return;
    }

    isDriverOnline.value = true;
    SessionManager.setDriverStatus(true);

    socket.emit('user:online', {
      "latitude": currentLatitude.value,
      "longitude": currentLongitude.value,
      "vehicleType": SessionManager.getVehicleType() ?? "unknown",
    });

    FlutterBackgroundService().invoke("goOnline", {
      "vehicleType": SessionManager.getVehicleType() ?? "unknown",
    });

    _startSendingLocation();
    print("✅ Driver is now ONLINE");
  }

  void goOffline() {
    if (!isDriverOnline.value) return;

    isDriverOnline.value = false;
    SessionManager.setDriverStatus(false);

    socket.emit('user:offline', {});
    FlutterBackgroundService().invoke("goOffline");

    _stopSendingLocation();
  }

  void _startSendingLocation() {
    _locationTimer?.cancel();
    _locationTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (isDriverOnline.value && socket.connected) {
        sendLocationToServer(currentLatitude.value, currentLongitude.value);
      }
    });
  }

  void _stopSendingLocation() {
    _locationTimer?.cancel();
  }

  void sendLocationToServer(double lat, double lng) {
    // socket.emit('user:online', {
    //   "latitude": currentLatitude.value,
    //   "longitude": currentLongitude.value,
    //   "vehicleType": SessionManager.getVehicleType() ?? "unknown",
    // });
    socket.emit('driver:location:update', {"latitude": lat, "longitude": lng});
  }

  /// ---------------- Background Service ----------------
  void startBackgroundService() async {
    final service = FlutterBackgroundService();
    if (await service.isRunning()) return;

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: backgroundTask,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: 'driver_location',
        initialNotificationTitle: 'Driver Online',
        initialNotificationContent: 'Sending location',
        foregroundServiceNotificationId: 777,
      ),
      iosConfiguration: IosConfiguration(
        onForeground: (_) {},
        onBackground: (_) async => true,
      ),
    );

    service.startService();
  }

  @pragma('vm:entry-point')
  void backgroundTask(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    bool isOnline = false;

    final bgSocket = IO.io(
      "https://corezap.smarttechbros.com",
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableReconnection()
          .setReconnectionAttempts(9999)
          .setReconnectionDelay(3000)
          .build(),
    );

    bgSocket.onConnect((_) async {
      print("🟢 BG SOCKET CONNECTED");

      bool wasOnline = await SessionManager.getDriverStatus();
      if (wasOnline) {
        isOnline = true;
        bgSocket.emit('user:online', { "latitude": currentLatitude.value,
          "longitude": currentLongitude.value,
          "vehicleType": SessionManager.getVehicleType() ?? "unknown",
        });
      }
    });

    service.on("goOnline").listen((event) {
      isOnline = true;
      bgSocket.emit("user:online", {"latitude": currentLatitude.value,
        "longitude": currentLongitude.value,"vehicleType": SessionManager.getVehicleType().toString()});
    });

    service.on("goOffline").listen((_) {
      isOnline = false;
      bgSocket.emit("user:offline");
    });

    Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!isOnline || !bgSocket.connected) return;

      try {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        bgSocket.emit("driver:location:update", {
          "latitude": pos.latitude,
          "longitude": pos.longitude,
        });

        developer.log("📍 BG LOCATION ${pos.latitude}, ${pos.longitude}");
      } catch (e) {
        print("❌ BG ERROR $e");
      }
    });
  }

  // @override
  // void onClose() {
  //   _locationTimer?.cancel();
  //  // socket.dispose();
  //   super.onClose();
  // }
}
