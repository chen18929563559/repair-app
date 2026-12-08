/// ============================================================
/// 主页：底部导航 + 五个 Tab（首页/会员/开单/商城/我的）
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';
import 'member_page.dart';
import 'work_order_page.dart';
import 'shop_page.dart';
import 'profile_page.dart';
import 'chat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const _titles = ['汽修会员管家', '会员管理', '开单收银', '积分商城', '我的'];

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      DashboardPage(onJump: (i) => setState(() => _currentIndex = i)),
      const MemberPage(),
      const WorkOrderPage(),
      const ShopPage(),
      const ProfilePage(),
    ];
  }

  void _openChat() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.support_agent),
            tooltip: '在线客服',
            onPressed: _openChat,
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: '会员'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: '开单'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: '商城'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
      ),
    );
  }
}

/// 首页数据看板
class DashboardPage extends StatelessWidget {
  final void Function(int index) onJump;
  const DashboardPage({super.key, required this.onJump});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final today = DateTime.now();
    final weekday = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'][today.weekday - 1];

    return RefreshIndicator(
      onRefresh: provider.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF1976D2)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('你好，${provider.currentUser?.username ?? ''} 👋',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 6),
                Text('${today.year}年${today.month}月${today.day}日 $weekday',
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _statCard(Icons.people, '会员总数', '${provider.memberCount}', AppColors.primary),
                _statCard(Icons.receipt, '今日工单', '${provider.todayOrderCount}', AppColors.accent),
                _statCard(Icons.attach_money, '今日营收', money(provider.todayRevenue), AppColors.success),
                _statCard(Icons.stars, '会员总积分',
                    '${provider.members.fold<int>(0, (s, m) => s + m.points)}', Colors.purple),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('快捷操作', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          SectionCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _quickAction(context, Icons.add_card, '会员管理', () => onJump(1)),
                _quickAction(context, Icons.qr_code_scanner, '开单收银', () => onJump(2)),
                _quickAction(context, Icons.stars, '积分商城', () => onJump(3)),
                _quickAction(
                  context,
                  Icons.support_agent,
                  '在线客服',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
