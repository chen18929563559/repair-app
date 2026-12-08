/// ============================================================
/// 全局状态管理（provider）
/// 负责：账号登录、会员/工单/积分/商城数据读取与刷新
/// ============================================================
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../models/models.dart';

class AppProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool _initialized = false;
  bool get initialized => _initialized; // 恢复登录状态是否完成

  List<Member> _members = [];
  List<Member> get members => _members;

  List<WorkOrder> _orders = [];
  List<WorkOrder> get orders => _orders;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<ShopOrder> _shopOrders = [];
  List<ShopOrder> get shopOrders => _shopOrders;

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  // 首页看板数据
  int _memberCount = 0;
  int _todayOrderCount = 0;
  double _todayRevenue = 0;
  int get memberCount => _memberCount;
  int get todayOrderCount => _todayOrderCount;
  double get todayRevenue => _todayRevenue;

  static const _userKey = 'current_username';

  /// 启动时恢复登录状态
  Future<void> restoreLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_userKey);
    if (username != null) {
      final rows = await _db.queryWhere('users', 'username = ?', [username]);
      if (rows.isNotEmpty) {
        _currentUser = AppUser.fromMap(rows.first);
        await refreshAll();
      }
    }
    _initialized = true;
    notifyListeners();
  }

  /// 注册：返回 null 表示成功，否则返回错误文案
  Future<String?> register(String username, String password) async {
    if (username.trim().isEmpty || password.trim().isEmpty) return '账号和密码不能为空';
    final exists = await _db.queryWhere('users', 'username = ?', [username.trim()]);
    if (exists.isNotEmpty) return '该账号已存在';
    await _db.insert('users', AppUser(
      username: username.trim(),
      password: password,
      createdAt: DateTime.now().toIso8601String(),
    ).toMap());
    return null;
  }

  /// 登录：返回 null 表示成功，否则返回错误文案
  Future<String?> login(String username, String password) async {
    final rows = await _db.queryWhere('users', 'username = ? AND password = ?', [username.trim(), password]);
    if (rows.isEmpty) return '账号或密码错误';
    _currentUser = AppUser.fromMap(rows.first);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, username.trim());
    await refreshAll();
    notifyListeners();
    return null;
  }

  /// 退出登录
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    _currentUser = null;
    notifyListeners();
  }

  /// 刷新所有数据
  Future<void> refreshAll() async {
    await Future.wait([
      refreshMembers(),
      refreshOrders(),
      refreshProducts(),
      refreshShopOrders(),
      refreshMessages(),
      refreshDashboard(),
    ]);
    notifyListeners();
  }

  Future<void> refreshMembers() async {
    final rows = await _db.queryAll('members');
    _members = rows.map(Member.fromMap).toList();
    notifyListeners();
  }

  Future<void> refreshOrders() async {
    final rows = await _db.queryAll('work_orders');
    _orders = rows.map(WorkOrder.fromMap).toList();
    notifyListeners();
  }

  Future<void> refreshProducts() async {
    final rows = await _db.queryAll('products');
    _products = rows.map(Product.fromMap).toList();
    notifyListeners();
  }

  Future<void> refreshShopOrders() async {
    final rows = await _db.queryAll('shop_orders');
    _shopOrders = rows.map(ShopOrder.fromMap).toList();
    notifyListeners();
  }

  Future<void> refreshMessages() async {
    final rows = await _db.queryAll('chat_messages');
    _messages = rows.map(ChatMessage.fromMap).toList();
    notifyListeners();
  }

  Future<void> refreshDashboard() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    _memberCount = await _db.count('members');
    _todayOrderCount = await _db.countToday('work_orders', today);
    _todayRevenue = await _db.todayRevenue(today);
    notifyListeners();
  }

  /// 按车牌查会员（通过车辆表关联）
  Future<Member?> findMemberByPlate(String plate) async {
    final vehicleRows = await _db.queryWhere('vehicles', 'plate = ?', [plate.toUpperCase()]);
    if (vehicleRows.isEmpty) return null;
    final memberId = vehicleRows.first['member_id'] as int;
    final memberRows = await _db.queryWhere('members', 'id = ?', [memberId]);
    if (memberRows.isEmpty) return null;
    return Member.fromMap(memberRows.first);
  }

  /// 某会员的车辆
  Future<List<Vehicle>> vehiclesOf(int memberId) async {
    final rows = await _db.queryWhere('vehicles', 'member_id = ?', [memberId]);
    return rows.map(Vehicle.fromMap).toList();
  }

  /// 某会员的积分流水
  Future<List<PointsRecord>> pointsRecordsOf(int memberId) async {
    final rows = await _db.queryWhere('points_records', 'member_id = ?', [memberId]);
    return rows.map(PointsRecord.fromMap).toList();
  }

  /// 某会员的工单
  Future<List<WorkOrder>> ordersOf(int memberId) async {
    final rows = await _db.queryWhere('work_orders', 'member_id = ?', [memberId]);
    return rows.map(WorkOrder.fromMap).toList();
  }

  /// 新增/编辑会员
  Future<int> saveMember(Member member) async {
    late final int id;
    if (member.id == null) {
      id = await _db.insert('members', member.toMap());
    } else {
      await _db.update('members', member.toMap(), member.id!);
      id = member.id!;
    }
    await refreshMembers();
    await refreshDashboard();
    return id;
  }

  /// 新增车辆
  Future<void> addVehicle(Vehicle vehicle) async {
    await _db.insert('vehicles', vehicle.toMap());
    notifyListeners();
  }

  /// 删除会员（同时删关联车辆、积分流水）
  Future<void> deleteMember(int id) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.delete('vehicles', where: 'member_id = ?', whereArgs: [id]);
      await txn.delete('points_records', where: 'member_id = ?', whereArgs: [id]);
      await txn.delete('members', where: 'id = ?', whereArgs: [id]);
    });
    await refreshMembers();
    await refreshDashboard();
  }

  /// 新建工单（状态：待结算）
  Future<int> createOrder(WorkOrder order) async {
    final id = await _db.insert('work_orders', order.toMap());
    await refreshOrders();
    await refreshDashboard();
    return id;
  }

  /// 结算工单
  Future<void> settleOrder(int orderId, int memberId, double amount, String method) async {
    final now = DateTime.now().toIso8601String();
    await _db.settleOrder(
      orderId: orderId,
      memberId: memberId,
      amount: amount,
      method: method,
      now: now,
    );
    await refreshAll();
  }

  /// 现金购买商品
  Future<void> buyWithCash(Product product, String method) async {
    final now = DateTime.now().toIso8601String();
    await _db.insert('shop_orders', ShopOrder(
      productId: product.id!,
      productName: product.name,
      quantity: 1,
      amount: product.price,
      pointsUsed: 0,
      paymentMethod: method,
      createdAt: now,
    ).toMap());
    await refreshShopOrders();
  }

  /// 积分兑换商品，返回是否成功（积分不足返回 false）
  Future<bool> redeem(Product product) async {
    if (product.id == null) return false;
    // 取当前登录用户对应的会员：本地测试版取第一个会员作为演示
    if (_members.isEmpty) return false;
    final member = _members.first;
    final ok = await _db.redeemWithPoints(
      memberId: member.id!,
      product: product,
      pointsPrice: product.pointsPrice,
      now: DateTime.now().toIso8601String(),
    );
    if (ok) await refreshAll();
    return ok;
  }

  /// 保存一条客服消息
  Future<void> saveMessage(ChatMessage message) async {
    await _db.insert('chat_messages', message.toMap());
    await refreshMessages();
  }

  /// 清空客服聊天记录
  Future<void> clearMessages() async {
    final db = await _db.database;
    await db.delete('chat_messages');
    await refreshMessages();
  }
}
