import 'dart:async';
import 'dart:ui';

import 'package:corezap_driver/session/session_manager.dart';
import 'package:flutter_background_service_platform_interface/flutter_background_service_platform_interface.dart';
import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

@pragma('vm:entry-point')
void backgroundServiceStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final token = await SessionManager.getToken();
  final vehicleType = await SessionManager.getVehicleType();

  final socket = IO.io(
    "http://api.corezap.framekarts.com:1505",
    IO.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({"token": token})
        .enableReconnection()
        .setReconnectionAttempts(9999)
        .setReconnectionDelay(3000)
        .build(),
  );

  socket.onConnect((_) async {
    print("🟢 BACKGROUND SOCKET CONNECTED");

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    socket.emit('user:online', {
      "vehicleType": vehicleType,
      "latitude": pos.latitude,
      "longitude": pos.longitude,
    });
  });

  Timer.periodic(const Duration(seconds: 10), (timer) async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      socket.emit('driver:location:update', {
        "latitude": pos.latitude,
        "longitude": pos.longitude,
      });

      print("📍 BG LOCATION ${pos.latitude}, ${pos.longitude}");
    } catch (e) {
      print("❌ BG ERROR $e");
    }
  });

  service.on('stopService').listen((event) {
    socket.emit('user:offline');
    socket.disconnect();
    service.stopSelf();
  });
}
