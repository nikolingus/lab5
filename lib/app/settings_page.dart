import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Тема'),
            subtitle: const Text('Выбор цветовой темы'),
            onTap: () {
              _showThemeDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Язык'),
            subtitle: const Text('Выбор языка приложения'),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/language',
              ).then((value) {
                if (value != null) {
                  _showSnackBar(context, 'Выбран язык: $value');
                }
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Уведомления'),
            subtitle: const Text('Настройка уведомлений'),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/notifications',
              ).then((value) {
                if (value != null) {
                  _showSnackBar(context, 'Настройки уведомлений сохранены');
                }
              });
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('О приложении'),
            onTap: () {
              _showAboutDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: const Text('Выйти'),
            onTap: () {
              Navigator.pop(context, 'Пользователь вышел из настроек');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pop(context, 'Настройки сохранены успешно!');
        },
        child: const Icon(Icons.save),
      ),
    );
  }

  void _showThemeDialog(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выбор темы'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Светлая'),
              onTap: () => Navigator.pop(context, 'light'),
            ),
            ListTile(
              title: const Text('Темная'),
              onTap: () => Navigator.pop(context, 'dark'),
            ),
            ListTile(
              title: const Text('Системная'),
              onTap: () => Navigator.pop(context, 'system'),
            ),
          ],
        ),
      ),
    );
    
    if (result != null) {
      _showSnackBar(context, 'Выбрана тема: $result');
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('О приложении'),
        content: const Text('Версия 1.0.0\n\nПриложение для отслеживания курсов валют'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}