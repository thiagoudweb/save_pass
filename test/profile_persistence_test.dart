import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/model/repository/sqlite_password_respository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('migra o banco anterior e recupera o perfil após reabrir', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final directory = await Directory.systemTemp.createTemp('save_pass_test_');
    final originalPath = await databaseFactory.getDatabasesPath();
    addTearDown(() async {
      await databaseFactory.setDatabasesPath(originalPath);
      await directory.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(directory.path);

    final legacy = await databaseFactory.openDatabase(
      'passwords.db',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE passwords(service_name TEXT PRIMARY KEY, '
            'username TEXT, password TEXT)',
          );
          await db.insert('passwords', {
            'service_name': 'Exemplo',
            'username': 'ana',
            'password': 'ficticia',
          });
        },
      ),
    );
    await legacy.close();

    final database = await SQlitePasswordRepository.open();
    const profile = ProfileModel(
      username: 'Thiago',
      email: 'thiago@gmail.com',
      password: '123321',
    );
    try {
      await SQlitePasswordRepository(database).saveProfile(profile);
    } finally {
      await database.close();
    }

    final reopened = await SQlitePasswordRepository.open();
    try {
      final repository = SQlitePasswordRepository(reopened);
      expect((await repository.getProfile())?.toJson(), profile.toJson());
      expect((await repository.getPassword('Exemplo')).username, 'ana');
    } finally {
      await reopened.close();
    }
  });
}
