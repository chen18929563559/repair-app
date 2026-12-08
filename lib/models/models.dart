/// ============================================================
/// 数据模型集合（所有表对应的 Dart 类）
/// 每个模型提供 toMap / fromMap，方便与 SQLite 相互转换
/// ============================================================

/// 用户账号
class AppUser {
  final int? id;
  final String username;
  final String password; // 本地测试版明文存储，正式版应加密
  final String createdAt;

  AppUser({this.id, required this.username, required this.password, required this.createdAt});

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'password': password,
        'created_at': createdAt,
      };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: m['id'] as int?,
        username: m['username'] as String,
        password: m['password'] as String,
        createdAt: m['created_at'] as String,
      );
}

/// 会员
class Member {
  final int? id;
  final String name;
  final String phone;
  final int points; // 当前积分
  final double totalSpent; // 累计消费
  final String createdAt;

  Member({
    this.id,
    required this.name,
    required this.phone,
    this.points = 0,
    this.totalSpent = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'points': points,
        'total_spent': totalSpent,
        'created_at': createdAt,
      };

  factory Member.fromMap(Map<String, dynamic> m) => Member(
        id: m['id'] as int?,
        name: m['name'] as String,
        phone: m['phone'] as String,
        points: (m['points'] as num?)?.toInt() ?? 0,
        totalSpent: (m['total_spent'] as num?)?.toDouble() ?? 0,
        createdAt: m['created_at'] as String,
      );

  Member copyWith({int? points, double? totalSpent}) => Member(
        id: id,
        name: name,
        phone: phone,
        points: points ?? this.points,
        totalSpent: totalSpent ?? this.totalSpent,
        createdAt: createdAt,
      );
}

/// 车辆档案（一个会员可有多辆车）
class Vehicle {
  final int? id;
  final int memberId;
  final String plate; // 车牌号
  final String brand; // 品牌车型
  final String color; // 颜色
  final String createdAt;

  Vehicle({
    this.id,
    required this.memberId,
    required this.plate,
    this.brand = '',
    this.color = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'member_id': memberId,
        'plate': plate,
        'brand': brand,
        'color': color,
        'created_at': createdAt,
      };

  factory Vehicle.fromMap(Map<String, dynamic> m) => Vehicle(
        id: m['id'] as int?,
        memberId: m['member_id'] as int,
        plate: m['plate'] as String,
        brand: m['brand'] as String? ?? '',
        color: m['color'] as String? ?? '',
        createdAt: m['created_at'] as String,
      );
}

/// 维修工单
class WorkOrder {
  final int? id;
  final int? memberId; // 可为散客（null）
  final String plate;
  final String items; // 维修项目（JSON 字符串，含名称与金额）
  final double totalAmount;
  final String paymentMethod; // 微信/支付宝/现金
  final String status; // 待结算 / 已结算
  final String note;
  final String createdAt;

  WorkOrder({
    this.id,
    this.memberId,
    required this.plate,
    required this.items,
    required this.totalAmount,
    this.paymentMethod = '',
    this.status = '待结算',
    this.note = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'member_id': memberId,
        'plate': plate,
        'items': items,
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        'status': status,
        'note': note,
        'created_at': createdAt,
      };

  factory WorkOrder.fromMap(Map<String, dynamic> m) => WorkOrder(
        id: m['id'] as int?,
        memberId: m['member_id'] as int?,
        plate: m['plate'] as String,
        items: m['items'] as String,
        totalAmount: (m['total_amount'] as num?)?.toDouble() ?? 0,
        paymentMethod: m['payment_method'] as String? ?? '',
        status: m['status'] as String? ?? '待结算',
        note: m['note'] as String? ?? '',
        createdAt: m['created_at'] as String,
      );
}

/// 商城商品
class Product {
  final int? id;
  final String name;
  final String description;
  final double price; // 现金价
  final int pointsPrice; // 积分价（0 表示不支持积分兑换）
  final String icon; // emoji 图标，避免依赖外部图片
  final int stock;

  Product({
    this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.pointsPrice = 0,
    this.icon = '📦',
    this.stock = 999,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'points_price': pointsPrice,
        'icon': icon,
        'stock': stock,
      };

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'] as int?,
        name: m['name'] as String,
        description: m['description'] as String? ?? '',
        price: (m['price'] as num?)?.toDouble() ?? 0,
        pointsPrice: (m['points_price'] as num?)?.toInt() ?? 0,
        icon: m['icon'] as String? ?? '📦',
        stock: (m['stock'] as num?)?.toInt() ?? 999,
      );
}

/// 商城订单
class ShopOrder {
  final int? id;
  final int productId;
  final String productName;
  final int quantity;
  final double amount; // 实付现金
  final int pointsUsed; // 消耗的积分
  final String paymentMethod; // 积分兑换 / 微信 / 支付宝 / 现金
  final String createdAt;

  ShopOrder({
    this.id,
    required this.productId,
    required this.productName,
    this.quantity = 1,
    this.amount = 0,
    this.pointsUsed = 0,
    required this.paymentMethod,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'product_id': productId,
        'product_name': productName,
        'quantity': quantity,
        'amount': amount,
        'points_used': pointsUsed,
        'payment_method': paymentMethod,
        'created_at': createdAt,
      };

  factory ShopOrder.fromMap(Map<String, dynamic> m) => ShopOrder(
        id: m['id'] as int?,
        productId: m['product_id'] as int,
        productName: m['product_name'] as String,
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        pointsUsed: (m['points_used'] as num?)?.toInt() ?? 0,
        paymentMethod: m['payment_method'] as String,
        createdAt: m['created_at'] as String,
      );
}

/// 积分流水
class PointsRecord {
  final int? id;
  final int memberId;
  final int change; // 正数=获取，负数=消耗
  final String reason; // 原因说明
  final String createdAt;

  PointsRecord({
    this.id,
    required this.memberId,
    required this.change,
    required this.reason,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'member_id': memberId,
        'change_value': change,
        'reason': reason,
        'created_at': createdAt,
      };

  factory PointsRecord.fromMap(Map<String, dynamic> m) => PointsRecord(
        id: m['id'] as int?,
        memberId: m['member_id'] as int,
        change: (m['change_value'] as num?)?.toInt() ?? 0,
        reason: m['reason'] as String,
        createdAt: m['created_at'] as String,
      );
}

/// 客服聊天消息
class ChatMessage {
  final int? id;
  final String content;
  final bool isMe; // true=用户发送，false=客服回复
  final String createdAt;

  ChatMessage({
    this.id,
    required this.content,
    required this.isMe,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'content': content,
        'is_me': isMe ? 1 : 0,
        'created_at': createdAt,
      };

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
        id: m['id'] as int?,
        content: m['content'] as String,
        isMe: (m['is_me'] as int?) == 1,
        createdAt: m['created_at'] as String,
      );
}

/// 维修项目（工单内的一条明细，以 JSON 存在 work_orders.items 字段）
class RepairItem {
  final String name;
  final double price;

  RepairItem({required this.name, required this.price});

  Map<String, dynamic> toJson() => {'name': name, 'price': price};

  factory RepairItem.fromJson(Map<String, dynamic> m) => RepairItem(
        name: m['name'] as String,
        price: (m['price'] as num?)?.toDouble() ?? 0,
      );
}
