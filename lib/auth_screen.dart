import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'rules.dart';
import 'state.dart';
import 'theme.dart';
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
  bool busy = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate() || busy) return;
    setState(() => busy = true);
    await guard(context, () async {
      await context.read<Auth>().authenticate(
            phone: phone.text.trim(),
            password: password.text,
            name: widget.register ? name.text.trim() : null,
          );
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.register ? 'Бүртгэл үүсгэх' : 'Тавтай морил';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 24),
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 70,
                  height: 70,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: CargoColors.yellow,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(Icons.inventory_2_rounded,
                      color: CargoColors.background, size: 34),
                ),
                const SizedBox(height: 24),
                Text('CARGO',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: CargoColors.yellow,
                          letterSpacing: 2.2,
                          fontWeight: FontWeight.w900,
                        )),
                const SizedBox(height: 8),
                Text(title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        )),
                const SizedBox(height: 8),
                Text(
                  widget.register
                      ? 'Ачаагаа хянахын тулд мэдээллээ оруулна уу.'
                      : 'Ачааны мэдээлэлдээ хурдан, аюулгүй нэвтэрнэ үү.',
                  style: const TextStyle(color: CargoColors.muted, height: 1.5),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: CargoColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: CargoColors.border),
                  ),
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.register) ...[
                          TextFormField(
                            controller: name,
                            validator: requiredError,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Нэр',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: phone,
                          validator: phoneError,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          decoration: const InputDecoration(
                            labelText: 'Утасны дугаар',
                            hintText: '99112233',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: password,
                          validator: passwordError,
                          obscureText: obscurePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => submit(),
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: 'Нууц үг',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                  () => obscurePassword = !obscurePassword),
                              icon: Icon(obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              tooltip: obscurePassword
                                  ? 'Нууц үг харуулах'
                                  : 'Нууц үг нуух',
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: busy ? null : submit,
                          icon: busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: CargoColors.background,
                                  ),
                                )
                              : Icon(widget.register
                                  ? Icons.person_add_alt_1
                                  : Icons.arrow_forward_rounded),
                          label: Text(widget.register
                              ? 'Бүртгүүлэх'
                              : 'Нэвтрэх'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.register ? 'Бүртгэлтэй юу?' : 'Шинэ хэрэглэгч үү?',
                      style: const TextStyle(color: CargoColors.muted),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.go(widget.register ? '/login' : '/register'),
                      child: Text(widget.register ? 'Нэвтрэх' : 'Бүртгүүлэх'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
