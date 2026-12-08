import 'package:flutter/material.dart';
import 'package:inventory_app/presentation/admin/layout/drawer_widget.dart';

class Layout extends StatelessWidget {
  final String title;
  final Widget child;

  const Layout({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: const DrawerWidget(),
      body: child,
    );
  }
}
