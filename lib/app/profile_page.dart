import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './utils/context_ext.dart';
import './profile/theme_mode_selector_bs.dart';
import '../../domain/models/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/datasources/db_datasource.dart';
import '../../domain/repositories/currency_repository.dart';
import '../../domain/repositories/news_repository.dart';

class ProfileArguments {
  final String userName;
  final int userId;
  final String email;
  
  ProfileArguments({
    required this.userName,
    required this.userId,
    required this.email,
  });
}

class ProfilePage extends StatefulWidget {
  final ProfileArguments? initialData;
  
  const ProfilePage({super.key, this.initialData});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late int _userId;

  @override
  void initState() {
    super.initState();
    _userId = widget.initialData?.userId ?? 0;
    _nameController = TextEditingController(
      text: widget.initialData?.userName ?? 'Гость'
    );
    _emailController = TextEditingController(
      text: widget.initialData?.email ?? 'email@example.com'
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fonts = context.fonts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        backgroundColor: colors.surface,
        foregroundColor: colors.text,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pop(context, ProfileArguments(
                userName: _nameController.text,
                userId: _userId,
                email: _emailController.text,
              ));
            },
            icon: Icon(Icons.save, color: colors.primary),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Секция информации о пользователе
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: colors.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _nameController,
                            style: fonts.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Имя',
                              labelStyle: fonts.bodyMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _emailController,
                            style: fonts.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: fonts.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ID: $_userId',
                            style: fonts.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Секция темы
            _buildThemeSection(context),

            const SizedBox(height: 24),

            // Секция данных
            _buildDataSection(context),

            const SizedBox(height: 24),

            // Кнопки действий
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSection(BuildContext context) {
    final settingsRepo = context.watch<SettingsRepository>();
    final colors = context.colors;
    final fonts = context.fonts;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Внешний вид',
              style: fonts.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(
                Icons.color_lens,
                color: colors.primary,
              ),
              title: Text(
                'Тема приложения',
                style: fonts.bodyLarge,
              ),
              subtitle: Text(
                _getThemeModeLabel(settingsRepo.currentThemeMode),
                style: fonts.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: colors.textSecondary,
              ),
              onTap: () {
                _showThemeSelector(context, settingsRepo);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSection(BuildContext context) {
    final settingsRepo = context.watch<SettingsRepository>();
    final colors = context.colors;
    final fonts = context.fonts;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Данные',
              style: fonts.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: Text(
                'Использовать локальные данные',
                style: fonts.bodyLarge,
              ),
              subtitle: Text(
                'Загружать данные из кэша при запуске',
                style: fonts.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              value: settingsRepo.useLocalDataSource,
              activeColor: colors.primary,
              onChanged: (value) {
                settingsRepo.setUseLocalDataSource(value);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(
                Icons.delete,
                color: colors.error,
              ),
              title: Text(
                'Очистить кэш',
                style: fonts.bodyLarge,
              ),
              subtitle: Text(
                'Удалить все сохраненные данные',
                style: fonts.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              onTap: () {
                _clearCache(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final settingsRepo = context.read<SettingsRepository>();
    final colors = context.colors;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              _logout(context, settingsRepo);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Выйти из аккаунта'),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final result = await showDialog<String>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Диалог'),
                      content: const Text('Пример диалога из профиля'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, 'Отмена'),
                          child: const Text('Отмена'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, 'OK'),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                  if (result != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Результат: $result')),
                    );
                  }
                },
                child: const Text('Dialog'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final result = await showModalBottomSheet<String>(
                    context: context,
                    builder: (context) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.edit),
                          title: const Text('Редактировать'),
                          onTap: () => Navigator.pop(context, 'edit'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.delete),
                          title: const Text('Удалить'),
                          onTap: () => Navigator.pop(context, 'delete'),
                        ),
                      ],
                    ),
                  );
                  if (result != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Выбрано: $result')),
                    );
                  }
                },
                child: const Text('BottomSheet'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showThemeSelector(BuildContext context, SettingsRepository settingsRepo) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ThemeModeSelectorBS(
          currentThemeMode: settingsRepo.currentThemeMode,
          onThemeModeChanged: (mode) {
            settingsRepo.setThemeMode(mode);
          },
        );
      },
    );
  }

  void _clearCache(BuildContext context) {
    final dbDatasource = context.read<DbDatasource>();
    final currencyRepo = context.read<CurrencyRepository>();
    final newsRepo = context.read<NewsRepository>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Очистить кэш?'),
          content: const Text('Все сохраненные данные будут удалены. Это действие нельзя отменить.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await dbDatasource.clearCurrencies();
                  await dbDatasource.clearNews();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Кэш успешно очищен'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Ошибка при очистке кэша: $e'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('Очистить'),
            ),
          ],
        );
      },
    );
  }

  void _logout(BuildContext context, SettingsRepository settingsRepo) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Выйти из аккаунта?'),
          content: const Text('Вы действительно хотите выйти?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await settingsRepo.clearToken();
              },
              child: const Text('Выйти'),
            ),
          ],
        );
      },
    );
  }

  String _getThemeModeLabel(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'Светлая';
      case AppThemeMode.dark:
        return 'Тёмная';
      case AppThemeMode.system:
        return 'Системная';
    }
  }
}