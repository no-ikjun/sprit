import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sprit/widgets/ios/library_sheet.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/tab_scroll_layout.dart';
import 'package:sprit/apis/services/follow.dart';
import 'package:sprit/apis/services/profile.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/library/edit_desc.dart';
import 'package:sprit/popups/library/section_order.dart';
import 'package:sprit/providers/library_section_order.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/library/ordered_component/book_mark.dart';
import 'package:sprit/screens/library/ordered_component/book_report.dart';
import 'package:sprit/screens/library/ordered_component/my_book_info.dart';
import 'package:sprit/screens/library/ordered_component/phrase_info.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  State<MyLibraryScreen> createState() => _MyLibraryScreenState();
}

class _MyLibraryScreenState extends State<MyLibraryScreen> {
  final ScrollController _scrollController = ScrollController();

  final ImagePicker picker = ImagePicker();
  XFile? image0;

  Future<void> getImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 30,
    );
    bool result = false;
    if (image != null) {
      try {
        result = await ProfileService.uploadProfileImage(image);
        if (!result) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  '오류가 발생했어요. 다른 이미지를 선택해주세요.',
                  style: TextStyle(
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }
        } else {
          setState(() {
            image0 = image;
          });
        }
      } catch (e) {
        debugPrint('이미지 업로드 실패: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '이미지 업로드에 실패했습니다. 다시 시도해주세요.',
                style: TextStyle(
                  fontSize: 13,
                ),
              ),
            ),
          );
        }
      }
    } else {
      debugPrint('이미지 선택 취소');
    }
  }

  bool isLoading = false;
  int _bookmarkRevision = 0;

  ProfileInfo? profileInfo;
  int? followerCount;
  int? followingCount;

  Future<void> _openFollowList(String type) async {
    await Navigator.pushNamed(context, RouteName.followScreen, arguments: type);
    if (!mounted) return;
    try {
      final counts = await FollowService.getFollowerCount(
          context.read<UserInfoState>().userInfo.userUuid);
      if (!mounted || counts.length < 2) return;
      setState(() {
        followerCount = counts[0];
        followingCount = counts[1];
      });
    } catch (_) {
      // Keep the last successful counts until the next refresh.
    }
  }

  Future<void> _loadData(bool isFirst) async {
    if (isFirst) {
      setState(() {
        isLoading = true;
      });
    }
    String userUuid = context.read<UserInfoState>().userInfo.userUuid;

    try {
      final profile = await ProfileService.getProfileInfo(userUuid);
      final followers = await FollowService.getFollowerList(userUuid);
      final following = await FollowService.getFollowingList(userUuid);

      if (!mounted) return;
      setState(() {
        profileInfo = profile;
        followerCount = followers.length;
        followingCount = following.length;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData(true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: PlatformSpinner(radius: 18),
      );
    }
    final sections = context
        .watch<LibrarySectionOrderState>()
        .getSectionOrder
        .map((section) {
          switch (section) {
            case LibrarySection.bookMark:
              return BookMarkComponent(
                  key: ValueKey((section, _bookmarkRevision)));
            case LibrarySection.bookInfo:
              return MyBookInfoComponent(
                key: ValueKey(section),
                onBookChanged: () => setState(() => _bookmarkRevision++),
              );
            case LibrarySection.phrase:
              return MyPhraseComponent(key: ValueKey(section));
            case LibrarySection.report:
              return MyBookReportComponent(key: ValueKey(section));
          }
        })
        .map((widget) => Padding(
              key: widget.key,
              padding: const EdgeInsets.only(bottom: 35),
              child: widget,
            ))
        .toList();
    return TabScrollLayout(
      controller: _scrollController,
      onRefresh: () => _loadData(false),
      behavior: const ScrollBehavior(),
      child: TabSections(
        leading: [
          const SizedBox(
            height: 15,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: Scaler.width(0.85, context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '내 서재',
                      style: TextStyles.myLibraryTitleStyle,
                    ),
                    InkWell(
                      onTap: () {
                        if (usesUIKit) {
                          LibrarySheet.order(
                              context.read<LibrarySectionOrderState>());
                        } else {
                          showModal(
                              context, const LibrarySectionOrder(), false);
                        }
                      },
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: SvgPicture.asset(
                        'assets/images/setting_gear.svg',
                        width: 30,
                      ),
                    ).platformButton(
                        symbol: 'gearshape',
                        label: '서재 순서 변경',
                        barRect: WindowLayout.of(context).action(0)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          SizedBox(
            width: Scaler.width(0.85, context),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: image0 != null
                          ? Image.file(
                              File(image0!.path),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            )
                          : Image.network(
                              "https://d3ob3cint7tr3s.cloudfront.net/${profileInfo?.image}",
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  SvgPicture.asset(
                                'assets/images/default_profile.svg',
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                    InkWell(
                      onTap: () {
                        getImage();
                      },
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/images/camera_icon.svg',
                          width: 28,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  width: 20,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context) - 120,
                  height: 95,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            RouteName.profile,
                          );
                        },
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Text(
                          '${profileInfo?.nickname}',
                          style: TextStyles.myLibraryNicknameStyle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          showModal(
                            context,
                            EditDesc(
                              desc: profileInfo?.description ?? '',
                              callback: () async {
                                await _loadData(false);
                              },
                            ),
                            false,
                          );
                        },
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Text(
                          '${profileInfo?.description}',
                          style: TextStyles.myLibraryDescriptionStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _openFollowList('follower'),
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Row(
                              children: [
                                const Text(
                                  "팔로워 ",
                                  style: TextStyles.myLibraryFollowerStyle,
                                ),
                                Text(
                                  "$followerCount명",
                                  style: TextStyles.myLibraryFollowerStyle
                                      .copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            " · ",
                            style: TextStyles.myLibraryFollowerStyle,
                          ),
                          InkWell(
                            onTap: () => _openFollowList('following'),
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Row(
                              children: [
                                const Text(
                                  "팔로잉 ",
                                  style: TextStyles.myLibraryFollowerStyle,
                                ),
                                Text(
                                  "$followingCount명",
                                  style: TextStyles.myLibraryFollowerStyle
                                      .copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          ...sections.take(1),
        ],
        trailing: sections.skip(1).toList(),
      ),
    );
  }
}
