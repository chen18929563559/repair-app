/// ============================================================
/// 个人中心页：账号信息、数据说明、在线客服入口、退出登录
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';
import 'order_page.dart';
import 'chat_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // 用户信息卡
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF1976D2)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, size: 38, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(provider.currentUser?.username ?? '未登录',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('汽修店管理员', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),

        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.receipt_long, color: AppColors.primary),
                title: const Text('我的订单'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderPage())),
              ),
              const Divider(height: 1, indent: 16),
              ListTile(
                leading: const Icon(Icons.support_agent, color: AppColors.accent),
                title: const Text('在线客服'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage())),
              ),
              const Divider(height: 1, indent: 16),
              ListTile(
                leading: const Icon(Icons.info_outline, color: Colors.grey),
                title: const Text('关于本 App'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: '汽修会员管家',
                  applicationVersion: 'V1.0 本地测试版',
                  children: const [
                    Text('会员 · 车辆 · 拍照OCR开单 · 积分 · 商城 · 模拟支付 · 在线客服'),
                    SizedBox(height: 8),
                    Text('数据全部保存在本机，支付为模拟，不产生真实扣款。'),
                  ],
                ),
              ),
            ],
          ),
        ),

        SectionCard(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('数据说明', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              SizedBox(height: 8),
              Text('• 所有数据存于本机 SQLite 数据库，卸载 App 会清除数据。',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
              SizedBox(height: 4),
              Text('• 支付、客服均为本地模拟，无需联网。',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
              SizedBox(height: 4),
              Text('• 拍照识别车牌需相机权限，识别结果可手动修改。',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: PrimaryButton(
            text: '退出登录',
            color: AppColors.danger,
            onPressed: () async {
              await provider.logout();
              // AuthGate 会自动切换到登录页
            },
          ),
        ),
      ],
    );
  }
}
