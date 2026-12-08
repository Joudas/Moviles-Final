import 'package:flutter/material.dart';

class RouterModel {
  final String name;
  final String path;
  final String label;
  final IconData icon;
  final WidgetBuilder screen;

  const RouterModel({
    required this.name,
    required this.path,
    required this.label,
    required this.icon,
    required this.screen,
  });
}
