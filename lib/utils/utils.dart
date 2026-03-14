import 'package:flutter/material.dart';

// Shared circle icon button widget
Widget circleIconButton({
  required IconData icon,
  required Color backgroundColor,
  required VoidCallback onPressed,
  String? tooltip,
}) {
  return Material(
    color: backgroundColor,
    shape: const CircleBorder(),
    elevation: 4,
    shadowColor: const Color.fromRGBO(0, 0, 0, 0.3),
    child: IconButton(
      icon: Icon(icon, color: Colors.white, size: 20),
      onPressed: onPressed,
      tooltip: tooltip,
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    ),
  );
}