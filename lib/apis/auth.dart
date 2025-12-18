import 'dart:io';

import 'package:corezap_driver/apis/urls.dart';
import 'package:corezap_driver/session/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

class Auth extends GetxController {
  var tempProfileImage = ''.obs;
  RxInt totalSells = 0.obs;
  RxInt todaySell = 0.obs;
  RxInt totalReplaces = 0.obs;
  RxInt pendingReplacements = 0.obs;
  RxBool loading = false.obs;

  // profile data
  RxString profileImage = ''.obs;
  RxString shopName = ''.obs;
  RxString email = ''.obs;
  RxString userAddress = ''.obs;
  RxString landmark = ''.obs;
  RxString pinCode = ''.obs;
  RxString district = ''.obs;
  RxString state = ''.obs;

  //===========
  RxString role = ''.obs;
  RxString phoneNumber = ''.obs;

  RxString userExistMessage = ''.obs;
  RxBool successotpverify = false.obs;
  RxString token = ''.obs;
  RxString userId = ''.obs;
  RxBool successotpsent = false.obs;

  // Rx<GetUserByIdModel?> userModel = Rx(GetUserByIdModel());
  RxString shopOwnerHomeImage = ''.obs;
  RxString name = ''.obs;
  RxString userType = ''.obs;
  RxInt currentIndex = 0.obs;

  // wallet params
  // new
  RxBool userExist = false.obs;
  RxBool sendOtpSuccessfully = false.obs;
  RxBool otpVerify = false.obs;
  RxBool otpLoading = true.obs;

  RxString otp = "".obs;

  // Text fields
  // var name = ''.obs;
  // var email = ''.obs;
  // var phoneNumber = ''.obs;
  var aadharNumber = ''.obs;
  var panNumber = ''.obs;

  // File paths (observables for images)
  var rcImagePath = ''.obs;
  var dlImagePath = ''.obs;
  var aadharFrontPath = ''.obs;
  var aadharBackPath = ''.obs;
  var panImagePath = ''.obs;
  var profileImagePath = ''.obs;
  var otpMessage = ''.obs;
  var otpError = ''.obs;
  var driverId = ''.obs;
  RxBool registerSuccess = false.obs;
  RxBool isLoggedIn = false.obs;
  RxBool checkRagister = false.obs;

  void changeIndex(int index) {
    currentIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus(); // Auto-check on app start
  }

  Future<void> checkLoginStatus() async {
    final savedToken = await SessionManager.getToken();

    if (savedToken != null && savedToken.isNotEmpty) {
      token.value = savedToken;
      isLoggedIn.value = true;
      print("Auto Login Success - Token Found");
    } else {
      isLoggedIn.value = false;
    }
  }

  Future<void> registerDriverApi({
    required String name,
    required String email,
    required String aadharNumber,
    required String panNumber,
    required String phoneNumber,
    required Map<String, File?> uploadedFiles,
  }) async {
    try {
      loading.value = true;
      print(
        "Running registerDriverApi - Name: $name, Email: $email, Aadhar: $aadharNumber, PAN: $panNumber, Phone: $phoneNumber",
      );
      print(
        "Files: ${uploadedFiles.length} total (non-null: ${uploadedFiles.values.where((f) => f != null).length})",
      );

      var uri = Uri.parse("${Urls.baseUrl}/driver/register");
      var request = http.MultipartRequest("POST", uri);

      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['aadharNumber'] = aadharNumber;
      request.fields['panNumber'] = panNumber;
      request.fields['phone'] = phoneNumber;

      // Attach files safely
      for (var entry in uploadedFiles.entries) {
        String key = entry.key;
        File? file = entry.value;
        if (file != null && await file.exists()) {
          print("Attaching file: $key - ${file.path}");
          request.files.add(await http.MultipartFile.fromPath(key, file.path));
        } else {
          print("Skipping null/missing file: $key");
        }
      }

      var response = await request.send();
      final respStr = await response.stream.bytesToString();
      print("Raw Response: Status=${response.statusCode}, Body=$respStr");

      if (response.statusCode == 200) {
        try {
          final jsonData = jsonDecode(respStr);
          print("Parsed JSON: $jsonData");

          if (jsonData['success'] == true || jsonData['status'] == 'success') {
            print(
              "Success: ${jsonData['message'] ?? 'Driver registered successfully'}",
            );
            registerSuccess.value = true;

            if (Get.context != null) {
              ScaffoldMessenger.of(Get.context!).showSnackBar(
                SnackBar(
                  content: Text(
                    jsonData['message'] ?? "Driver registered successfully!",
                  ),
                ),
              );
            } else {
              print("⚠ Snackbar skipped: context is null");
            }
          } else {
            final errorMsg = jsonData['message'] ?? 'Registration failed';
            print("Backend Error: $errorMsg");

            if (Get.context != null) {
              ScaffoldMessenger.of(
                Get.context!,
              ).showSnackBar(SnackBar(content: Text(errorMsg)));
            } else {
              print("⚠ Snackbar skipped: context is null");
            }
          }
        } catch (parseE) {
          print("JSON Parse Error: $parseE - Raw: $respStr");
          if (Get.context != null) {
            ScaffoldMessenger.of(Get.context!).showSnackBar(
              const SnackBar(
                content: Text("Invalid server response. Check data."),
              ),
            );
          }
        }
      } else {
        try {
          final jsonData = jsonDecode(respStr);
          final errorMsg =
              jsonData['message'] ?? 'Server error: ${response.statusCode}';
          if (Get.context != null) {
            ScaffoldMessenger.of(
              Get.context!,
            ).showSnackBar(SnackBar(content: Text(errorMsg)));
          }
        } catch (_) {
          if (Get.context != null) {
            ScaffoldMessenger.of(Get.context!).showSnackBar(
              SnackBar(content: Text("Server error ${response.statusCode}")),
            );
          }
        }
      }
    } catch (e) {
      print("API Exception: $e");
      if (Get.context != null) {
        ScaffoldMessenger.of(
          Get.context!,
        ).showSnackBar(SnackBar(content: Text("Network/Upload error: $e")));
      }
    } finally {
      loading.value = false;
    }
  }

