# 味记·TasteLog

极简个人美食记录工具 - 记录每一份烟火味，留存自己的烹饪时光

## 功能特点

- 🍳 **菜品记录**：记录自己做过的菜、规划计划要做的菜
- 📸 **图片管理**：支持拍照或从相册选择，最多9张图片
- 🌙 **深色模式**：支持浅色/深色/跟随系统主题
- 💾 **离线可用**：所有数据本地存储，无需网络
- 🔒 **隐私安全**：无网络交互，数据仅存于本地

## 技术栈

- Flutter 3.x
- Hive (本地存储)
- Provider (状态管理)
- image_picker (图片选择)
- flutter_screenutil (屏幕适配)

## 开始使用

1. 安装依赖：
```bash
flutter pub get
```

2. 运行应用：
```bash
flutter run
```

3. 构建 APK：
```bash
flutter build apk --release
```

## 项目结构

```
lib/
├── main.dart          # 应用入口
├── app.dart           # 主应用框架
├── models/            # 数据模型
│   ├── recipe.dart
│   └── recipe.g.dart
├── providers/         # 状态管理
│   ├── app_provider.dart
│   ├── recipe_provider.dart
│   └── theme_provider.dart
├── pages/             # 页面
│   ├── home_page.dart
│   ├── add_recipe_page.dart
│   ├── recipe_detail_page.dart
│   └── mine_page.dart
├── services/          # 服务
│   └── storage_service.dart
└── widgets/           # 组件
    ├── empty_state.dart
    ├── image_picker_widget.dart
    └── recipe_card.dart
```

## 版本

- 1.0.0 - 初始版本
