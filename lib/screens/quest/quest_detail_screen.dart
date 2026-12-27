import 'dart:io';

import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/apis/services/quest.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/screens/quest/quest_availability.dart';
import 'package:sprit/screens/quest/widgets/quest_bottom_info.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/remove_glow.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';

class QuestDetailScreen extends StatefulWidget {
  final String questUuid;
  const QuestDetailScreen({super.key, required this.questUuid});

  @override
  State<QuestDetailScreen> createState() => _QuestDetailScreenState();
}

class _QuestDetailScreenState extends State<QuestDetailScreen> {
  final ScrollController _scrollController = ScrollController();

  late QuestInfo questInfo;
  bool isLoading = true;
  bool _failed = false;

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
    });
    try {
      final value = await QuestService.findQuestByUuid(widget.questUuid);
      if (!value.hasValidSchedule || value.questUuid.isEmpty) {
        throw const FormatException();
      }
      if (mounted) {
        setState(() {
          _failed = false;
          questInfo = value;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _failed = true;
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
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
          PlatformRefresh(
            indicatorOffset: insets.top,
            onRefresh: _loadData,
          ),
          SliverToBoxAdapter(child: SizedBox(height: insets.top)),
          SliverToBoxAdapter(
            child: Column(
              children: [
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.network(
                        questInfo.iconUrl,
                        width: 70,
                        height: 70,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: ColorSet.lightGrey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        },
                      ),
                      SizedBox(
                        width: Scaler.width(0.85, context) - 80,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              questInfo.title,
                              style: TextStyles.questDetailTitleStyle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              questInfo.shortDescription,
                              style: TextStyles.questDetailShortDescStyle,
                              overflow: TextOverflow.clip,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: Scaler.width(0.85, context),
                  decoration: BoxDecoration(
                    color: ColorSet.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '퀘스트 상세 정보',
                        style: TextStyles.questDetailMenuStyle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        questInfo.longDescription,
                        style: TextStyles.questDetailLongDescStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: Scaler.width(0.85, context),
                  decoration: BoxDecoration(
                    color: ColorSet.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '퀘스트 일정',
                        style: TextStyles.questDetailMenuStyle,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '퀘스트 시작',
                            style: TextStyles.questDetailScheduleStyle.copyWith(
                              color: ColorSet.secondary(ColorSet.semiDarkGrey),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            getFormattedDateTime(questInfo.startDate),
                            style: TextStyles.questDetailScheduleStyle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '퀘스트 종료',
                            style: TextStyles.questDetailScheduleStyle.copyWith(
                              color: ColorSet.secondary(ColorSet.semiDarkGrey),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            getFormattedDateTime(questInfo.endDate),
                            style: TextStyles.questDetailScheduleStyle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '진행 기간',
                            style: TextStyles.questDetailScheduleStyle.copyWith(
                              color: ColorSet.secondary(ColorSet.semiDarkGrey),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${DateTime.parse(questInfo.endDate).difference(DateTime.parse(questInfo.startDate)).inDays + 1}일',
                            style: TextStyles.questDetailScheduleStyle,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: Scaler.width(0.85, context),
                  decoration: BoxDecoration(
                    color: ColorSet.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '퀘스트 미션',
                        style: TextStyles.questDetailMenuStyle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        questInfo.mission.replaceAll('\\n', '\n'),
                        style: TextStyles.questDetailMissionStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (insets.bottom > 0)
            SliverToBoxAdapter(child: SizedBox(height: insets.bottom)),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Container(),
          ),
        ],
      );

      if (Platform.isAndroid) {
        scrollView = RefreshIndicator(
          onRefresh: _loadData,
          color: ColorSet.primary,
          child: scrollView,
        );
      }

      return ScrollConfiguration(behavior: RemoveGlow(), child: scrollView);
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      bottomNavigationBar: isLoading || _failed
          ? null
          : Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: ColorSet.primary.withValues(alpha: 0.1),
                    spreadRadius: 0,
                    blurRadius: 4,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: QuestBottomInfo(quest: questInfo),
            ),
      body: ScrollEdgeLayout(
          header: const CustomAppBar(label: '퀘스트'),
          body: (insets) => isLoading
              ? const Center(child: PlatformSpinner(radius: 17))
              : _failed
                  ? Center(
                      child: SearchFeedback(
                          title: '퀘스트를 불러오지 못했어요', retry: _loadData))
                  : buildList(insets)),
    );
  }
}
