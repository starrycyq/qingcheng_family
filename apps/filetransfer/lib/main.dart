import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import 'state/filetransfer_state.dart';
import 'screens/address_screen.dart';
import 'screens/files_screen.dart';
import 'screens/send_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.filetransfer');

  final state = FileTransferState();
  await state.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'flame'),
        ),
        ChangeNotifierProvider.value(value: state),
      ],
      child: const QingChengFileTransferApp(),
    ),
  );
}

class QingChengFileTransferApp extends StatelessWidget {
  const QingChengFileTransferApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '文件传输助手',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: QBaseAppMainScreen(
        screens: const [
          AddressScreen(),
          FilesScreen(),
          SendScreen(),
        ],
        navItems: const [
          QNavItem(
            label: '地址',
            icon: Icons.near_me_outlined,
            activeIcon: Icons.near_me_rounded,
          ),
          QNavItem(
            label: '接收',
            icon: Icons.download_outlined,
            activeIcon: Icons.download_rounded,
          ),
          QNavItem(
            label: '发送',
            icon: Icons.upload_outlined,
            activeIcon: Icons.upload_rounded,
          ),
        ],
      ),
    );
  }
}
