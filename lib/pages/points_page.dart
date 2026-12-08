/// ============================================================
/// 积分明细页：显示某会员的积分流水
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class PointsPage extends StatefulWidget {
  final Member member;
  const PointsPage({super.key, required this.member});

  @override
  State<PointsPage> createState() => _PointsPageState();
}

class _PointsPageState extends State<PointsPage> {
  late Future<List<PointsRecord>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppProvider>().pointsRecordsOf(widget.member.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('积分明细'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.amber, Color(0xFFFF8F00)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text('当前积分', style: TextStyle(color: Colors.white, fontSize: 14)),
                const SizedBox(height: 8),
                Text('${widget.member.points}',
                    style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<PointsRecord>>(
              future: _future,
              builder: (_, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                if (snap.data!.isEmpty) return const EmptyView(text: '还没有积分记录');
                return ListView.builder(
                  itemCount: snap.data!.length,
                  itemBuilder: (_, i) {
                    final r = snap.data![i];
                    final isGain = r.change > 0;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isGain ? Colors.green.shade100 : Colors.red.shade100,
                        child: Icon(isGain ? Icons.add : Icons.remove,
                            color: isGain ? AppColors.success : AppColors.danger),
                      ),
                      title: Text(r.reason),
                      subtitle: Text(r.createdAt.substring(0, 16)),
                      trailing: Text(
                        '${isGain ? '+' : ''}${r.change}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isGain ? AppColors.success : AppColors.danger,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
