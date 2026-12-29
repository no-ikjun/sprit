import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';

class LibraryStateSelect extends StatefulWidget {
  final List<LibraryBookState> libraryBookState;
  final Function callback;
  const LibraryStateSelect({
    super.key,
    required this.libraryBookState,
    required this.callback,
  });

  @override
  State<LibraryStateSelect> createState() => _LibraryStateSelectState();
}

class _LibraryStateSelectState extends State<LibraryStateSelect> {
  List<LibraryBookState> draft = [];

  @override
  void initState() {
    draft = List.of(widget.libraryBookState);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          height: 22,
        ),
        const Text(
          '책 정보 설정',
          style: TextStyles.notificationConfirmModalTitleStyle,
        ),
        const SizedBox(
          height: 14,
        ),
        const Text(
          '책 정보에 표시할 상태를 모두 선택하세요',
          style: TextStyles.notificationConfirmModalDescriptionStyle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(
          height: 20,
        ),
        Container(
          width: Scaler.width(0.85, context),
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  if (draft.contains(LibraryBookState.before)) {
                    draft.remove(LibraryBookState.before);
                  } else {
                    draft.add(LibraryBookState.before);
                  }
                  setState(() {});
                },
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '앞으로 읽을 책',
                        style: TextStyles.myLibraryInfoStateStyle.copyWith(
                          color: draft.contains(LibraryBookState.before)
                              ? ColorSet.primary
                              : ColorSet.grey,
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      draft.contains(LibraryBookState.before)
                          ? 'assets/images/check_icon_blue.svg'
                          : 'assets/images/check_icon_grey.svg',
                      width: 30,
                    ),
                  ],
                ),
              ).platformButton(
                  title: '앞으로 읽을 책',
                  leading: true,
                  plain: true,
                  width: double.infinity,
                  symbol: draft.contains(LibraryBookState.before)
                      ? 'checkmark.circle.fill'
                      : 'circle',
                  checked: draft.contains(LibraryBookState.before)),
              const SizedBox(
                height: 15,
              ),
              InkWell(
                onTap: () {
                  if (draft.contains(LibraryBookState.reading)) {
                    draft.remove(LibraryBookState.reading);
                  } else {
                    draft.add(LibraryBookState.reading);
                  }
                  setState(() {});
                },
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '읽는 중인 책',
                        style: TextStyles.myLibraryInfoStateStyle.copyWith(
                          color: draft.contains(LibraryBookState.reading)
                              ? ColorSet.primary
                              : ColorSet.grey,
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      draft.contains(LibraryBookState.reading)
                          ? 'assets/images/check_icon_blue.svg'
                          : 'assets/images/check_icon_grey.svg',
                      width: 30,
                    ),
                  ],
                ),
              ).platformButton(
                  title: '읽는 중인 책',
                  leading: true,
                  plain: true,
                  width: double.infinity,
                  symbol: draft.contains(LibraryBookState.reading)
                      ? 'checkmark.circle.fill'
                      : 'circle',
                  checked: draft.contains(LibraryBookState.reading)),
              const SizedBox(
                height: 15,
              ),
              InkWell(
                onTap: () {
                  if (draft.contains(LibraryBookState.after)) {
                    draft.remove(LibraryBookState.after);
                  } else {
                    draft.add(LibraryBookState.after);
                  }
                  setState(() {});
                },
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '이미 읽은 책',
                        style: TextStyles.myLibraryInfoStateStyle.copyWith(
                          color: draft.contains(LibraryBookState.after)
                              ? ColorSet.primary
                              : ColorSet.grey,
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      draft.contains(LibraryBookState.after)
                          ? 'assets/images/check_icon_blue.svg'
                          : 'assets/images/check_icon_grey.svg',
                      width: 30,
                    ),
                  ],
                ),
              ).platformButton(
                  title: '이미 읽은 책',
                  leading: true,
                  plain: true,
                  width: double.infinity,
                  symbol: draft.contains(LibraryBookState.after)
                      ? 'checkmark.circle.fill'
                      : 'circle',
                  checked: draft.contains(LibraryBookState.after)),
            ],
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        CustomButton(
          onPressed: () async {
            if (draft.isEmpty) {
              draft = [
                LibraryBookState.reading,
              ];
            }
            final saved =
                await context.read<LibraryBookListState>().saveBookState(draft);
            if (!saved ||
                !context.mounted ||
                ModalRoute.of(context)?.isCurrent != true) {
              return;
            }
            widget.callback();
            AmplitudeService().logEvent(
              AmplitudeEvent.libraryMyBookState,
              properties: {
                'userUuid': context.read<UserInfoState>().userInfo.userUuid,
                'state': draft.toString(),
              },
            );
            Navigator.pop(context);
          },
          width: Scaler.width(0.85, context),
          height: 45,
          child: const Text(
            '적용하기',
            style: TextStyles.loginButtonStyle,
          ),
        ),
      ],
    );
  }
}
