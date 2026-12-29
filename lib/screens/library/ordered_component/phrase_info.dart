import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/phrase.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/library/widgets/library_phrase_widget.dart';

Future<PhraseLibraryListCallback> getPhraseForLibraryScreen() async {
  return await PhraseService.getPhraseForLibraryScreen();
}

class MyPhraseComponent extends StatefulWidget {
  const MyPhraseComponent({super.key});

  @override
  State<MyPhraseComponent> createState() => _MyPhraseComponentState();
}

class _MyPhraseComponentState extends State<MyPhraseComponent> {
  List<PhraseLibraryType> phraseInfoList = [];

  void _initialize() async {
    await getPhraseForLibraryScreen().then((value) {
      if (!mounted) return;
      setState(() {
        phraseInfoList = value.phraseLibraryList;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: Scaler.width(0.85, context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '저장된 문구 (스크랩)',
                style: TextStyles.myLibrarySubTitleStyle,
              ),
              InkWell(
                onTap: () {
                  AmplitudeService().logEvent(
                    AmplitudeEvent.libraryPhraseShowMore,
                    properties: {
                      'userUuid':
                          context.read<UserInfoState>().userInfo.userUuid,
                    },
                  );
                  Navigator.pushNamed(
                    context,
                    RouteName.libraryPhraseScreen,
                  );
                },
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '모두보기',
                      style: usesUIKit
                          ? TextStyles.myLibraryShowMoreStyle
                              .copyWith(color: ColorSet.textAction)
                          : TextStyles.myLibraryShowMoreStyle,
                    ),
                    Transform.rotate(
                      angle: 270 * math.pi / 180,
                      child: SvgPicture.asset(
                        'assets/images/show_more_grey.svg',
                        colorFilter: usesUIKit
                            ? const ColorFilter.mode(
                                ColorSet.textAction, BlendMode.srcIn)
                            : null,
                        width: 21,
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        phraseInfoList.isNotEmpty
            ? SizedBox(
                width: Scaler.width(0.85, context),
                child: ListView.builder(
                  padding: usesUIKit ? EdgeInsets.zero : null,
                  primary: false,
                  itemCount: phraseInfoList.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        LibraryPhraseWidget(
                          phraseUuid: phraseInfoList[index].phraseUuid,
                          phrase: phraseInfoList[index].phrase,
                          bookTitle: phraseInfoList[index].bookTitle,
                          bookThumbnail: phraseInfoList[index].bookThumbnail,
                          page: phraseInfoList[index].page,
                          callback: () async {
                            setState(() {
                              phraseInfoList = [];
                            });
                            await getPhraseForLibraryScreen().then((value) {
                              setState(() {
                                phraseInfoList = value.phraseLibraryList;
                              });
                            });
                          },
                        ),
                        index != phraseInfoList.length - 1
                            ? const SizedBox(
                                height: 8,
                              )
                            : Container(),
                      ],
                    );
                  },
                ),
              )
            : Container(
                width: Scaler.width(0.85, context),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: ColorSet.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: Scaler.width(0.85, context),
                  height: 35,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '스크랩된 문구가 없어요 💬',
                          style: TextStyles.questButtonStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}
