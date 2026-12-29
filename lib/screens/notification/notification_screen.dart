import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sprit/apis/services/notification.dart';
import 'package:sprit/apis/services/phrase.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/notification/notification_confirm.dart';
import 'package:sprit/providers/fcm_token.dart';
import 'package:sprit/screens/notification/time_setting_screen.dart';
import 'package:sprit/screens/notification/widgets/control_menu.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/settings_group.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/switch_button.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

enum _Group { reading, reminder, quest, marketing }

class _NotificationScreenState extends State<NotificationScreen> {
  bool _loading = true, _failed = false;
  late bool _weekly,
      _reading,
      _remind,
      _newQuest,
      _questEnd,
      _questProgress,
      _marketing;
  late int _hour, _reminderHour;
  int? _count;
  final _saving = <_Group>{};
  String get _token => context.read<FcmTokenState>().fcmToken;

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
      final token = _token;
      final (time, remind, quest, marketing) = await (
        NotificationService.getTimeAgreeInfo(token),
        NotificationService.getRemindAgreeInfo(token),
        NotificationService.getQuestAgreeInfo(token),
        NotificationService.getMarketingAgree(token),
      ).wait;
      if (!mounted) return;
      setState(() {
        _weekly = time.agree02;
        _reading = time.agree01;
        _hour = time.time01;
        _remind = remind.agree01;
        _reminderHour = remind.time01;
        _newQuest = quest.agree01;
        _questEnd = quest.agree02;
        _questProgress = quest.agree03;
        _marketing = marketing;
        _loading = false;
      });
      if (usesUIKit && _remind) _loadCount();
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadCount() async {
    try {
      final phrases = await PhraseService.getAllPhrase();
      if (mounted && _count == null) {
        setState(() => _count = phrases.where((p) => p.remind).length);
      }
    } catch (_) {
      // The selector remains usable even when its summary is unavailable.
    }
  }

  Future<void> _edit(_Group group) async {
    if (_saving.contains(group)) return;
    final time = group == _Group.reading;
    final value = await Navigator.pushNamed(
        context, time ? RouteName.timeSetting : RouteName.mentSetting);
    if (!mounted || value is! int) return;
    setState(() {
      if (time) {
        _hour = value;
      } else {
        _count = value;
      }
    });
  }

