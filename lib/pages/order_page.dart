/// ============================================================
/// 我的订单页：商城订单列表
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的订单'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: provider.shopOrders.isEmpty
          ? const EmptyView(text: '还没有商城订单')
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.shopOrders.length,
              itemBuilder: (_, i) {
                final o = provider.shopOrders[i];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.shopping_bag, color: AppColors.primary),
                    title: Text('${o.productName} ×${o.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${o.createdAt.substring(0, 16)} · ${o.paymentMethod}'),
                    trailing: Text(
                      o.pointsUsed > 0 ? '${o.pointsUsed} 积分' : money(o.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
