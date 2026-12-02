import 'package:material_ui/material_ui.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/ui/colors.dart';

class ProfilePage extends StatefulWidget {
  final ProfileModel? profile;
  final Future<void> Function(ProfileModel) onSave;

  const ProfilePage({super.key, this.profile, required this.onSave});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _email = '';
  String _password = '';
  bool _isObscure = true;
  bool _saving = false;

  Future<void> _saveProfile() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _saving = true);
    try {
      await widget.onSave(ProfileModel(
        username: _username,
        email: _email,
        password: _password,
      ));
      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o perfil.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.gray500),
      filled: true,
      fillColor: AppColors.black800,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.gray500),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      errorMaxLines: 2,
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil do Usuário'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Nome de usuário'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('profile_username'),
                  initialValue: widget.profile?.username ?? '',
                  decoration: _decoration('Insira seu nome de usuário'),
                  textInputAction: TextInputAction.next,
                  enabled: !_saving,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'O nome de usuário é obrigatório';
                    }
                    if (value.trim().length < 3) {
                      return 'O nome deve ter pelo menos 3 caracteres';
                    }
                    return null;
                  },
                  onSaved: (value) => _username = value!.trim(),
                ),
                const SizedBox(height: 24),
                const Text('E-mail de recuperação'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('profile_email'),
                  initialValue: widget.profile?.email ?? '',
                  decoration: _decoration('usuario@email.com'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !_saving,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'O e-mail é obrigatório';
                    }
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(value.trim())) {
                      return 'Informe um e-mail válido';
                    }
                    return null;
                  },
                  onSaved: (value) => _email = value!.trim(),
                ),
                const SizedBox(height: 24),
                const Text('Senha secreta'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('profile_password'),
                  initialValue: widget.profile?.password ?? '',
                  obscureText: _isObscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  enabled: !_saving,
                  decoration: _decoration(
                    'Sua senha mestra',
                    suffixIcon: IconButton(
                      tooltip: _isObscure ? 'Mostrar senha' : 'Ocultar senha',
                      icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _isObscure = !_isObscure),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'A senha é obrigatória';
                    }
                    if (value.length < 6) {
                      return 'A senha deve ter pelo menos 6 caracteres';
                    }
                    return null;
                  },
                  onSaved: (value) => _password = value!,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  key: const Key('profile_save'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    fixedSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _saving ? null : _saveProfile,
                  child: Text(_saving ? 'Salvando...' : 'Salvar Perfil'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
