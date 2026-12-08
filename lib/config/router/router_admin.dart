import 'package:flutter/material.dart';
import 'package:inventory_app/config/router/router_model.dart';
import 'package:inventory_app/presentation/admin/product/product_screen.dart';

/// Screens that require a session. They also feed the drawer.
final routerConfigAdmin = <RouterModel>[
  RouterModel(
    name: 'products',
    path: '/products',
    label: 'Inventario',
    icon: Icons.inventory_2,
    screen: (context) => const ProductScreen(),
  ),
];
