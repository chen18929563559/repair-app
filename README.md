# 汽修会员管家 · 手机 App 源码

一套 Flutter 代码，包含：账号登录、会员管理、车辆档案、**拍照 OCR 识别车牌开单**、工单结算、**模拟支付**、积分累计与兑换、商城、订单、**本地模拟在线客服**、首页数据看板。数据全部保存在手机本地 SQLite 数据库。

---

## 一、项目结构

```
APP开发/
├── lib/
│   ├── main.dart                       # App 入口 + 登录门禁
│   ├── models/models.dart              # 所有数据模型（会员/车辆/工单/商品/订单/积分/消息）
│   ├── db/database_helper.dart         # SQLite 本地数据库 + 事务（结算/兑换）
│   ├── providers/app_provider.dart     # 全局状态管理（登录/数据/业务）
│   ├── services/
│   │   ├── plate_recognition_service.dart  # 车牌 OCR 识别（Google ML Kit 离线）
│   │   └── chat_service.dart               # 客服话术库
│   ├── widgets/common.dart             # 通用组件 + 主题色
│   └── pages/                          # 全部页面
│       ├── login_page.dart             # 登录/注册
│       ├── home_page.dart              # 首页看板 + 底部导航
│       ├── member_page.dart            # 会员列表
│       ├── member_detail_page.dart     # 会员详情 + 车辆
│       ├── work_order_page.dart        # 开单 + OCR + 模拟支付
│       ├── points_page.dart            # 积分明细
│       ├── shop_page.dart              # 积分商城
│       ├── order_page.dart             # 商城订单
│       ├── chat_page.dart              # 在线客服
│       └── profile_page.dart           # 个人中心
├── android/app/src/main/AndroidManifest.xml  # 安卓权限配置
├── ios/Runner/Info.plist                # 苹果权限配置
├── assets/images/                       # 图片资源目录（当前用 emoji，可留空）
├── pubspec.yaml                         # 依赖配置
├── tools/                               # 打包/扫码辅助脚本
├── .github/workflows/build_apk.yml      # 云端自动构建 APK
└── 打包与扫码下载指南.md                # 详细操作说明（先看这个）
```

## 二、功能说明

| 功能 | 说明 |
|---|---|
| 账号登录/注册 | 本地账号，密码存 SQLite，重启 App 保持登录 |
| 会员管理 | 新增/编辑/搜索会员，查看累计消费与积分 |
| 车辆档案 | 会员详情里添加绑定车辆（车牌/车型/颜色） |
| 拍照 OCR 开单 | 相机拍照或从相册选图，自动识别车牌并匹配会员；识别不准可手动改 |
| 工单结算 | 添加维修项目与金额，模拟支付（微信/支付宝/现金） |
| 积分 | 消费 1 元送 1 积分，可查看流水，积分不足不能兑换 |
| 商城/订单 | 6 种种子商品，支持积分兑换与现金购买 |
| 在线客服 | 关键词自动回复 + 常见问题快捷按钮，全本地无需联网 |

## 三、重要说明

- **模拟支付**：支付仅演示流程，不产生真实扣款，不涉及任何商户资质。
- **本地数据**：数据存在手机本地，卸载 App 会清空。正式上线需接入服务器与真实支付。
- **OCR 模型**：Google ML Kit 中文文字识别，首次使用需联网下载模型，之后可离线。车牌识别基于正则提取，复杂场景下建议手动核对。

## 四、快速开始

请阅读同目录下的 **《打包与扫码下载指南.md》**，里面包含三种拿到 APK 的方式：
1. 本机安装 Flutter 环境打包（最可控）
2. GitHub Actions 云端免费构建（无需本地环境）
3. 生成二维码 + 局域网下载到手机测试

---

**技术栈**：Flutter 3.x · Dart 3 · SQLite(sqflite) · provider · image_picker · Google ML Kit OCR
