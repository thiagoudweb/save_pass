import 'package:flutter/foundation.dart';
import 'package:save_pass/src/model/password_model.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/model/repository/sqlite_password_respository.dart';

class SQlitePasswordController extends ChangeNotifier {
  late final SQlitePasswordRepository _passwordRepository;
  late final Future<void> _ready;
  bool _disposed = false;
  bool _opened = false;
  Object? _loadError;
  ProfileModel? _profile;

  ProfileModel? get profile => _profile;
  final List<PasswordModel> _passwords = [];
  List<PasswordModel> filteredPasswords = [];

  SQlitePasswordController() {
    _ready = _initialize();
  }

  Future<void> _initialize() async {
    try {
      final database = await SQlitePasswordRepository.open();
      _passwordRepository = SQlitePasswordRepository(database);
      _opened = true;
      if (_disposed) {
        await database.close();
        return;
      }
      final passwords = await _passwordRepository.getAllPasswords();
      final profile = await _passwordRepository.getProfile();
      if (_disposed) return;
      _passwords.addAll(passwords);
      _profile = profile;
      notifyListeners();
    } catch (error) {
      _loadError = error;
    }
  }

  Future<void> _ensureReady() async {
    await _ready;
    if (_loadError != null) throw _loadError!;
    if (_disposed) throw StateError('Controller encerrado');
  }

  Future<ProfileModel?> loadProfile() async {
    await _ensureReady();
    return _profile;
  }

  Future<void> saveProfile(ProfileModel profile) async {
    await _ensureReady();
    await _passwordRepository.saveProfile(profile);
    if (_disposed) return;
    _profile = profile;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_opened) SQlitePasswordRepository.close(_passwordRepository.database);
    _passwords.clear();
    super.dispose();
  }

  List<PasswordModel> get passwords => _passwords;

  Future<void> addPassword(PasswordModel password) async {
    await _ensureReady();
    await _passwordRepository.savePassword(password);
    _passwords.add(password);
    notifyListeners();
  }

  Future<void> deletePassword(PasswordModel password) async {
    await _ensureReady();
    await _passwordRepository.deletePassword(password.serviceName);
    _passwords.remove(password);
    notifyListeners();
  }

  Future<void> updatePassword(PasswordModel password) async {
    await _ensureReady();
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
