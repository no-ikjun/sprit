import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprit/apis/services/notification.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/core/util/logger.dart';
import 'package:sprit/providers/fcm_token.dart';
import 'package:sprit/providers/library_section_order.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_alert.dart';

class LogoutConfirm extends SystemAlert {
  const LogoutConfirm({super.key});

  @override
  String get alertTitle => '로그아웃';
  @override
  String get alertMessage => usesUIKit ? '이 기기에서 로그아웃할까요?' : '정말로 로그아웃 하시겠습니까?';

  @override
  String get confirmLabel => '로그아웃';
  @override
  bool get cancellable => true;
  @override
  bool get destructive => !usesUIKit;
  @override
  Future<void> confirm(BuildContext context) async {
    try {
      final user = context.read<UserInfoState>();
      final sections = context.read<LibrarySectionOrderState>();
      final books = context.read<LibraryBookListState>();
      AppLogger.info('logout');
      // FCM 토큰 삭제 (토큰 삭제 전에 먼저 수행)
      try {
        await NotificationService.deleteFcmToken(
          context.read<FcmTokenState>().fcmToken,
        );
      } catch (e) {
        // FCM 토큰 삭제 실패해도 무시하고 진행
        AppLogger.warning('FCM 토큰 삭제 실패 (무시): $e');
      }
      //access token 삭제
      const storage = FlutterSecureStorage();
      await storage.deleteAll();
      //provider 초기화
      user.removeUserInfo();
      sections.removeSectionOrder();
      books.removeLibraryBookState();
      //shared preference 초기화
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      //로그인 화면으로 이동
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      }
    } catch (e) {
      AppLogger.error('로그아웃 실패', e, StackTrace.current);
      // 에러가 발생해도 로그인 화면으로 이동
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          height: 22,
        ),
        Text(
          alertTitle,
          style: TextStyles.notificationConfirmModalTitleStyle,
        ),
        const SizedBox(
          height: 14,
        ),
        Text(
          alertMessage,
          style: TextStyles.notificationConfirmModalDescriptionStyle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(
          height: 20,
        ),
        SizedBox(
          width: Scaler.width(0.85, context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomButton(
                role: ButtonRole.secondary,
                width: Scaler.width(0.8, context) * 0.5 - 5,
                height: 50,
                color: ColorSet.lightGrey,
                borderColor: ColorSet.lightGrey,
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  '취소',
                  style: TextStyles.buttonLabelStyle,
                ),
              ),
              CustomButton(
                width: Scaler.width(0.8, context) * 0.5 - 5,
                height: 50,
                onPressed: () => confirm(context),
                child: const Text('로그아웃', style: TextStyles.buttonLabelStyle),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
