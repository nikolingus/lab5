import 'package:flutter/material.dart';
import './utils/context_ext.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fonts = context.fonts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Аналитика'),
        backgroundColor: colors.surface,
        foregroundColor: colors.text,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Аналитические отчеты',
                      style: fonts.titleLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'В этом разделе представлены графики и аналитика\nпо курсам валют и вашим инвестициям',
                      style: fonts.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildAnalyticsCard(
                  context,
                  title: 'Тренды',
                  icon: Icons.trending_up,
                  color: colors.primary,
                  description: 'Анализ трендов',
                ),
                _buildAnalyticsCard(
                  context,
                  title: 'Прогнозы',
                  icon: Icons.analytics,
                  color: colors.success,
                  description: 'Прогнозы курсов',
                ),
                _buildAnalyticsCard(
                  context,
                  title: 'Отчеты',
                  icon: Icons.bar_chart,
                  color: colors.warning,
                  description: 'Детальные отчеты',
                ),
                _buildAnalyticsCard(
                  context,
                  title: 'Сравнение',
                  icon: Icons.compare_arrows,
                  color: colors.error,
                  description: 'Сравнение валют',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.divider,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Статистика за неделю',
                    style: fonts.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStatItem(
                    context,
                    label: 'Самый рост',
                    value: 'USD +2.1%',
                    color: colors.success,
                  ),
                  _buildStatItem(
                    context,
                    label: 'Самый спад',
                    value: 'EUR -1.3%',
                    color: colors.error,
                  ),
                  _buildStatItem(
                    context,
                    label: 'Волатильность',
                    value: 'Средняя',
                    color: colors.warning,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, 'Анализ сохранен');
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Сохранить и выйти'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required String description,
  }) {
    final colors = context.colors;
    final fonts = context.fonts;

    return Card(
      color: colors.card,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: fonts.titleSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: fonts.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    final fonts = context.fonts;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: fonts.bodyMedium,
          ),
          Text(
            value,
            style: fonts.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}