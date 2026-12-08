import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/main.dart';
import 'package:inventory_app/presentation/public/auth/header_widget.dart';

/// Shared layout and submit behavior for login and registration.
class AuthForm extends StatefulWidget {
  final String title;
  final List<Widget> Function(VoidCallback submit) fields;
  final String submitLabel;
  final Future<String?> Function() onSubmit;
  final String linkLabel;
  final String linkPath;

  const AuthForm({
    super.key,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.linkLabel,
    required this.linkPath,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    String? error;
    try {
      error = await widget.onSubmit();
    } catch (e) {
      debugPrint('Authentication failed: $e');
      error = 'No se pudo completar la operación.';
    }
    if (!mounted) return;

    if (error == null) {
      context.go('/products');
      return;
    }
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MainApp.of(context).isDark;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const HeaderWidget(),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      ...widget.fields(_submit),
                      FilledButton.icon(
                        onPressed: _loading ? null : _submit,
                        icon: _loading
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.login),
                        label: Text(widget.submitLabel),
                      ),
                      TextButton(
                        onPressed: () => context.go(widget.linkPath),
                        child: Text(widget.linkLabel),
                      ),
                      Center(
                        child: IconButton(
                          tooltip: 'Cambiar tema',
                          onPressed: MainApp.of(context).toggleTheme,
                          icon: Icon(
                            isDark ? Icons.light_mode : Icons.dark_mode,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
