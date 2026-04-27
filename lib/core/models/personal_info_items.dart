import 'package:flutter/material.dart';

class PersonalInfoItem {
  final String title;
  final String value;
  final bool isBio;
  final VoidCallback onTap;

  PersonalInfoItem({
    required this.title,
    required this.value,
    this.isBio = false,
    required this.onTap,
  });
}
