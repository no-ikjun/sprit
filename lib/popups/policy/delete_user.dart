import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/popups/policy/logout.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/notification.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/providers/fcm_token.dart';
import 'package:sprit/providers/library_section_order.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_alert.dart';

class DeleteUser extends SystemAlert {
  const DeleteUser({super.key});

  @override
  String get alertTitle => usesUIKit ? '회원 탈퇴' : '회원탈퇴';
  @override
  String get alertMessage => usesUIKit
      ? '현재 앱에서는 계정을 삭제할 수 없어요. 이 기기에서 로그아웃하면 기기에 저장된 설정만 지워지고 계정과 독서 기록은 유지돼요.'
      : '정말로 탈퇴하시겠습니까?';

  @override
  String get confirmLabel => usesUIKit ? '기기에서 로그아웃' : '탈퇴';
  @override
  bool get cancellable => true;
  @override
  bool get destructive => true;
  @override
  Future<void> confirm(BuildContext context) async {
    if (usesUIKit) {
      await const LogoutConfirm().confirm(context);
      return;
    }
    AmplitudeService().logEvent(
      AmplitudeEvent.profileDeleteConfirm,
      properties: {
        'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      },
    );
    final token = context.read<FcmTokenState>().fcmToken;
    //access token 삭제
    const storage = FlutterSecureStorage();
    storage.deleteAll();
    //provider 초기화
    context.read<UserInfoState>().removeUserInfo();
    context.read<LibrarySectionOrderState>().removeSectionOrder();
    context.read<LibraryBookListState>().removeLibraryBookState();
    //shared preference 초기화
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
    //fcm token 삭제
    await NotificationService.deleteFcmToken(token);
    if (!context.mounted) return;
    //로그인 화면으로 이동
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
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
                role: ButtonRole.destructive,
                width: Scaler.width(0.8, context) * 0.5 - 5,
                height: 50,
                color: ColorSet.red.withValues(alpha: 0.7),
                borderColor: ColorSet.red.withValues(alpha: 0.2),
                onPressed: () => confirm(context),
                child: Text(
                  confirmLabel,
                  style: TextStyles.buttonLabelStyle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