  // ... (rest unchanged)

  Future<void> userExistApi(String number) async {
    try {
      loading.value = true;
      print("Running checkUserExistApi");
      print("Phone Number: $number");

      phoneNumber.value = number;

      final response = await http.get(
        Uri.parse("${Urls.baseUrl}/isUserExist?phone=$number"),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("Response Datauser : $jsonData");

        userExist.value = jsonData['success'];
        print(userExist.value);
        // userExistMessage.value = jsonData['message'] ?? '';
      } else {
        print(" API Error - Status Code: ${response.statusCode}");
        print("Response Body: ${response.body}");
        userExist.value = false;
        userExistMessage.value =
            "Something went wrong! (${response.statusCode})";
      }
    } catch (e) {
      print(" Exception in userExistApi: $e");
      userExist.value = false;
      userExistMessage.value = "An error occurred. Please try again.";
    } finally {
      loading.value = false;
    }
  }

  Future<void> sendOtpApi(String phone) async {
    try {
      loading.value = true;

      phoneNumber.value = phone; // ✅ Always set before API call
      print("Running sendOtpApi");
      print("Phone Number: $phone");

      final response = await http.post(
        Uri.parse("${Urls.baseUrl}/driver/registerLogin"),
        body: {"phone": phone},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("Response Data: $jsonData");

        sendOtpSuccessfully.value = jsonData['success'] ?? false;
        userExistMessage.value = jsonData['message'] ?? "Unknown response";

      } else {
        sendOtpSuccessfully.value = false;
        userExistMessage.value =
        "Server error (${response.statusCode})";
      }
    } catch (e) {
      sendOtpSuccessfully.value = false;
      userExistMessage.value =
      "Network error. Please try again.";
      print("Exception in sendOtpApi: $e");
    } finally {
      loading.value = false;
    }
  }


  Future<void> verifyOtpApi({required String otp}) async {
    try {
      loading.value = true;
print("numberrrrrrrrrrr${phoneNumber.value}");
      print("numberrrrrrrrrrr${SessionManager.getFcmToken().toString()}");
      final response = await http.post(
        Uri.parse("${Urls.baseUrl}/driver/verifyOtp"),
        body: {
          "phone": phoneNumber.value,
          "otp": otp,
          "fcmToken": SessionManager.getFcmToken().toString(),
          "deviceId": "sybccifrfiug931pj",
        },
      );

      final data = jsonDecode(response.body);

      print("OTP verify response: $data");

      // ✅ SUCCESS CASE
      if (response.statusCode == 200 && data['success'] == true) {
        otpVerify.value = true;

        otpMessage.value = data['message'] ?? "OTP verified";

        final driver = data['driver']; // 👈 SAFE

        if (driver != null) {
          driverId.value = driver['id']?.toString() ?? "";
          checkRagister.value = driver['isProfileCompleted'] ?? false;
        }

        if (data['token'] != null) {
          SessionManager.saveSession(
            token: data['token'].toString(),
            driverId: driverId.value,
          );
        }

        print("✅ OTP Verified Successfully");
      }
      // ❌ FAILURE CASE
      else {
        otpVerify.value = false;

        otpMessage.value =
            data['error'] ?? data['message'] ?? "OTP verification failed";

        print("❌ OTP verification failed: ${otpMessage.value}");
      }
    } catch (e) {
      otpVerify.value = false;
      otpMessage.value = "Something went wrong. Please try again.";
      print("⚠️ Exception in verifyOtpApi: $e");
    } finally {
      loading.value = false;
    }
  }
}
