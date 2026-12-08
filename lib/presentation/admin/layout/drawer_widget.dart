import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/router/router_admin.dart';
import 'package:inventory_app/main.dart';
import 'package:inventory_app/services/auth_service.dart';

class DrawerWidget extends StatelessWidget {
  const DrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    // Reading the theme here also rebuilds the switch when it changes.
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Drawer(
      child: Column(
        children: [
          FutureBuilder(
            future: AuthService.currentUser(),
            builder: (context, snapshot) {
              final text = TextStyle(color: scheme.onPrimaryContainer);
              return UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: scheme.primaryContainer),
                accountName: Text(snapshot.data?.name ?? '', style: text),
                accountEmail: Text(snapshot.data?.email ?? '', style: text),
                currentAccountPicture: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
              );
            },
          ),
          for (final route in routerConfigAdmin)
            ListTile(
              leading: Icon(route.icon),
              title: Text(route.label),
              selected: location == route.path,
              onTap: () {
                Navigator.pop(context);
                context.go(route.path);
              },
            ),
          const Spacer(),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Modo oscuro'),
            value: theme.brightness == Brightness.dark,
            onChanged: (_) => MainApp.of(context).toggleTheme(),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () async {
              await AuthService.logout();
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
    );
  }
}
