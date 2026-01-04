import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './routes.dart';
import './bottom_nav_visibility.dart';
import './home_state.dart';
import './currency_list/currency_list_page.dart';
import './news_list/news_list_page.dart';
import './portfolio_page.dart';    
import './analytics_page.dart';    
import './profile_page.dart';
import './utils/context_ext.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // HomeState уже создан в main.dart, удаляем дублирование
    return const _HomePageContent();
  }
}

class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  final List<Widget> _pages = const [
    CurrencyListPage(),
    NewsListPage(),
    PortfolioPage(),   
    AnalyticsPage(),    
  ];

  @override
  Widget build(BuildContext context) {
    final homeState = context.watch<HomeState>();
    final navVisibility = context.watch<BottomNavVisibility>();
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Курсы валют',
          style: context.titleMediumStyle.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Убрали кнопку настроек (шестеренку), оставили только профиль
          IconButton(
            icon: Icon(Icons.person, color: colors.text),
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.profile,
                arguments: ProfileArguments(
                  userName: 'Иван Иванов',
                  userId: 123,
                  email: 'ivan@example.com',
                ),
              ).then((result) {
                if (result != null && result is ProfileArguments) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Профиль обновлен: ${result.userName}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              });
            },
          ),
        ],
      ),
      body: _pages[homeState.currentIndex],
      bottomNavigationBar: navVisibility.isVisible
          ? Container(
              decoration: BoxDecoration(
                color: colors.surface,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: homeState.currentIndex,
                onTap: (index) => homeState.changeTab(index),
                backgroundColor: colors.surface,
                selectedItemColor: colors.primary,
                unselectedItemColor: colors.textSecondary,
                selectedLabelStyle: context.labelMediumStyle,
                unselectedLabelStyle: context.labelMediumStyle,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.currency_exchange),
                    label: 'Валюты',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.article),
                    label: 'Новости',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.account_balance_wallet),
                    label: 'Портфель',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.analytics),
                    label: 'Аналитика',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}