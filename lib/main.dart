import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/farm_list_screen.dart';
import 'state/farm_list_controller.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.white,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  runApp(const CollectionDetailApp());
}

class CollectionDetailApp extends StatefulWidget {
  const CollectionDetailApp({super.key});

  @override
  State<CollectionDetailApp> createState() => _CollectionDetailAppState();
}

class _CollectionDetailAppState extends State<CollectionDetailApp> {
  /// 全局唯一的养殖场列表控制器
  final FarmListController _farmListController = FarmListController();

  @override
  void dispose() {
    _farmListController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '收集详情',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // 首页：养殖场列表
      home: FarmListScreen(controller: _farmListController),
    );
  }
}
