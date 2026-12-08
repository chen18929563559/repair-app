/// ============================================================
/// 积分商城页：商品列表、积分兑换 / 现金购买
/// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';
import 'order_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  /// 弹出商品详情与兑换方式选择
  void _openProduct(BuildContext context, Product p) {
    final provider = context.read<AppProvider>();
    final member = provider.members.isNotEmpty ? provider.members.first : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.icon, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 8),
            Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(p.description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('现金 ${money(p.price)}', style: const TextStyle(fontSize: 16, color: AppColors.primary)),
                if (p.pointsPrice > 0)
                  Text('${p.pointsPrice} 积分', style: const TextStyle(fontSize: 16, color: Colors.amber)),
              ],
            ),
            const SizedBox(height: 24),
            if (p.pointsPrice > 0)
              PrimaryButton(
                text: '积分兑换',
                color: Colors.amber,
                onPressed: () async {
                  if (member == null) {
                    showToast(context, '请先添加会员');
                    return;
                  }
                  final ok = await provider.redeem(p);
                  if (!mounted) return;
                  Navigator.pop(context);
                  showToast(context, ok ? '兑换成功，请在订单页查看' : '积分不足，无法兑换');
                },
              ),
            const SizedBox(height: 10),
            PrimaryButton(
              text: '现金购买（模拟支付）',
              onPressed: () async {
                await provider.buyWithCash(p, '微信');
                if (!mounted) return;
                Navigator.pop(context);
                showToast(context, '购买成功，请在订单页查看');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      body: Column(
        children: [
          // 顶部积分横幅
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.amber, Color(0xFFFF8F00)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('我的可用积分', style: TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
                Text(
                  '${provider.members.isNotEmpty ? provider.members.first.points : 0} 分',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('精选商品', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderPage())),
                  icon: const Icon(Icons.receipt_long, size: 18),
                  label: const Text('我的订单'),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: provider.products.length,
              itemBuilder: (_, i) {
                final p = provider.products[i];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: InkWell(
                    onTap: () => _openProduct(context, p),
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.06),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                            ),
                            child: Center(child: Text(p.icon, style: const TextStyle(fontSize: 56))),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(money(p.price), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                              if (p.pointsPrice > 0)
                                Text('或 ${p.pointsPrice} 积分', style: const TextStyle(color: Colors.amber, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
