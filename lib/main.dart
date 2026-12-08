/// ============================================================
/// App 入口
/// 功能：初始化 Flutter、配置全局状态、根据登录状态进入登录页或主页
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'widgets/common.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..restoreLogin(),
      child: MaterialApp(
        title: '汽修会员管家',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.bg,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

/// 登录状态门禁：已登录进主页，未登录进登录页
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    if (!provider.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return provider.isLoggedIn ? const HomePage() : const LoginPage();
  }
}
