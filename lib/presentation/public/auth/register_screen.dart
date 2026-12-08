import 'package:flutter/material.dart';
import 'package:inventory_app/presentation/public/auth/auth_form.dart';
import 'package:inventory_app/presentation/public/auth/fields.dart';
import 'package:inventory_app/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Crear cuenta',
      fields: (submit) => [
        nameField(_name),
        emailField(_email),
        passwordField(_password, minLength: 6, onSubmitted: submit),
      ],
      submitLabel: 'Registrarme',
      onSubmit: () =>
          AuthService.register(_name.text, _email.text, _password.text),
      linkLabel: 'Ya tengo una cuenta',
      linkPath: '/',
    );
  }
}
