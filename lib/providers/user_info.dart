import 'package:flutter/material.dart';
import 'package:sprit/apis/services/user_info.dart';
import 'package:sprit/core/reading_widgets.dart';

class UserInfoState with ChangeNotifier {
  static const _empty = UserInfo(
    userUuid: '',
    userNickname: '',
    registerType: '',
  );
  UserInfo _userInfo = _empty;
  UserInfo get userInfo => _userInfo;

  void updateUserInfo(UserInfo userInfo) {
    ReadingWidgets.account(userInfo.userUuid.isEmpty ? null : userInfo.userUuid);
    _userInfo = userInfo;
    notifyListeners();
  }

  void updateNickname(String nickname) {
    _userInfo = UserInfo(
      userUuid: _userInfo.userUuid,
      userNickname: nickname,
      registerType: _userInfo.registerType,
    );
    notifyListeners();
  }

  void removeUserInfo() => updateUserInfo(_empty);
}
