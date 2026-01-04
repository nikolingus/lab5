import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Domain
import './domain/datasources/rest_datasource.dart';
import './domain/datasources/preference_datasource.dart';
import './domain/datasources/db_datasource.dart';
import './domain/repositories/currency_repository.dart';
import './domain/repositories/news_repository.dart';
import './domain/repositories/settings_repository.dart';
import './domain/models/app_theme_mode.dart';

// Data
import './data/datasources/rest_datasource_impl.dart';
import './data/datasources/sqflite_datasource_impl/sqflite_datasource_impl.dart';
import './data/repositories/currency_repository_impl.dart';
import './data/repositories/news_repository_impl.dart';
import './data/repositories/settings_repository_impl.dart';

// App
import './app/utils/theme_mode_ext.dart';
import './app/utils/theme/theme_data.dart';
import './app/routes.dart';
import './app/home.dart';
import './app/bottom_nav_visibility.dart';
import './app/home_state.dart';
import './app/splash_page.dart';
import './app/login_page.dart';
import './app/currency_list/currency_list_page.dart';
import './app/currency_detail/currency_detail_page.dart';
import './app/news_list/news_list_page.dart';
import './app/profile_page.dart';
import './app/portfolio_page.dart';
import './app/analytics_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await initializeDateFormatting('ru_RU', null);
  
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late Future<void> _initFuture;
  late RestDatasource _restDatasource;
  late SharedPreferences _prefs;
  late FlutterSecureStorage _secureStorage;
  late PreferenceDatasource _preferenceDatasource;
  late DbDatasource _dbDatasource;
  late SettingsRepository _settingsRepository;

  Future<void> _initApp() async {
    _prefs = await SharedPreferences.getInstance();
    _secureStorage = const FlutterSecureStorage();
    
    // Создаем временный PreferenceDatasource
    _preferenceDatasource = _TemporaryPreferenceDatasource(_prefs, _secureStorage);
    
    // DbDatasource
    final dbDs = SqfliteDatasourceImpl();
    await dbDs.init();
    _dbDatasource = dbDs;
    
    // RestDatasource
    _restDatasource = RestDatasourceImpl();
    
    // SettingsRepository
    final settingsRepo = SettingsRepositoryImpl(_preferenceDatasource);
    _settingsRepository = settingsRepo;
    
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  void initState() {
    super.initState();
    _initFuture = _initApp();
  }

  @override
  void dispose() {
    _dbDatasource.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SplashPage();
        }

        return MultiProvider(
          providers: [
            ChangeNotifierProvider<BottomNavVisibility>(
              create: (_) => BottomNavVisibility(),
            ),
            ChangeNotifierProvider<HomeState>(
              create: (_) => HomeState(),
            ),
            Provider<RestDatasource>(
              create: (_) => _restDatasource,
            ),
            Provider<PreferenceDatasource>(
              create: (_) => _preferenceDatasource,
            ),
            Provider<DbDatasource>(
              create: (_) => _dbDatasource,
            ),
            Provider<SettingsRepository>(
              create: (_) => _settingsRepository,
            ),
            ProxyProvider2<SettingsRepository, RestDatasource, CurrencyRepository>(
              update: (context, settingsRepo, restDatasource, _) {
                return CurrencyRepositoryImpl(
                  restDatasource,
                  dbDatasource: _dbDatasource,
                  useLocalDataSource: settingsRepo.useLocalDataSource,
                );
              },
            ),
            ProxyProvider2<SettingsRepository, RestDatasource, NewsRepository>(
              update: (context, settingsRepo, restDatasource, _) {
                return NewsRepositoryImpl(
                  restDatasource,
                  dbDatasource: _dbDatasource,
                  useLocalDataSource: settingsRepo.useLocalDataSource,
                );
              },
            ),
          ],
          child: Consumer<SettingsRepository>(
            builder: (context, settingsRepo, child) {
              return StreamBuilder<AppThemeMode>(
                stream: settingsRepo.themeModeStream,
                initialData: settingsRepo.currentThemeMode,
                builder: (context, snapshot) {
                  final themeMode = snapshot.data ?? AppThemeMode.system;
                  
                  return MaterialApp(
                    debugShowCheckedModeBanner: false,
                    title: 'Курсы валют ЦБ РФ',
                    theme: AppThemeData.light().toMaterialTheme(),
                    darkTheme: AppThemeData.dark().toMaterialTheme(),
                    themeMode: themeMode.toThemeMode(),
                    routes: {
                      AppRoutes.currencyList: (context) => const CurrencyListPage(),
                      AppRoutes.newsList: (context) => const NewsListPage(),
                      AppRoutes.profile: (context) => const ProfilePage(),
                      AppRoutes.portfolio: (context) => const PortfolioPage(),
                      AppRoutes.analytics: (context) => const AnalyticsPage(),
                      AppRoutes.login: (context) => const LoginPage(),
                    },
                    onGenerateRoute: (settings) {
                      if (settings.name == AppRoutes.currencyDetail) {
                        final args = settings.arguments;
                        if (args != null && args is Map<String, dynamic>) {
                          return MaterialPageRoute(
                            builder: (context) => CurrencyDetailPage(arguments: args),
                          );
                        }
                      }
                      return null;
                    },
                    onUnknownRoute: (settings) {
                      return MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(title: const Text('Ошибка')),
                          body: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.red,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Страница не найдена',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Страница ${settings.name} не существует',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: () => Navigator.pushReplacementNamed(
                                    context,
                                    AppRoutes.home,
                                  ),
                                  child: const Text('На главную'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    home: StreamBuilder<bool>(
                      stream: settingsRepo.isAuthorizedStream,
                      initialData: settingsRepo.isAuthorized,
                      builder: (context, snapshot) {
                        final isAuthorized = snapshot.data ?? false;
                        
                        if (!isAuthorized) {
                          return const LoginPage();
                        }
                        
                        return const HomePage();
                      },
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

// Полная реализация PreferenceDatasource
class _TemporaryPreferenceDatasource implements PreferenceDatasource {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  _TemporaryPreferenceDatasource(this._prefs, this._secureStorage);

  // Тема
  @override
  Future<AppThemeMode?> getThemeMode() async {
    final value = _prefs.getString('theme_mode');
    if (value == null) return null;
    
    try {
      // Предполагаем, что AppThemeMode имеет значения: light, dark, system
      return AppThemeMode.values.firstWhere((e) => e.name == value);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {
    await _prefs.setString('theme_mode', mode.name);
  }

  // Токен
  @override
  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  @override
  Future<void> setToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  @override
  Future<void> deleteToken() async {
    await _secureStorage.delete(key: 'auth_token');
  }

  // Источник данных
  @override
  Future<bool> getUseLocalDataSource() async {
    return _prefs.getBool('use_local_data_source') ?? false;
  }

  @override
  Future<void> setUseLocalDataSource(bool value) async {
    await _prefs.setBool('use_local_data_source', value);
  }

  // Очистка
  @override
  Future<void> clearAll() async {
    await _prefs.clear();
    await _secureStorage.deleteAll();
  }
}