  // The API overwrites a whole group at once. Lock only siblings of the
  // pending switch, and roll the optimistic value back on failure.
  Future<void> _toggle(
      _Group group, bool old, ValueChanged<bool> update) async {
    if (!_saving.add(group)) return;
    if (!usesUIKit) HapticFeedback.lightImpact();
    setState(() => update(!old));
    try {
      final token = _token;
      await switch (group) {
        _Group.reading =>
          NotificationService.updateTimeAgree(token, _reading, _hour, _weekly),
        _Group.reminder =>
          NotificationService.updateRemindAgree(token, _remind, _reminderHour),
        _Group.quest => NotificationService.updateQuestAgree(
            token, _newQuest, _questEnd, _questProgress),
        _Group.marketing =>
          NotificationService.updateMarketingAgree(token, _marketing),
      };
      if (!mounted) return;
      if (group == _Group.reminder && usesUIKit && _remind && _count == null) {
        _loadCount();
      }
      if (group == _Group.marketing) {
        showModal(
            context,
            NotificationConfirm(
                title: _marketing ? '마케팅 정보 수신 동의' : '마케팅 정보 수신 거부',
                description: _marketing
                    ? '아래 시간을 기준으로\n마케팅 정보 수신에 동의하였습니다'
                    : '아래 시간을 기준으로\n마케팅 정보 수신을 거부하였습니다',
                notificationInfo: DateFormat('yyyy년 MM월 dd일\nHH시 mm분')
                    .format(DateTime.now())),
            false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => update(old));
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('알림 설정을 저장하지 못했어요. 다시 시도해주세요.')));
    } finally {
      if (mounted) setState(() => _saving.remove(group));
    }
  }

  Widget _section(String title, List<Widget> rows) {
    if (usesUIKit) return SettingsGroup(title: title, rows: rows);
    return Column(children: [
      FractionallySizedBox(
          widthFactor: .85,
          child: Text(title, style: TextStyles.notificationLabelStyle)),
      const SizedBox(height: 6),
      Container(
          width: double.infinity,
          color: ColorSet.white,
          child: Column(children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                const Divider(
                    height: 2, thickness: 2, color: ColorSet.background),
              row,
            ]
          ]))
    ]);
  }

  Widget _switch(_Group group, String label, String description, bool value,
      ValueChanged<bool> update,
      {String? short}) {
    void toggle() => _toggle(group, value, update);
    if (!usesUIKit) {
      return NotificationControlMenu(
          title: label,
          description: description,
          switchValue: value,
          onClick: toggle);
    }
    return SettingsRow(
        label: short ?? label,
        control: CustomSwitch(
            label: label,
            switchValue: value,
            onToggle: toggle,
            enabled: !_saving.contains(group)));
  }

  Widget _link(_Group group, String title, String description, String? value) {
    void edit() => _edit(group);
    return usesUIKit
        ? SettingsRow(
            label: title, value: value, onTap: edit, hint: description)
        : NotificationControlMenu(
            title: group == _Group.reminder ? '문구 선택 · 시간 설정' : title,
            description: description,
            isSwitch: false,
            onClick: edit);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: ColorSet.background,
      body: ScrollEdgePage(
          header: const CustomAppBar(label: '알림 설정'),
          child: _loading
              ? const Center(child: PlatformSpinner(radius: 18))
              : _failed
                  ? Center(
                      child: SearchFeedback(
                          title: '알림 설정을 불러오지 못했어요', retry: _load))
                  : Column(children: [
                      const SizedBox(height: 20),
                      _section('독서 알림', [
                        _switch(_Group.reading, '독서 리포트 알림',
                            '매주 독서 리포트를 알림으로 받아요', _weekly, (v) => _weekly = v,
                            short: '독서 리포트'),
                        _switch(
                            _Group.reading,
                            '독서 시간 알림',
                            '매일 독서할 수 있도록 같은 시간에 알림을 받아요',
                            _reading,
                            (v) => _reading = v),
                        if (_reading)
                          _link(_Group.reading, '시간 설정', '매일 알림받을 시간을 설정하세요',
                              notificationHourLabel(_hour)),
                      ]),
                      const SizedBox(height: 25),
                      _section('리마인드 알림', [
                        _switch(
                            _Group.reminder,
                            '문구 리마인드',
                            '기억에 남길 문구를 알림으로 받을 수 있어요',
                            _remind,
                            (v) => _remind = v),
                        if (_remind)
                          _link(_Group.reminder, '문구 선택', '기억에 남길 문구를 선택하세요',
                              _count == null ? null : '$_count개'),
                      ]),
                      const SizedBox(height: 25),
                      _section('퀘스트 알림', [
                        _switch(
                            _Group.quest,
                            '새로운 퀘스트 정보',
                            '새로운 퀘스트가 열리면 알림으로 안내해드려요',
                            _newQuest,
                            (v) => _newQuest = v),
                        _switch(
                            _Group.quest,
                            '퀘스트 마감 알림',
                            '참여한 퀘스트의 마감일이 다가올 때 알려드려요',
                            _questEnd,
                            (v) => _questEnd = v),
                        _switch(
                            _Group.quest,
                            '퀘스트 진행 상황 알림',
                            '퀘스트가 진행되는 동안 무엇을 해야할지 알려드려요',
                            _questProgress,
                            (v) => _questProgress = v,
                            short: '퀘스트 진행 상황'),
                      ]),
                      const SizedBox(height: 25),
                      _section('이벤트 · 마케팅 알림', [
                        _switch(
                            _Group.marketing,
                            '마케팅 정보 수신',
                            '광고성 정보 수신 동의 여부',
                            _marketing,
                            (v) => _marketing = v),
                      ]),
                      const SizedBox(height: 25),
                    ])));
}
