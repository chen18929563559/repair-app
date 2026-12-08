/// ============================================================
/// 会员详情页：基本信息、车辆、积分流水、历史工单
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';
import 'points_page.dart';

class MemberDetailPage extends StatefulWidget {
  final Member member;
  const MemberDetailPage({super.key, required this.member});

  @override
  State<MemberDetailPage> createState() => _MemberDetailPageState();
}

class _MemberDetailPageState extends State<MemberDetailPage> {
  late Future<List<Vehicle>> _vehiclesFuture;
  late Future<List<WorkOrder>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final provider = context.read<AppProvider>();
    _vehiclesFuture = provider.vehiclesOf(widget.member.id!);
    _ordersFuture = provider.ordersOf(widget.member.id!);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    return Scaffold(
      appBar: AppBar(
        title: Text(m.name),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // 会员信息卡
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF1976D2)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white24,
                  child: Text(m.name.isNotEmpty ? m.name[0] : '?',
                      style: const TextStyle(fontSize: 26, color: Colors.white)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(m.phone, style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text('${m.points}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.amber)),
                    const Text('积分', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),

          // 三个数据
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _info('累计消费', money(m.totalSpent)),
                _info('车辆数', '—'),
                _info('工单数', '—'),
              ],
            ),
          ),

          const SizedBox(height: 8),
          // 车辆列表
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('绑定车辆', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () => _addVehicle(m),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('添加车辆'),
                ),
              ],
            ),
          ),
          FutureBuilder<List<Vehicle>>(
            future: _vehiclesFuture,
            builder: (_, snap) {
              if (!snap.hasData) return const SizedBox();
              if (snap.data!.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('暂无车辆', style: TextStyle(color: Colors.grey)),
                );
              }
              return Column(
                children: snap.data!.map((v) => ListTile(
                  leading: const Icon(Icons.directions_car, color: AppColors.primary),
                  title: Text(v.plate, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text([v.brand, v.color].where((s) => s.isNotEmpty).join(' · ')),
                )).toList(),
              );
            },
          ),

          const SizedBox(height: 8),
          // 功能入口
          SectionCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.stars, color: Colors.amber),
                  title: const Text('积分明细'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PointsPage(member: m)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long, color: AppColors.accent),
                  title: const Text('历史工单'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOrders(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  void _addVehicle(Member m) {
    final plateCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final colorCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('添加车辆'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: plateCtrl, decoration: const InputDecoration(labelText: '车牌号')),
            const SizedBox(height: 10),
            TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: '品牌车型（选填）')),
            const SizedBox(height: 10),
            TextField(controller: colorCtrl, decoration: const InputDecoration(labelText: '颜色（选填）')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          ElevatedButton(
            onPressed: () async {
              final plate = plateCtrl.text.trim().toUpperCase();
              if (plate.isEmpty) return;
              await context.read<AppProvider>().addVehicle(Vehicle(
                memberId: m.id!,
                plate: plate,
                brand: brandCtrl.text.trim(),
                color: colorCtrl.text.trim(),
                createdAt: DateTime.now().toIso8601String(),
              ));
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() => _reload());
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _showOrders() async {
    final orders = await context.read<AppProvider>().ordersOf(widget.member.id!);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (_) => orders.isEmpty
          ? const SizedBox(height: 200, child: EmptyView(text: '暂无工单'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                return ListTile(
                  title: Text('${o.plate} · ${money(o.totalAmount)}'),
                  subtitle: Text('${o.createdAt.substring(0, 16)} · ${o.status}'),
                );
              },
            ),
    );
  }
}
