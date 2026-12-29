import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/util/platform.dart';

class TextStyles {
  static const TextStyle loaderText = TextStyle(
    color: ColorSet.white,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle buttonLabelStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle appBarLabel = TextStyle(
    color: ColorSet.text,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle loginTitle = TextStyle(
    color: ColorSet.text,
    fontSize: 25,
    fontWeight: FontWeight.w800,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get loginLabel => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get textHintStyle => TextStyle(
        color: usesUIKit ? ColorSet.textPlaceholder : ColorSet.grey,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle textInputStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle loginButtonStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle signUpLabel = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
    decoration: TextDecoration.underline,
  );

  static const TextStyle policyStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle homeNameStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle homeButtonTitleStyle = TextStyle(
    color: Colors.black,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get homeButtonLabelStyle => TextStyle(
        color: ColorSet.secondary(const Color(0xFF979797)),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
        letterSpacing: -0.2,
      );

  static const TextStyle textFieldStyle = TextStyle(
    color: ColorSet.black,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle searchResultTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle searchResultDetailStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle bookDeatilTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle bookDeatilSubTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle bookDeatilAuthorStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle bookDeatilLabelStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get bookDeatilReviewScoreStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle bookDeatilContentStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle bookDetailButtonStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get bottomAppBarLabelStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get popularBookScoreStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 13,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle bookReviewTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get bookReviewCountStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle bookReviewNameStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle bookReviewContentStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get bookReviewDateStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle navDrawerLabelStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questScreenTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questWidgetTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questWidgetDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questBadgeStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 9,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get questButtonStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle questDetailTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get questDetailShortDescStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle questDetailLongDescStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questDetailMenuStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questDetailScheduleStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questDetailMissionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questDetailBottomMenuStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle questDetailBottomDatatyle = TextStyle(
    color: ColorSet.text,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
    wordSpacing: -1.3,
  );

  static const TextStyle questGenerateTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 22,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get questGenerateDescriptionStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
        wordSpacing: -1.3,
      );

  static TextStyle get questGenerateHintStyle => TextStyle(
        color: usesUIKit ? ColorSet.textPlaceholder : ColorSet.grey,
        fontSize: 24,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get notificationLabelStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle notificationControlTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get notificationControlDescriptionStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle notificationTimeSettingTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle notificationTimeSettingDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get notificationTimeSettingInformationStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle notificationMentBookTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle notificationMentBookDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle notificationConfirmModalTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle notificationConfirmModalDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle notificationConfirmModalInfoStyle = TextStyle(
    color: ColorSet.black,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle toggleButtonLabelStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle readRecordTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle readRecordSubTitleStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get readRecordDateStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 16,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle readRecordTimeStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get readRecordButtonLabelStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle readRecordDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get readRecordEndingTextButtonStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 16,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get readBookSelectButtonStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle readBookSearchButtonStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle readBookSettingMentStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get readBookSettingWarningStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle readBookSelectedTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle readBookSelectedDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle timerGoalTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle timerGoalDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle timerTimeStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 40,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get timerLeaveMentStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 15,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get timerLeaveButtonStyle => TextStyle(
        color: usesUIKit ? ColorSet.textAction : ColorSet.primary,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle timerEndingButtonStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle timerBottomSheetTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle timerBottomSheetDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get timerBottomSheetHintTextStyle => TextStyle(
        color: usesUIKit ? ColorSet.textPlaceholder : ColorSet.grey,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle timerBottomSheetReminderTextStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get timerBottomSheetReminderMentStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle phraseModalMentStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle endReadingTimeStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 30,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle endReadingPageValidationStyle = TextStyle(
    color: Colors.red,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle shareModalDateStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle shareModalAmountStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 30,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle shareModalBookTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle shareModalBookAuthorStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibrarySubTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryNicknameStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryDescriptionStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryFollowerStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryWarningStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryBookMarkEmptyStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryBookMarkStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryBookMarkPageStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryShowMoreStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get myLibraryMyBookStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryBookTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryBookAuthorStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryBookRecordCountStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryBookRecordStateStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryPhraseTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryPhrasePageStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryPhraseDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryPhraseMenuStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle myLibraryBookReportTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryBookReportDateStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryBookReportStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
    height: 22 / 14,
  );

  static TextStyle get myLibraryBookReportButtonStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 16,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibrarySectionOrderMenuStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get myLibraryInfoStateStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 20,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle myLibraryBookReportTimeStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsSubTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsGrassTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsGrassDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsGrassTextStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsGrassRankStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get analyticsGrassRankDateStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 10,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get analyticsGraphDateStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle analyticsGraphTimeStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle analyticsGraphIndicatorStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get analyticsGraphDateIndicatorStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.lightGrey),
        fontSize: 12,
        fontWeight: FontWeight.w600,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get analyticsGraphRecordMentStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: usesUIKit ? 13 : 12,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle analyticsGraphBookTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get analyticsGraphBookAuthorStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: usesUIKit ? 12 : 10,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get analyticsGraphBookTimeStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.lightGrey),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle noticeTileTypeStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle noticeTileTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle noticeDetailTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle noticeDetailContentStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle followNicknameStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get followRecordStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.semiDarkGrey),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );

  static const TextStyle followButtonStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle socialSubTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle socialLocationTitleStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle socialLocationDescriptionStyle = TextStyle(
    color: ColorSet.darkGrey,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle socialLocationButtonStyle = TextStyle(
    color: ColorSet.white,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static const TextStyle articleMentStyle = TextStyle(
    color: ColorSet.text,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontFamily: "IBMPlexSans",
  );

  static TextStyle get articleFavoriteStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: "IBMPlexSans",
      );

  static TextStyle get articleTimeStyle => TextStyle(
        color: ColorSet.secondary(ColorSet.grey),
        fontSize: 12,
        fontWeight: FontWeight.w400,
        fontFamily: "IBMPlexSans",
      );
}
