import 'dart:async';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/apis/services/profile.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/social/widgets/profile_widget.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_input.dart';

class SearchUserScreen extends StatefulWidget {
  const SearchUserScreen({
    super.key,
  });

  @override
  State<SearchUserScreen> createState() => _SearchUserScreenState();
}

class _SearchUserScreenState extends State<SearchUserScreen> {
  final ScrollController _scrollController = ScrollController();
  List<ProfileInfo> profileList = [];
  String _query = '';
  bool _loading = true;
  bool _failed = false;
  Timer? _debounce;
  int _request = 0;

  void _changed(String value) {
    final query = value.trim();
    if (query == _query) return;
    _debounce?.cancel();
    ++_request;
    setState(() {
      _query = query;
      _loading = true;
      _failed = false;
      profileList = [];
    });
    if (query.isEmpty) {
      _fetch();
    } else {
      _debounce = Timer(const Duration(milliseconds: 400), _fetch);
    }
  }

  Future<void> _fetch() async {
    _debounce?.cancel();
    final request = ++_request;
    final user = context.read<UserInfoState>().userInfo.userUuid;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final profiles = _query.isEmpty
          ? await ProfileService.getRecommendProfile(user)
          : await ProfileService.searchProfile(_query, user);
      if (!mounted || request != _request) return;
      setState(() {
        profileList = profiles;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _failed = true;
        _loading = false;
        profileList = [];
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
    _debounce?.cancel();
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
          if (_loading || profileList.isEmpty)
            SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                    child: _loading
                        ? const PlatformSpinner(radius: 15)
                        : _failed
                            ? SearchFeedback(
                                title: '사용자 정보를 불러오지 못했어요', retry: _fetch)
                            : SearchFeedback(
                                title: _query.isEmpty
                                    ? '아직 추천할 독자가 없어요'
                                    : '검색 결과가 없어요',
                                message: _query.isEmpty
                                    ? '닉네임을 입력해 독자를 찾아보세요.'
                                    : '닉네임을 다시 확인해 보세요.',
                              )))
          else ...[
            if (usesUIKit && _query.isEmpty)
              SliverToBoxAdapter(
                  child: Padding(
                      padding: EdgeInsets.only(
                          left: Scaler.width(.075, context), top: 12),
                      child: const Text('추천 독자',
                          style: TextStyles.socialSubTitleStyle))),
            SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
              final profile = profileList[index];
              return ProfileWidget(
                  key: ValueKey(profile.userUuid), profileInfo: profile);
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
      resizeToAvoidBottomInset: usesUIKit,
      backgroundColor: ColorSet.background,
      body: ScrollEdgeLayout(
          headerHeight: kToolbarHeight + 63,
          header: Column(mainAxisSize: MainAxisSize.min, children: [
            const CustomAppBar(
              label: '사용자 검색',
            ),
            const SizedBox(
              height: 8,
            ),
            SizedBox(
              width: Scaler.width(0.85, context),
              height: 45,
              child: TextField(
                onChanged: _changed,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  _changed(value);
                  if (_debounce?.isActive == true || !_loading) _fetch();
                },
                autofocus: true,
                decoration: InputDecoration(
                  hintText: '닉네임 검색',
                  hintStyle: TextStyles.textFieldStyle.copyWith(
                    color: ColorSet.secondary(ColorSet.grey),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: ColorSet.grey, width: 1.0),
                    borderRadius: BorderRadius.all(
                      Radius.circular(12),
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(10),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: ColorSet.border, width: 1.0),
                    borderRadius: BorderRadius.all(
                      Radius.circular(12),
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: ColorSet.grey,
                  ),
                ),
              ).platformInput(),
            ),
            const SizedBox(
              height: 10,
            ),
          ]),
          body: buildList),
    );
  }
}
