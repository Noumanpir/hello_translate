import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../screens/SimplifiedHomeScreen.dart';

class PermissionController extends GetxController {
  // Reactive List of Permissions
  var permissions = <Map<String, dynamic>>[
    {
      'name': 'Microphone',
      'description': 'Allow access to record audio for voice translation.',
      'permission': Permission.microphone,
      'granted': false,
    },
    {
      'name': 'Camera',
      'description': 'Allow access to camera for text recognition and translation.',
      'permission': Permission.camera,
      'granted': false,
    },
    {
      'name': 'Photos/Media',
      'description': 'Allow access to photos and media for image-based translation.',
      'permission': Permission.photos,
      'granted': false,
    },
    {
      'name': 'Storage',
      'description': 'Allow access to storage for reading and writing translated files.',
      'permission': Permission.storage, // Note: Android 13+ handles this differently, keeping logic as is.
      'granted': false,
    },
    {
      'name': 'Bluetooth',
      'description': 'Allow access to Bluetooth for potential device connectivity.',
      'permission': Permission.bluetooth,
      'granted': false,
    },
  ].obs;

  // Computed property for "Continue" button
  bool get allPermissionsGranted => permissions.every((perm) => perm['granted'] == true);

  @override
  void onInit() {
    super.onInit();
    FirebaseAnalytics.instance.logScreenView(screenName: 'PermissionScreen');
    checkPermissions();
  }

  Future<void> checkPermissions() async {
    for (int i = 0; i < permissions.length; i++) {
      final status = await (permissions[i]['permission'] as Permission).status;
      permissions[i]['granted'] = status.isGranted;
    }
    permissions.refresh(); // Trigger UI update
  }

  Future<void> requestPermission(int index) async {
    try {
      final permMap = permissions[index];
      final status = await (permMap['permission'] as Permission).request();

      permissions[index]['granted'] = status.isGranted;
      permissions.refresh(); // Trigger UI update

      FirebaseAnalytics.instance.logEvent(
        name: 'permission_request',
        parameters: {'permission': permMap['name'], 'granted': status.isGranted},
      );
    } catch (e) {
      debugPrint('Permission request error for ${permissions[index]['name']}: $e');
    }
  }

  void continueToHome() {
    FirebaseAnalytics.instance.logEvent(name: 'permissions_continue');
    // Using Get.offAll to replace current route (PushReplacement)
    Get.offAll(() => const TranslateHomePage());
  }
}