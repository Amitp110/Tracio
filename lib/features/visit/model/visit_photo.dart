import 'package:flutter/material.dart';

class VisitPhoto {
  final String id;
  final String sourceLabel;
  final IconData icon;
  final String imagePath;

  const VisitPhoto({
    required this.id,
    required this.sourceLabel,
    required this.icon,
    required this.imagePath,
  });
}
