import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:save_pass/src/controller/sqlite_password_controller.dart';
import 'package:save_pass/src/view/home/password_list_tile.dart';
import 'package:save_pass/src/view/home/search_text_field.dart';
import 'package:save_pass/src/view/profile/profile_page.dart';
import 'package:save_pass/ui/colors.dart';
import 'package:save_pass/ui/text_styles.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  Widget background() {
    return Column(
      children: [
        Container(
          color: AppColors.primary,
          height: 155,
        ),
        Expanded(
          child: Container(
            color: AppColors.black900,
          ),
        ),
      ],
    );
  }

  Future<void> _openProfile(SQlitePasswordController controller) async {
    try {
      final profile = await controller.loadProfile();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilePage(
            profile: profile,
            onSave: controller.saveProfile,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar o perfil.')),
      );
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  Widget header(BuildContext context, SQlitePasswordController controller) {
    final name = controller.profile?.username ?? 'Usuário';
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _openProfile(controller),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.black900,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Text(
                      _initials(name),
                      style: AppTextStyle.headline6.copyWith(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Olá, $name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.headline5),
                      Text('Sinta-se seguro aqui', style: AppTextStyle.subtitle2),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.white),
            borderRadius: BorderRadius.circular(8),
          ),
          width: 48,
          height: 48,
          child: IconButton(
            icon: const Icon(Icons.add, color: AppColors.white),
            onPressed: () => Navigator.pushNamed(context, '/new_password'),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          background(),
          Consumer<SQlitePasswordController>(
              builder: (context, SQlitePasswordController controller, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),
                  header(context, controller),
                  const SizedBox(height: 24),
                  SearchTextField(
                    hintText: 'Qual senha você procura?',
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        controller.search(value);
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Suas senhas',
                        style: AppTextStyle.headline5,
                      ),
                      Text('${controller.passwords.length} senhas',
                          style: AppTextStyle.bodyText2.copyWith(
                            color: AppColors.gray500,
                          )),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _searchController.text.isNotEmpty
                        ? ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: controller.filteredPasswords.length,
                            itemBuilder: (context, index) {
                              return PasswordListTile(
                                passwordService:
                                    controller.filteredPasswords[index],
                              );
                            },
                          )
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: controller.passwords.length,
                            itemBuilder: (context, index) {
                              return PasswordListTile(
                                passwordService: controller.passwords[index],
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          })
        ],
      ),
    );
  }
}
