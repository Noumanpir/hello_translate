// import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
//
// class UpgradeProScreen extends StatelessWidget {
//   const UpgradeProScreen({super.key});
//
//   Widget _buildPlanCard(BuildContext context, {required String title, required String price, required String description, required List<String> features, required Color textColor, required Color secondaryTextColor}) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontFamily: 'Inter',
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: textColor,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               price,
//               style: TextStyle(
//                 fontFamily: 'Inter',
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: textColor,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               description,
//               style: TextStyle(
//                 fontFamily: 'Inter',
//                 fontSize: 16,
//                 color: secondaryTextColor,
//                 height: 1.5,
//               ),
//             ),
//             const SizedBox(height: 12),
//             ...features.map((feature) => Padding(
//               padding: const EdgeInsets.symmetric(vertical: 4.0),
//               child: Row(
//                 children: [
//                   Icon(Icons.check, color: textColor, size: 20),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       feature,
//                       style: TextStyle(
//                         fontFamily: 'Inter',
//                         fontSize: 16,
//                         color: textColor,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )),
//             const SizedBox(height: 12),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text(context.tr('Coming Soon: $title') ?? 'Plan selected: $title')),
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2196F3),
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 ),
//                 child: Text(
//                   context.tr('Select') ?? 'Select',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
//     final textColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[700]!;
//     final secondaryTextColor = isDarkTheme ? const Color(0xFFA9A9A9) : Colors.grey[500]!;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           context.tr('Upgrade to PRO') ?? 'Upgrade to PRO',
//           style: const TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 20,
//             color: Colors.white,
//             fontFamily: 'Inter',
//           ),
//         ),
//         backgroundColor: const Color(0xFF2196F3),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               context.tr('Choose Your Plan') ?? 'Choose Your Plan',
//               style: TextStyle(
//                 fontFamily: 'Inter',
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: textColor,
//               ),
//             ),
//             const SizedBox(height: 16),
//             _buildPlanCard(
//               context,
//               title: context.tr('7-Day Trial') ?? '7-Day Trial',
//               price: context.tr('Free for 7 days') ?? 'Free for 7 days',
//               description: context.tr('Try all PRO features for free') ?? 'Try all PRO features for free',
//               features: [
//                 context.tr('Unlimited translations') ?? 'Unlimited translations',
//                 context.tr('Offline mode access') ?? 'Offline mode access',
//                 context.tr('Ad-free experience') ?? 'Ad-free experience',
//                 context.tr('Priority support') ?? 'Priority support',
//               ],
//               textColor: textColor,
//               secondaryTextColor: secondaryTextColor,
//             ),
//             _buildPlanCard(
//               context,
//               title: context.tr('Monthly Plan') ?? 'Monthly Plan',
//               price: context.tr('\$9.99/month') ?? '\$9.99/month',
//               description: context.tr('Full access with flexible billing') ?? 'Full access with flexible billing',
//               features: [
//                 context.tr('Unlimited translations') ?? 'Unlimited translations',
//                 context.tr('Offline mode access') ?? 'Offline mode access',
//                 context.tr('Ad-free experience') ?? 'Ad-free experience',
//                 context.tr('Priority support') ?? 'Priority support',
//               ],
//               textColor: textColor,
//               secondaryTextColor: secondaryTextColor,
//             ),
//             _buildPlanCard(
//               context,
//               title: context.tr('Yearly Plan') ?? 'Yearly Plan',
//               price: context.tr('\$99.99/year') ?? '\$99.99/year',
//               description: context.tr('Save 20% with annual billing') ?? 'Save 20% with annual billing',
//               features: [
//                 context.tr('Unlimited translations') ?? 'Unlimited translations',
//                 context.tr('Offline mode access') ?? 'Offline mode access',
//                 context.tr('Ad-free experience') ?? 'Ad-free experience',
//                 context.tr('Priority support') ?? 'Priority support',
//                 context.tr('Exclusive updates') ?? 'Exclusive updates',
//               ],
//               textColor: textColor,
//               secondaryTextColor: secondaryTextColor,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }