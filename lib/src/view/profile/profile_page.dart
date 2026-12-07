import 'package:flutter/material.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/ui/colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.profile, required this.onSave});

  final ProfileModel? profile;
  final Future<void> Function(ProfileModel) onSave;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile?.name);
  late final _email = TextEditingController(text: widget.profile?.email);
  late final _password = TextEditingController(text: widget.profile?.password);
  bool _saving = false;
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await widget.onSave(ProfileModel(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Não foi possível salvar o perfil. Tente novamente.')),
      );
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.gray200),
      prefixIcon: Icon(icon, color: AppColors.gray200),
      filled: true,
      fillColor: AppColors.black800,
      errorStyle: const TextStyle(color: Color(0xffffb4ab)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xff63d6c6), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu perfil')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _name,
                enabled: !_saving,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration:
                    _decoration('Nome de usuário', Icons.person_outline),
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'Informe o nome de usuário.';
                  if (name.characters.length < 3) {
                    return 'Use pelo menos 3 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _email,
                enabled: !_saving,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                decoration:
                    _decoration('E-mail de recuperação', Icons.mail_outline),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Informe o e-mail de recuperação.';
                  if (!RegExp(
                          r'^[^\s@.]+(?:\.[^\s@.]+)*@[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)+$')
                      .hasMatch(email)) {
                    return 'Informe um e-mail válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _password,
                enabled: !_saving,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: _decoration('Senha', Icons.lock_outline),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a senha.';
                  }
                  if (value.characters.length < 6) {
                    return 'Use pelo menos 6 caracteres.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Salvando…' : 'Salvar perfil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
