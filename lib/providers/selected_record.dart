import 'package:flutter/material.dart';
import 'package:sprit/apis/services/record.dart';

class SelectedRecordInfoState extends ChangeNotifier {
  static const _empty = RecordInfo(
    recordUuid: '',
    bookUuid: '',
    userUuid: '',
    goalType: '',
    goalScale: 0,
    pageStart: 0,
    pageEnd: 0,
    totalTime: 0,
    start: '',
    end: '',
    goalAchieved: false,
    createdAt: '',
  );

  RecordInfo _selectedRecord = _empty;
  RecordInfo get getSelectedRecordInfo => _selectedRecord;

  void updateSelectedRecord(RecordInfo record) {
    _selectedRecord = record;
    notifyListeners();
  }

  void updateIsAchieved(bool isAchieved) =>
      updateSelectedRecord(_selectedRecord.copyWith(goalAchieved: isAchieved));

  void updateEndPage(int endPage) =>
      updateSelectedRecord(_selectedRecord.copyWith(pageEnd: endPage));

  void removeSelectedRecord() => updateSelectedRecord(_empty);
}
