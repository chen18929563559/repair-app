/// ============================================================
/// 登录 / 注册页
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isRegister = false;
  bool _busy = false;

  Future<void> _submit() async {
    final username = _userCtrl.text.trim();
    final password = _passCtrl.text.trim();
    if (username.isEmpty || password.isEmpty) {
      showToast(context, '请输入账号和密码');
      return;
    }
    setState(() => _busy = true);
    final provider = context.read<AppProvider>();
    final error = _isRegister
        ? await provider.register(username, password)
        : await provider.login(username, password);
    setState(() => _busy = false);

    if (error == null) {
      if (_isRegister) {
        showToast(context, '注册成功，请登录');
        setState(() => _isRegister = false);
      }
      // 登录成功后 AuthGate 会自动切换到主页
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, Color(0xFF0D47A1)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.car_repair, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  const Text('汽修会员管家',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 8),
                  const Text('会员 · 开单 · 积分 · 商城 · 客服',
                      style: TextStyle(fontSize: 14, color: Colors.white70)),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(_isRegister ? '注册新账号' : '欢迎登录',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _userCtrl,
                          decoration: const InputDecoration(
                            labelText: '账号',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: '密码',
                            prefixIcon: Icon(Icons.lock_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _busy
                            ? const CircularProgressIndicator()
                            : PrimaryButton(
                                text: _isRegister ? '注 册' : '登 录',
                                onPressed: _submit,
                              ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => setState(() => _isRegister = !_isRegister),
                          child: Text(_isRegister ? '已有账号？去登录' : '没有账号？去注册'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
