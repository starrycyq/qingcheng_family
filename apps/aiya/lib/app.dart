import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import 'config/app_config.dart';
import 'screens/home/home_screen.dart';
import 'screens/roast_tools/roast_tools_screen.dart';
import 'screens/knowledge/knowledge_library_screen.dart';

/// App主配置
class AIYAApp extends StatefulWidget {
  const AIYAApp({super.key});

  @override
  State<AIYAApp> createState() => _AIYAAppState();
}

class _AIYAAppState extends State<AIYAApp> {
  final _storage = QingChengStorage.instance;
  final QThemeProvider _themeProvider = QThemeProvider();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final themeId = _storage.getConfig('theme_id');

    if (!mounted) return;

    setState(() {
      // 仅接受四色品牌主题，旧主题（qingcheng 等）一律回退到 flame
      const brandIds = ['flame', 'forest', 'sprout', 'bronze'];
      final id = (themeId != null && brandIds.contains(themeId))
          ? themeId
          : 'flame';
      _themeProvider.setTheme(id);
      _isLoading = false;
    });
  }

  /// 更新主题
  void updateTheme(String themeId) {
    _themeProvider.setTheme(themeId);
    _storage.setConfig('theme_id', themeId);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE64A19), Color(0xFFFF6B35)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'AI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      );
    }

    return ChangeNotifierProvider.value(
      value: _themeProvider,
      child: Consumer<QThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: themeProvider.materialTheme,
            builder: (context, child) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: child,
                ),
              );
            },
            home: HomeScreen(onThemeChanged: updateTheme),
            routes: {
              '/roast_tools': (context) => const RoastToolsScreen(),
              '/knowledge_library': (context) => const KnowledgeLibraryScreen(),
            },
          );
        },
      ),
    );
  }
}
