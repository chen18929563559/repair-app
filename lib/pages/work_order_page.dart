/// ============================================================
/// 开单收银页：拍照OCR识别车牌 -> 匹配会员 -> 添加维修项目 -> 模拟支付结算
/// ============================================================
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/plate_recognition_service.dart';
import '../widgets/common.dart';

class WorkOrderPage extends StatefulWidget {
  const WorkOrderPage({super.key});

  @override
  State<WorkOrderPage> createState() => _WorkOrderPageState();
}

class _WorkOrderPageState extends State<WorkOrderPage> {
  final _plateCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final List<RepairItem> _items = [];
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  Member? _matchedMember;
  bool _recognizing = false;
  String? _ocrMessage;

  final _plateService = PlateRecognitionService();

  @override
  void dispose() {
    _plateService.dispose();
    super.dispose();
  }

  /// 拍照识别车牌
  Future<void> _pickAndRecognize(ImageSource source) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: source, imageQuality: 80);
    if (xFile == null) return;
    setState(() {
      _recognizing = true;
      _ocrMessage = '正在识别车牌...';
    });
    final plate = await _plateService.recognize(xFile.path);
    setState(() {
      _recognizing = false;
      if (plate != null) {
        _plateCtrl.text = plate;
        _ocrMessage = '识别成功：$plate（可手动修改）';
        _lookupMember(plate);
      } else {
        _ocrMessage = '未识别到车牌，请手动输入';
      }
    });
  }

  /// 按车牌匹配会员
  Future<void> _lookupMember(String plate) async {
    if (plate.trim().isEmpty) return;
    final member = await context.read<AppProvider>().findMemberByPlate(plate.trim());
    if (mounted) {
      setState(() => _matchedMember = member);
      if (member == null) showToast(context, '未找到绑定该车牌的会员，将按散客开单');
    }
  }

  /// 添加维修项目
  void _addItem() {
    final name = _nameCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (name.isEmpty || price <= 0) {
      showToast(context, '请填写项目名称和金额');
      return;
    }
    setState(() {
      _items.add(RepairItem(name: name, price: price));
      _nameCtrl.clear();
      _priceCtrl.clear();
    });
  }

  double get _total => _items.fold(0, (sum, item) => sum + item.price);

  /// 结算 -> 支付弹窗
  void _checkout() {
    if (_plateCtrl.text.trim().isEmpty) {
      showToast(context, '请输入或识别车牌号');
      return;
    }
    if (_items.isEmpty) {
      showToast(context, '请添加至少一个维修项目');
      return;
    }
    if (_matchedMember == null) {
      showToast(context, '该车牌未绑定会员，请先在会员管理中添加车辆');
      return;
    }
    _showPaymentDialog();
  }

  void _showPaymentDialog() {
    String method = '微信';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('确认支付'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('应付金额', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(money(_total), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.accent)),
              const SizedBox(height: 20),
              const Text('选择支付方式（模拟支付，不产生真实扣款）', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 10),
              for (final m in ['微信', '支付宝', '现金'])
                RadioListTile<String>(
                  title: Text(m),
                  value: m,
                  groupValue: method,
                  onChanged: (v) => setDialogState(() => method = v!),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            ElevatedButton(
              onPressed: () async {
                final provider = context.read<AppProvider>();
                final now = DateTime.now().toIso8601String();
                final order = WorkOrder(
                  memberId: _matchedMember!.id,
                  plate: _plateCtrl.text.trim().toUpperCase(),
                  items: jsonEncode(_items.map((e) => e.toJson()).toList()),
                  totalAmount: _total,
                  paymentMethod: method,
                  status: '待结算',
                  note: _noteCtrl.text.trim(),
                  createdAt: now,
                );
                final orderId = await provider.createOrder(order);
                await provider.settleOrder(orderId, _matchedMember!.id!, _total, method);
                if (ctx.mounted) Navigator.pop(ctx);
                _resetForm();
                if (mounted) {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('支付成功'),
                      content: Text('已收款 ${money(_total)}\n本次获得 ${_total.floor()} 积分（模拟支付）'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('知道了')),
                      ],
                    ),
                  );
                }
              },
              child: const Text('确认支付'),
            ),
          ],
        ),
      ),
    );
  }

  void _resetForm() {
    setState(() {
      _plateCtrl.clear();
      _noteCtrl.clear();
      _items.clear();
      _matchedMember = null;
      _ocrMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        // 车牌输入 + 拍照识别
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('车牌号', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _plateCtrl,
                      onChanged: (v) => _lookupMember(v),
                      decoration: const InputDecoration(
                        hintText: '如 粤B12345',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.numbers),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _recognizing ? null : () => _pickAndRecognize(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('拍照'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _recognizing ? null : () => _pickAndRecognize(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('相册'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    ),
                  ),
                ],
              ),
              if (_recognizing) const Padding(
                padding: EdgeInsets.only(top: 10),
                child: LinearProgressIndicator(),
              ),
              if (_ocrMessage != null) Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_ocrMessage!, style: const TextStyle(fontSize: 12, color: AppColors.primary)),
              ),
              if (_matchedMember != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.success, size: 18),
                      const SizedBox(width: 6),
                      Text('已匹配会员：${_matchedMember!.name}（积分 ${_matchedMember!.points}）',
                          style: const TextStyle(fontSize: 13, color: AppColors.success)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 添加维修项目
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('维修项目', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(hintText: '项目名称', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '金额', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add),
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_items.isEmpty)
                const Text('尚未添加项目', style: TextStyle(color: Colors.grey, fontSize: 13))
              else
                Column(
                  children: _items.asMap().entries.map((e) {
                    final i = e.key;
                    final item = e.value;
                    return ListTile(
                      dense: true,
                      title: Text(item.name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(money(item.price), style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                            onPressed: () => setState(() => _items.removeAt(i)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('合计', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(money(_total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.accent)),
                ],
              ),
            ],
          ),
        ),

        // 备注
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('备注（选填）', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(hintText: '如：更换机油机滤，检查刹车', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: PrimaryButton(text: '结 算（模拟支付）', onPressed: _checkout, color: AppColors.accent),
        ),

        // 今日工单列表
        if (provider.orders.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('最近工单', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ...provider.orders.take(5).map((o) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.receipt, color: AppColors.primary),
              title: Text('${o.plate} · ${money(o.totalAmount)}'),
              subtitle: Text('${o.createdAt.substring(0, 16)} · ${o.status}'),
              trailing: Chip(
                label: Text(o.status, style: const TextStyle(fontSize: 11, color: Colors.white)),
                backgroundColor: o.status == '已结算' ? AppColors.success : Colors.grey,
              ),
            ),
          )),
        ],
      ],
    );
  }
}
