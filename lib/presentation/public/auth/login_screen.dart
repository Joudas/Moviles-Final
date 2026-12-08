import 'package:flutter/material.dart';
import 'package:inventory_app/presentation/public/auth/auth_form.dart';
import 'package:inventory_app/presentation/public/auth/fields.dart';
import 'package:inventory_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Iniciar sesión',
      fields: (submit) => [
        emailField(_email),
        passwordField(_password, onSubmitted: submit),
      ],
      submitLabel: 'Entrar',
      onSubmit: () => AuthService.login(_email.text, _password.text),
      linkLabel: 'Crear una cuenta',
      linkPath: '/register',
    );
  }
}
