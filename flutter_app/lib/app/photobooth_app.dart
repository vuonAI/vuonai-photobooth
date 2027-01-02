import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../features/booth/booth_home.dart';

class PhotoboothApp extends StatefulWidget {
  const PhotoboothApp({super.key});

  @override
  State<PhotoboothApp> createState() => _PhotoboothAppState();
}

class _PhotoboothAppState extends State<PhotoboothApp> {
  List<CameraDescription> cameras = const [];

  @override
  void initState() {
    super.initState();
    availableCameras().then((value) {
      if (mounted) setState(() => cameras = value);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xffe2ae48);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nhật Báo Kỷ Niệm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xff0a0908),
        colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Oswald',
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48, 56), textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52), textStyle: const TextStyle(fontSize: 16))),
        cardTheme: CardThemeData(color: const Color(0xff171512), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xff57472a)))),
      ),
      home: BoothHome(cameras: cameras, isAndroid: Platform.isAndroid),
    );
  }
}
