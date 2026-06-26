import 'dart:async';
import 'dart:ui';

import 'package:flutter_background_service_platform_interface/flutter_background_service_platform_interface.dart';
import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../session/session_manager.dart';

@pragma('vm:entry-point')
void backgroundTask(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  bool isOnline = false;
  double lat = 0.0, lng = 0.0;

  final socket = IO.io(
    "https://corezap.smarttechbros.com",
    IO.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({"token": await SessionManager.getToken()})
        .enableReconnection()
        .build(),
  );

  socket.onConnect((_) {
    print("🟢 BG SOCKET CONNECTED");
  });

  service.on("goOnline").listen((event) {
    isOnline = true;
    socket.emit("user:online", {
      "vehicleType": event?["vehicleType"],
      "latitude": lat,
      "longitude": lng,
    });
  });

  service.on("goOffline").listen((_) {
    isOnline = false;
    socket.emit("user:offline");
  });

  Timer.periodic(const Duration(seconds: 5), (_) async {
    if (!isOnline || !socket.connected) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      lat = pos.latitude;
      lng = pos.longitude;

      socket.emit("driver:location:update", {
        "latitude": lat,
        "longitude": lng,
      });

      print("📍 BG LOCATION $lat , $lng");
    } catch (e) {
      print("❌ LOCATION ERROR $e");
    }
  });

  service.on("stopService").listen((_) {
    socket.dispose();
    service.stopSelf();
  });
}
