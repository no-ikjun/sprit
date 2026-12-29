import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:sprit/widgets/ios/native_control.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/apis/services/follow.dart';
import 'package:sprit/apis/services/profile.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/social/widgets/profile_widget.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';

class FollowScreen extends StatefulWidget {
  final String type;
  const FollowScreen({super.key, required this.type});

  @override
  State<FollowScreen> createState() => _FollowScreenState();
}

class _FollowScreenState extends State<FollowScreen> {
  final ScrollController _scrollController = ScrollController();
  List<ProfileInfo> profileList = [];
  bool _loading = true;
  bool _failed = false;
  int _revision = 0;
  bool get _followers => widget.type == 'follower';

  Future<void> _fetch() async {
    final user = context.read<UserInfoState>().userInfo.userUuid;
    final request = ++_revision;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final profiles = await (_followers
          ? FollowService.getFollowerList(user)
          : FollowService.getFollowingList(user));
      if (!mounted || request != _revision) return;
      setState(() {
        profileList = profiles;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _revision) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget buildList(EdgeInsets insets) {
      Widget scrollView = CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          if (usesUIKit)
            PlatformRefresh(
              indicatorOffset: insets.top,
              onRefresh: _fetch,
            ),
          SliverToBoxAdapter(child: SizedBox(height: insets.top)),
          if (_loading || _failed || profileList.isEmpty)
            SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                    child: _loading
                        ? const PlatformSpinner(radius: 15)
                        : _failed
                            ? SearchFeedback(
                                title: '목록을 불러오지 못했어요', retry: _fetch)
                            : SearchFeedback(
                                title: _followers
                                    ? '아직 팔로워가 없어요'
                                    : '아직 팔로잉한 독자가 없어요',
                                message: _followers
                                    ? null
                                    : '소셜에서 함께 읽을 독자를 찾아보세요.')))
          else ...[
            SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
              final profile = profileList[index];
              return ProfileWidget(
                  key: ValueKey(profile.userUuid),
                  profileInfo: profile,
                  knownFollowing: !_followers);
            }, childCount: profileList.length)),
            SliverToBoxAdapter(child: SizedBox(height: insets.bottom)),
          ],
        ],
      );

      if (!usesUIKit) {
        scrollView = RefreshIndicator(
          onRefresh: _fetch,
          color: ColorSet.primary,
          child: scrollView,
        );
      }

      return ScrollEdgeScrollbar(
          insets: insets, controller: _scrollController, child: scrollView);
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
          header: CustomAppBar(
            label: widget.type == 'follower' ? '팔로워' : '팔로잉',
          ),
          body: buildList),
    );
  }
}
