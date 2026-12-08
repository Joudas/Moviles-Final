import 'package:flutter/material.dart';

Widget nameField(TextEditingController controller) => TextFormField(
  controller: controller,
  decoration: const InputDecoration(
    labelText: 'Nombre',
    prefixIcon: Icon(Icons.person),
  ),
  validator: (value) =>
      (value ?? '').trim().isEmpty ? 'Escribe tu nombre.' : null,
);

Widget emailField(TextEditingController controller) => TextFormField(
  controller: controller,
  keyboardType: TextInputType.emailAddress,
  decoration: const InputDecoration(
    labelText: 'Correo',
    prefixIcon: Icon(Icons.email),
  ),
  validator: (value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim())
      ? null
      : 'Escribe un correo válido.',
);

Widget passwordField(
  TextEditingController controller, {
  int minLength = 1,
  VoidCallback? onSubmitted,
}) => TextFormField(
  controller: controller,
  obscureText: true,
  onFieldSubmitted: (_) => onSubmitted?.call(),
  decoration: const InputDecoration(
    labelText: 'Contraseña',
    prefixIcon: Icon(Icons.lock),
  ),
  validator: (value) {
    if ((value ?? '').isEmpty) return 'Escribe tu contraseña.';
    return value!.length < minLength
        ? 'Usa al menos $minLength caracteres.'
        : null;
  },
);
