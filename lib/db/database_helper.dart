/// ============================================================
/// 本地数据库（SQLite via sqflite）
/// 所有会员、车辆、工单、积分、商品、订单、客服消息都存这里
/// ============================================================
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'auto_repair.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// 建表 + 初始化商城种子数据
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        points INTEGER DEFAULT 0,
        total_spent REAL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER NOT NULL,
        plate TEXT NOT NULL,
        brand TEXT DEFAULT '',
        color TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE work_orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER,
        plate TEXT NOT NULL,
        items TEXT NOT NULL,
        total_amount REAL NOT NULL,
        payment_method TEXT DEFAULT '',
        status TEXT DEFAULT '待结算',
        note TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT DEFAULT '',
        price REAL NOT NULL,
        points_price INTEGER DEFAULT 0,
        icon TEXT DEFAULT '📦',
        stock INTEGER DEFAULT 999
      )
    ''');
    await db.execute('''
      CREATE TABLE shop_orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER DEFAULT 1,
        amount REAL DEFAULT 0,
        points_used INTEGER DEFAULT 0,
        payment_method TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE points_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER NOT NULL,
        change_value INTEGER NOT NULL,
        reason TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        is_me INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // 商城默认商品（种子数据）
    final seeds = <Product>[
      Product(name: '汽车玻璃水 2L', description: '冬季防冻 -25℃，清洁挡风玻璃', price: 19.9, pointsPrice: 200, icon: '🧴'),
      Product(name: '机油滤芯', description: '适配主流车型，长效过滤', price: 39.0, pointsPrice: 390, icon: '🔧'),
      Product(name: '洗车券（1次）', description: '到店精洗一次，含内饰清洁', price: 58.0, pointsPrice: 500, icon: '🚗'),
      Product(name: '轮胎充气泵', description: '车载便携，数显胎压', price: 129.0, pointsPrice: 1200, icon: '⚙️'),
      Product(name: '车内香薰', description: '持久淡香，去除异味', price: 29.9, pointsPrice: 280, icon: '🌿'),
      Product(name: '保养代金券 ¥50', description: '保养消费满 300 可用', price: 50.0, pointsPrice: 480, icon: '🎫'),
    ];
    for (final p in seeds) {
      await db.insert('products', p.toMap());
    }
  }

  // ============ 通用查询 ============
  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await database;
    return db.query(table, orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> queryWhere(String table, String where, List<dynamic> args) async {
    final db = await database;
    return db.query(table, where: where, whereArgs: args, orderBy: 'id DESC');
  }

  Future<int> insert(String table, Map<String, dynamic> row) async {
    final db = await database;
    return db.insert(table, row);
  }

  Future<int> update(String table, Map<String, dynamic> row, int id) async {
    final db = await database;
    return db.update(table, row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, int id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  /// 统计数量
  Future<int> count(String table, {String? where, List<dynamic>? args}) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM $table ${where != null ? 'WHERE $where' : ''}',
      args,
    );
    return result.first['c'] as int;
  }

  /// 今日某表数量（按 created_at 字符串前缀判断）
  Future<int> countToday(String table, String todayPrefix) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM $table WHERE created_at LIKE ?',
      ['$todayPrefix%'],
    );
    return result.first['c'] as int;
  }

  /// 今日营收（已结算工单金额之和）
  Future<double> todayRevenue(String todayPrefix) async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(total_amount),0) AS s FROM work_orders WHERE status='已结算' AND created_at LIKE ?",
      ['$todayPrefix%'],
    );
    return (result.first['s'] as num?)?.toDouble() ?? 0;
  }

  /// 事务：结算工单（更新工单 + 加积分 + 写积分流水 + 更新会员累计消费）
  Future<void> settleOrder({
    required int orderId,
    required int memberId,
    required double amount,
    required String method,
    required String now,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1) 更新工单状态
      await txn.update(
        'work_orders',
        {'status': '已结算', 'payment_method': method},
        where: 'id = ?',
        whereArgs: [orderId],
      );

      // 2) 读取会员当前积分与累计消费
      final rows = await txn.query('members', where: 'id = ?', whereArgs: [memberId]);
      if (rows.isEmpty) return;
      final member = Member.fromMap(rows.first);

      // 3) 消费 1 元送 1 积分（向下取整）
      final earned = amount.floor();
      final newPoints = member.points + earned;
      final newTotal = member.totalSpent + amount;

      await txn.update(
        'members',
        {'points': newPoints, 'total_spent': newTotal},
        where: 'id = ?',
        whereArgs: [memberId],
      );

      // 4) 写积分流水
      await txn.insert('points_records', {
        'member_id': memberId,
        'change_value': earned,
        'reason': '消费 ¥${amount.toStringAsFixed(2)} 获得积分',
        'created_at': now,
      });
    });
  }

  /// 事务：积分兑换商品（扣积分 + 写流水 + 写订单）
  Future<bool> redeemWithPoints({
    required int memberId,
    required Product product,
    required int pointsPrice,
    required String now,
  }) async {
    final db = await database;
    return await db.transaction((txn) async {
      final rows = await txn.query('members', where: 'id = ?', whereArgs: [memberId]);
      if (rows.isEmpty) return false;
      final member = Member.fromMap(rows.first);
      if (member.points < pointsPrice) return false; // 积分不足

      await txn.update(
        'members',
        {'points': member.points - pointsPrice},
        where: 'id = ?',
        whereArgs: [memberId],
      );
      await txn.insert('points_records', {
        'member_id': memberId,
        'change_value': -pointsPrice,
        'reason': '积分兑换：${product.name}',
        'created_at': now,
      });
      await txn.insert('shop_orders', {
        'product_id': product.id,
        'product_name': product.name,
        'quantity': 1,
        'amount': 0,
        'points_used': pointsPrice,
        'payment_method': '积分兑换',
        'created_at': now,
      });
      return true;
    });
  }
}
