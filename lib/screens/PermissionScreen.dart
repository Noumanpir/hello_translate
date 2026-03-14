import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';

import '../controllers/permission_controller.dart';

class PermissionScreen extends StatelessWidget {
  const PermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject Controller
    final PermissionController controller = Get.put(PermissionController());
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A6EFF),
        elevation: 0.5,
        title: Text(
          'Permissions'.tr(),
          style: TextStyle(
            color: Colors.white,
            fontSize: screenWidth * 0.055,
            fontWeight: FontWeight.bold,
            fontFamily: 'NotoSans',
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'We need your permission to provide the best experience'.tr(),
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'NotoSans',
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),

              // Reactive List
              Expanded(
                child: Obx(() => ListView.builder(
                  itemCount: controller.permissions.length,
                  itemBuilder: (context, index) {
                    final perm = controller.permissions[index];
                    final isGranted = perm['granted'] as bool;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: Icon(
                          isGranted ? Icons.check_circle : Icons.circle_outlined,
                          color: isGranted ? const Color(0xFF0A6EFF) : Colors.grey,
                        ),
                        title: Text(
                          (perm['name'] as String).tr(),
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'NotoSans',
                          ),
                        ),
                        subtitle: Text(
                          (perm['description'] as String).tr(),
                          style: TextStyle(
                            fontSize: screenWidth * 0.04,
                            fontFamily: 'NotoSans',
                          ),
                        ),
                        trailing: ElevatedButton(
                          onPressed: isGranted
                              ? null
                              : () => controller.requestPermission(index),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A6EFF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            isGranted
                                ? 'Granted'.tr()
                                : 'Grant'.tr(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'NotoSans',
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                )),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Obx(() => ElevatedButton(
          onPressed: controller.allPermissionsGranted
              ? controller.continueToHome
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: controller.allPermissionsGranted
                ? const Color(0xFF0A6EFF)
                : Colors.grey,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            'Continue'.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              fontFamily: 'NotoSans',
            ),
          ),
        )),
      ),
    );
  }
}