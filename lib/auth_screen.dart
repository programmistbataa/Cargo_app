import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'rules.dart';
import 'state.dart';
import 'widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.register = false});
  final bool register;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    guard(context, () {
      final auth = context.read<Auth>();
      return auth.signIn(widget.register
          ? auth.repo.register(name.text.trim(), phone.text, password.text)
          : auth.repo.login(phone.text, password.text));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.register ? 'Бүртгүүлэх' : 'Нэвтрэх')),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            if (widget.register)
              TextFormField(
                  controller: name,
                  validator: requiredError,
                  decoration: const InputDecoration(labelText: 'Нэр')),
            TextFormField(
                controller: phone,
                validator: phoneError,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Утас')),
            TextFormField(
                controller: password,
                validator: passwordError,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Нууц үг')),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: submit,
                child: Text(widget.register ? 'Бүртгүүлэх' : 'Нэвтрэх')),
            TextButton(
                onPressed: () =>
                    context.go(widget.register ? '/login' : '/register'),
                child: Text(widget.register ? 'Нэвтрэх' : 'Бүртгүүлэх')),
          ]),
        ),
      );
}
