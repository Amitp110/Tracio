import 'package:flutter/material.dart';

class BottomBarTab {
  final String title;
  final IconData icon;
  final Widget page;

  const BottomBarTab({
    required this.title,
    required this.icon,
    required this.page,
  });
}
