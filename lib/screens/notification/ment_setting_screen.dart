import 'package:flutter/material.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/phrase.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/screens/notification/widgets/remind_ment.dart';
import 'package:sprit/screens/read/widgets/reading_action_bar.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';

class MentSettingScreen extends StatefulWidget {
  const MentSettingScreen({super.key});

  @override
  State<MentSettingScreen> createState() => _MentSettingScreenState();
}

class _MentSettingScreenState extends State<MentSettingScreen> {
  List<PhraseInfo> _phrases = [];
  final _titles = <String, Future<String>>{};
  final _eligible = <String>{};
  final _saved = <String>{};
  final _selected = <String>{};
  bool _loading = true, _failed = false, _saving = false;
  bool get _all => _selected.containsAll(_eligible);
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final phrases = await PhraseService.getAllPhrase();
      if (!mounted) return;
      setState(() {
        _phrases = phrases;
        for (final p in phrases) {
          if (p.phrase.characters.length <= 100) _eligible.add(p.phraseUuid);
          if (p.remind) _saved.add(p.phraseUuid);
        }
        _selected.addAll(_saved);
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  Future<String> _title(String id) async {
    try {
      final book = await BookInfoService.getBookInfoByUuid(id);
      if (book.title.isNotEmpty) return book.title;
    } catch (_) {
      // A missing title must not block reminder edits.
    }
    return '도서 정보 없음';
  }

  void _selectAll() {
    if (_saving) return;
    setState(() {
      if (_all) {
        _selected.clear();
      } else {
        _selected.addAll(_eligible);
      }
    });
  }

  Future<void> _apply() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      for (final p in _phrases) {
        final id = p.phraseUuid;
        final value = _selected.contains(id);
        if (value == _saved.contains(id)) continue;
        await PhraseService.updatePhraseRemind(id, value);
        if (!mounted) return;
        // A retry should only submit changes not yet acknowledged.
        if (value) {
          _saved.add(id);
        } else {
          _saved.remove(id);
        }
      }
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, _selected.length);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('저장하지 못한 문구가 있어요. 다시 적용해주세요.')));
    }
  }

  Widget _item(PhraseInfo p) {
    final id = p.phraseUuid;
    final selected = _selected.contains(id);
    // An older oversized reminder can still be turned off.
    final eligible = _eligible.contains(id);
    return FutureBuilder<String>(
        future: _titles.putIfAbsent(p.bookUuid, () => _title(p.bookUuid)),
        builder: (context, snapshot) => RemindMentWidget(
            title: snapshot.data ?? '도서 정보 불러오는 중…',
            description: p.phrase,
            switchValue: selected,
            eligible: eligible,
            enabled: !_saving && (eligible || selected),
            onToggle: () {
              if (_saving) return;
              setState(() {
                if (selected) {
                  _selected.remove(id);
                } else if (eligible) {
                  _selected.add(id);
                }
              });
            }));
  }

  Widget _list(EdgeInsets insets) {
    final buttons = _eligible.isNotEmpty || _selected.isNotEmpty;
    return ListView.builder(
        padding: insets +
            EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width * .075,
                vertical: 16),
        itemCount: _phrases.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(children: [
                  if (!usesUIKit)
                    const Text('리마인드 문구 선택 💬',
                        style: TextStyles.notificationTimeSettingTitleStyle),
                  Row(children: [
                    const Expanded(
                        child: Text('100자 이내 문구를 선택할 수 있어요.',
                            style: TextStyles
                                .notificationTimeSettingDescriptionStyle)),
                    if (usesUIKit && buttons)
                      NativeButton(
                          width: 82,
                          title: _all ? '전체 해제' : '전체 선택',
                          plain: true,
                          foregroundColor: ColorSet.textAction,
                          fontSize: 14,
                          onPressed: _selectAll)
                  ])
                ]));
          }
          if (i <= _phrases.length) {
            return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _item(_phrases[i - 1]));
          }
          return Column(children: [
            if (!usesUIKit)
              Row(children: [
                Expanded(
                    child: CustomButton(
                        role: ButtonRole.secondary,
                        onPressed: _selectAll,
                        color: ColorSet.lightGrey,
                        borderColor: ColorSet.lightGrey,
                        child: Text(_all ? '전체 해제' : '전체 선택',
                            style: TextStyles.loginButtonStyle))),
                const SizedBox(width: 10),
                Expanded(
                    child: CustomButton(
                        onPressed: _apply,
                        child: const Text('적용하기',
                            style: TextStyles.loginButtonStyle))),
              ]),
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('선택한 문구는 일주일에 최대 두 번 발송돼요.',
                    textAlign: TextAlign.center,
                    style: TextStyles.notificationTimeSettingInformationStyle
                        .copyWith(fontSize: 14))),
          ]);
        });
  }

  @override
  Widget build(BuildContext context) {
    final ready = !_failed && !_loading && _phrases.isNotEmpty;
    return Scaffold(
        backgroundColor: ColorSet.background,
        body: ScrollEdgeLayout(
            header: CustomAppBar(label: usesUIKit ? '문구 선택' : '알림 설정'),
            footer: usesUIKit && ready
                ? ReadingActionBar(
                    title: _saving ? '저장 중…' : '${_selected.length}개 문구 적용하기',
                    onPressed: _apply)
                : null,
            body: (insets) => ready
                ? _list(insets)
                : Padding(
                    padding: insets,
                    child: Center(
                        child: _loading
                            ? const PlatformSpinner(radius: 15)
                            : _failed
                                ? SearchFeedback(
                                    title: '문구를 불러오지 못했어요', retry: _load)
                                : const SearchFeedback(
                                    title: '저장한 문구가 없어요',
                                    message: '독서 중에 남긴 문구를 여기서 선택할 수 있어요.')))));
  }
}
