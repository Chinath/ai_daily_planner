# AI Daily Planner

一个面向 iOS 的 Flutter 深色极简科技风日程规划 App 骨架，包含：

- Riverpod 状态管理
- GoRouter 路由
- Bottom Navigation
- 首页、日历页、打卡页
- 模块化企业级目录结构
- 响应式布局与动画过渡

## 目录结构

```text
lib/
  main.dart
  src/
    app.dart
    core/
      constants/
      router/
      theme/
      utils/
    shared/
      widgets/
    features/
      shell/
      home/
      calendar/
      check_in/
```

## 运行

如果当前目录还没有原生平台壳：

```bash
flutter create --platforms=ios,android .
```

然后安装依赖并运行：

```bash
flutter pub get
flutter run
```
