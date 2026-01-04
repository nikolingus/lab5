import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './utils/context_ext.dart';
import '../../domain/repositories/settings_repository.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.currency_exchange,
                size: 80,
                color: Color(0xFF3929C7),
              ),
              const SizedBox(height: 32),
              Text(
                'Курсы валют ЦБ РФ',
                style: context.headlineMediumStyle.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Актуальные курсы валют и финансовые новости',
                style: context.bodyMediumStyle.copyWith(
                  color: context.textSecondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    // Генерируем фейковый токен
                    final token = 'fake_token_${DateTime.now().millisecondsSinceEpoch}';
                    final settingsRepo = Provider.of<SettingsRepository>(context, listen: false);
                    await settingsRepo.setToken(token);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Войти в приложение'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  // Для демо: сразу входим без токена
                  final settingsRepo = Provider.of<SettingsRepository>(context, listen: false);
                  settingsRepo.setToken(null);
                },
                child: Text(
                  'Продолжить без входа',
                  style: context.bodyMediumStyle.copyWith(
                    color: context.textSecondaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}