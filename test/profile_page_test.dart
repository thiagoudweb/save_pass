import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_pass/src/model/profile_model.dart';
import 'package:save_pass/src/view/profile/profile_page.dart';

void main() {
  const username = Key('profile_username');
  const email = Key('profile_email');
  const password = Key('profile_password');
  const save = Key('profile_save');

  Future<void> openProfile(
    WidgetTester tester,
    Future<void> Function(ProfileModel) onSave, {
    ProfileModel? profile,
  }) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: Builder(builder: (context) {
        return Scaffold(
          body: TextButton(
            child: const Text('Abrir perfil'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfilePage(
                profile: profile,
                onSave: onSave,
              )),
            ),
          ),
        );
      }),
    ));
    await tester.tap(find.text('Abrir perfil'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(save));
    await tester.tap(find.byKey(save));
    await tester.pumpAndSettle();
  }

  testWidgets('campos obrigatórios impedem o salvamento', (tester) async {
    var saves = 0;
    await openProfile(tester, (_) async { saves++; });
    await submit(tester);
    expect(find.text('O nome de usuário é obrigatório'), findsOneWidget);
    expect(find.text('O e-mail é obrigatório'), findsOneWidget);
    expect(find.text('A senha é obrigatória'), findsOneWidget);
    expect(saves, 0);
  });

  testWidgets('valida comprimento e formato', (tester) async {
    var saves = 0;
    await openProfile(tester, (_) async { saves++; });
    await tester.enterText(find.byKey(username), 'Ab');
    await tester.enterText(find.byKey(email), 'email@');
    await tester.enterText(find.byKey(password), '12345');
    await submit(tester);
    expect(find.text('O nome deve ter pelo menos 3 caracteres'), findsOneWidget);
    expect(find.text('Informe um e-mail válido'), findsOneWidget);
    expect(find.text('A senha deve ter pelo menos 6 caracteres'), findsOneWidget);
    expect(saves, 0);
  });

  testWidgets('perfil válido é salvo e retorna à tela anterior', (tester) async {
    ProfileModel? saved;
    await openProfile(tester, (profile) async { saved = profile; });
    await tester.enterText(find.byKey(username), 'Thiago');
    await tester.enterText(find.byKey(email), 'thiago@gmail.com');
    await tester.enterText(find.byKey(password), '123321');
    await submit(tester);
    expect(saved?.username, 'Thiago');
    expect(saved?.email, 'thiago@gmail.com');
    expect(saved?.password, '123321');
    expect(find.text('Abrir perfil'), findsOneWidget);
  });

  testWidgets('exibe os dados de um perfil recuperado', (tester) async {
    await openProfile(tester, (_) async {}, profile: const ProfileModel(
      username: 'Thiago',
      email: 'thiago@gmail.com',
      password: '123321',
    ));
    String? fieldValue(Key key) => tester
        .widget<EditableText>(find.descendant(
          of: find.byKey(key), matching: find.byType(EditableText),
        )).controller.text;
    expect(fieldValue(username), 'Thiago');
    expect(fieldValue(email), 'thiago@gmail.com');
    expect(fieldValue(password), '123321');
  });
}
