import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/follow.dart';
import 'package:sprit/apis/services/profile.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/core/util/logger.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/social/widgets/follow_button.dart';
import 'package:sprit/widgets/scalable_inkwell.dart';

class ProfileWidget extends StatefulWidget {
  final ProfileInfo profileInfo;

  final bool knownFollowing;
  const ProfileWidget(
      {super.key, required this.profileInfo, this.knownFollowing = false});

  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget>
    with AutomaticKeepAliveClientMixin {
  // Retain an unfollowed row for a possible re-follow until the list refreshes.
  @override
  bool get wantKeepAlive =>
      _busy || (widget.knownFollowing && _following == false);
  bool? _following;
  bool _busy = false;
  String get _viewer => context.read<UserInfoState>().userInfo.userUuid;
  String get _target => widget.profileInfo.userUuid;

  @override
  void initState() {
    super.initState();
    if (_viewer == _target) return;
    if (widget.knownFollowing) {
      _following = true;
    } else {
      _update(check: true);
    }
  }

  Future<void> _update({bool check = false}) async {
    if (_busy || _viewer == _target) return;
    setState(() => _busy = true);
    updateKeepAlive();
    try {
      final bool next;
      if (check) {
        next = await FollowService.checkFollowing(_viewer, _target);
      } else {
        final action =
            _following == true ? FollowService.unfollow : FollowService.follow;
        await action(_viewer, _target);
        next = _following != true;
      }
      if (mounted) setState(() => _following = next);
    } catch (e) {
      AppLogger.error('팔로우 상태 처리 실패', e);
      if (mounted && !check) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('팔로우 상태를 변경하지 못했어요. 다시 시도해주세요.')));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        updateKeepAlive();
      }
    }
  }

  Widget _action() {
    if (_busy) {
      return const SizedBox(
          width: 78, height: 44, child: Center(child: PlatformSpinner()));
    }
    if (_following == null) {
      return usesUIKit
          ? NativeButton(
              title: '다시 시도',
              width: 84,
              plain: true,
              foregroundColor: ColorSet.textAction,
              onPressed: () => _update(check: true))
          : TextButton(
              onPressed: () => _update(check: true),
              child: const Text('다시 시도'));
    }
    return FollowButton(isFollowing: _following!, onPressed: _update);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final profile = widget.profileInfo;
    final size = usesUIKit ? 48.0 : 50.0;
    Widget fallback() => SvgPicture.asset('assets/images/default_profile.svg',
        width: size, height: size);
    return Center(
      child: Container(
        width: Scaler.width(.85, context),
        padding: usesUIKit
            ? const EdgeInsets.symmetric(vertical: 17)
            : const EdgeInsets.only(top: 12),
        decoration: usesUIKit
            ? const BoxDecoration(
                border: Border(
                    bottom:
                        BorderSide(color: ColorSet.borderSubtle, width: .5)))
            : null,
        child: Row(children: [
          Expanded(
              child: ScalableInkWell(
            onTap: () => Navigator.pushNamed(
                context, RouteName.userProfileScreen,
                arguments: _target),
            child: Row(children: [
              ClipOval(
                  child: profile.image.isEmpty
                      ? fallback()
                      : Image.network(
                          'https://d3ob3cint7tr3s.cloudfront.net/${profile.image}',
                          width: size,
                          height: size,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => fallback())),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(profile.nickname,
                        style: TextStyles.followNicknameStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (profile.description.isNotEmpty)
                      Text(profile.description,
                          style: TextStyles.followRecordStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ])),
            ]),
          )),
          if (_viewer != _target) ...[const SizedBox(width: 8), _action()],
        ]),
      ),
    );
  }
}
