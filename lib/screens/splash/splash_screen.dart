import 'dart:io';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/notification.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/apis/services/user_info.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/core/reading_widgets.dart';
import 'package:sprit/providers/fcm_token.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/library_section_order.dart';
import 'package:sprit/providers/selected_book.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/providers/user_info.dart';

Future<String?> _getFcmTokenSafely() async {
  // Firebase가 아직이면 초기화 (플리스트 방식 가정; FlutterFire options 쓰면 그 코드대로)
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }

  await FirebaseMessaging.instance.setAutoInitEnabled(true);

  // iOS는 권한 + APNs 토큰 준비까지 대기
  if (Platform.isIOS) {
    await FirebaseMessaging.instance
        .requestPermission(alert: true, badge: true, sound: true);

    // APNs 토큰 대기 (최대 ~6초)
    String? apns;
    for (int i = 0; i < 30; i++) {
      apns = await FirebaseMessaging.instance.getAPNSToken();
      if (apns != null) break;
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (apns == null) {
      // 아직 준비 전이면 null 반환(크래시 방지). 나중에 onTokenRefresh에서 받아도 됨.
      return null;
    }
  }

  try {
    return await FirebaseMessaging.instance.getToken();
  } on FirebaseException catch (e) {
    // 혹시라도 타이밍 이슈로 한 번 더 막히면 안전하게 무시
    if (e.plugin == 'firebase_messaging' && e.code == 'apns-token-not-set') {
      return null;
    }
    rethrow;
  }
}

Future<void> _checkTrackingPermission() async {
  if (await AppTrackingTransparency.trackingAuthorizationStatus ==
      TrackingStatus.notDetermined) {
    // Wait for dialog popping animation
    await Future.delayed(const Duration(milliseconds: 200));
    // Request system's tracking authorization dialog
    await AppTrackingTransparency.requestTrackingAuthorization();
  }
}

Future<void> registerFcmToken(String fcmToken) async {
  try {
    await NotificationService.registerFcmToken(fcmToken);
  } catch (e) {
    // 에러 처리
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    if (!mounted) return;
    await _checkTrackingPermission();
    if (!mounted) return;
    await Future.wait([
      context.read<LibrarySectionOrderState>().loadOrderFromPrefs(),
      context.read<LibraryBookListState>().loadBookStateFromPrefs(),
    ]);
    if (!mounted) return;
    final fcmToken = await _getFcmTokenSafely();
    if (!mounted) return;
    if (fcmToken != null) {
      context.read<FcmTokenState>().updateFcmToken(fcmToken);
    }
    const storage = FlutterSecureStorage();
    final accessToken = await storage.read(key: "access_token");
    if (!mounted) return;
    if (accessToken == null) {
      ReadingWidgets.account(null);
      Navigator.pushReplacementNamed(context, RouteName.login);
      return;
    }
    try {
      final userInfo = await UserInfoService.getUserInfo();
      if (!mounted) return;
      if (userInfo != null) {
        context.read<UserInfoState>().updateUserInfo(userInfo);
      }
    } catch (_) {
      if (mounted) Navigator.pushReplacementNamed(context, RouteName.login);
      return;
    }
    await registerFcmToken(fcmToken ?? '');
    final record = await RecordService.getNotEndedRecord();
    if (!mounted) return;

    final hasRecord = record.recordUuid.isNotEmpty;
    final createdAt = DateTime.tryParse(record.createdAt);
    final elapsed = createdAt == null
        ? Duration.zero
        : DateTime.now().difference(createdAt);
    TimerCheckpoint? checkpoint;
    final resume = hasRecord && elapsed.inHours < 24;
    if (resume) {
      context.read<SelectedRecordInfoState>().updateSelectedRecord(record);
      final book = await BookInfoService.getBookInfoByUuid(record.bookUuid);
      if (!mounted) return;
      context.read<SelectedBookInfoState>().updateSelectedBookUuid(book);
      checkpoint = await ReadingWidgets.restore(record.recordUuid);
    } else {
      ReadingWidgets.end();
    }
    if (!resume && hasRecord) {
      try {
        await RecordService.deleteRecord(record.recordUuid);
      } catch (_) {
        // A failed cleanup should not block opening the home screen.
      }
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, RouteName.home);
    if (resume) {
      Navigator.pushNamed(context, RouteName.readTimer,
          arguments:
              checkpoint ?? (elapsed.isNegative ? Duration.zero : elapsed));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Image.asset(
          'assets/images/launch_animation.gif',
          width: Scaler.width(0.5, context),
        ),
      ),
    );
  }
}
