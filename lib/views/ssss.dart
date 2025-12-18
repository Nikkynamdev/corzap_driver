// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
//
// import '../driver_controller.dart';
// import '../main.dart';
//
//
// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key});
//
//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }
//
// class _DashboardScreenState extends State<DashboardScreen> {
//
//   @override
//   void initState() {
//     super.initState();
//     _startTracking();
//   }
//
//   Future<void> _startTracking() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//
//     if (permission == LocationPermission.denied ||
//         permission == LocationPermission.deniedForever) {
//       permission = await Geolocator.requestPermission();
//     }
//
//     if (permission == LocationPermission.denied ||
//         permission == LocationPermission.deniedForever) {
//       Get.snackbar(
//         "Permission Required",
//         "Location permission is required",
//       );
//       return;
//     }
//
//     await initializeService();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Dashboard")),
//       body: const Center(
//         child: Text(
//           "Background location service running",
//           style: TextStyle(fontSize: 16),
//         ),
//       ),
//     );
//   }
// }
