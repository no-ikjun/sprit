import 'package:flutter/foundation.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:sprit/core/network/api_client.dart';

class KakaoService {
  static Future<OAuthToken?> authorize() async {
    if (await isKakaoTalkInstalled()) {
      try {
        return await UserApi.instance.loginWithKakaoTalk();
      } catch (_) {
        // Fall back to the account flow when the app cannot sign in.
      }
    }
    try {
      return await UserApi.instance.loginWithKakaoAccount();
    } catch (_) {
      return null;
    }
  }

  static Future<String> kakaoLogin(
    OAuthToken authToken,
  ) async {
    final dio = ApiClient.instance.dio;
    try {
      final response = await dio.post('/auth/login/kakao', data: {
        'access_token': authToken.accessToken,
        'refresh_token': authToken.refreshToken,
        'expires_at': authToken.expiresAt.toString(),
        'refresh_token_expires_at': authToken.refreshTokenExpiresAt.toString(),
        'id_token': authToken.idToken,
      });
      if (response.statusCode == 201) {
        return response.data['access_token'];
      } else {
        debugPrint('카카오 로그인 요청 실패');
      }
    } catch (e) {
      debugPrint('카카오 로그인 요청 실패 $e');
    }
    return '';
  }
}
