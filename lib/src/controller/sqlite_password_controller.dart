import 'package:shared_preferences/shared_preferences.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:flutter/foundation.dart';
import 'package:save_pass/src/model/password_model.dart';
import 'package:save_pass/src/model/repository/sqlite_password_respository.dart';

class SQlitePasswordController extends ChangeNotifier {
  late final SQlitePasswordRepository _passwordRepository;
  final List<PasswordModel> _passwords = [];
  List<PasswordModel> filteredPasswords = [];

  ProfileModel? profile;
  bool profileLoaded = false;
  bool loadFailed = false;
  static const _webProfileKey = 'save_pass.profile';
  bool _disposed = false;

  SQlitePasswordController() {
    _load().catchError((Object error) {
      loadFailed = true;
      if (!_disposed) notifyListeners();
    });
  }

  Future<void> _load() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final fields = prefs.getStringList(_webProfileKey);
      if (fields != null && fields.length == 3) {
        profile = ProfileModel(
            name: fields[0], email: fields[1], password: fields[2]);
      }
      profileLoaded = true;
      if (!_disposed) notifyListeners();
      return;
    }
    final database = await SQlitePasswordRepository.open();
    if (_disposed) {
      await database.close();
      return;
    }
    _passwordRepository = SQlitePasswordRepository(database);
    _passwords.addAll(await _passwordRepository.getAllPasswords());
    profile = await _passwordRepository.getProfile();
    profileLoaded = true;
    if (_disposed) {
      await database.close();
      return;
    }
    notifyListeners();
  }

  Future<void> saveProfile(ProfileModel value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setStringList(
          _webProfileKey, [value.name, value.email, value.password]);
      if (!saved) throw StateError('Falha ao salvar o perfil.');
    } else {
      await _passwordRepository.saveProfile(value);
    }
    profile = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (!kIsWeb && profileLoaded) _passwordRepository.database.close();
    super.dispose();
  }

  List<PasswordModel> get passwords => _passwords;

  Future<void> addPassword(PasswordModel password) async {
    await _passwordRepository.savePassword(password);
    _passwords.add(password);
    notifyListeners();
  }

  Future<void> deletePassword(PasswordModel password) async {
    await _passwordRepository.deletePassword(password.serviceName);
    _passwords.remove(password);
    notifyListeners();
  }

  Future<void> updatePassword(PasswordModel password) async {
    await _passwordRepository.updatePassword(password);
    _passwords.removeWhere((p) => p.serviceName == password.serviceName);
    _passwords.add(password);
    notifyListeners();
  }

  PasswordModel? getPassword(String serviceName) {
    final result = _passwords.firstWhere(
      (password) => password.serviceName == serviceName,
      orElse: () => PasswordModel(serviceName: '', username: '', password: ''),
    );
    if (result.serviceName.isNotEmpty) {
      return result;
    } else {
      return null;
    }
  }

  void search(String serviceName) {
    filteredPasswords = _passwords
        .where((password) => password.serviceName
            .toLowerCase()
            .contains(serviceName.toLowerCase()))
        .toList();
    notifyListeners();
  }
}
