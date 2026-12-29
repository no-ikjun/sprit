import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LibrarySection {
  bookMark,
  bookInfo,
  phrase,
  report,
}

String getName(LibrarySection librarySection) {
  switch (librarySection) {
    case LibrarySection.bookMark:
      return '책갈피 기능';
    case LibrarySection.bookInfo:
      return '나의 책 정보';
    case LibrarySection.phrase:
      return '저장된 문구(스크랩)';
    case LibrarySection.report:
      return '내가 작성한 독후감';
  }
}

class LibrarySectionOrderState with ChangeNotifier {
  List<LibrarySection> _sectionOrder = [
    LibrarySection.bookMark,
    LibrarySection.bookInfo,
    LibrarySection.phrase,
    LibrarySection.report,
  ];

  List<LibrarySection> get getSectionOrder => _sectionOrder;

  void updateSectionOrder(List<LibrarySection> sectionOrder) {
    _sectionOrder = sectionOrder;
    notifyListeners();
  }

  void removeSectionOrder() {
    _sectionOrder = [
      LibrarySection.bookMark,
      LibrarySection.bookInfo,
      LibrarySection.phrase,
      LibrarySection.report,
    ];
    notifyListeners();
  }

  Future<bool> saveOrder(List<LibrarySection> order) async {
    if (order.length != LibrarySection.values.length ||
        order.toSet().length != order.length) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
        'sectionOrder', jsonEncode(order.map((s) => s.toString()).toList()))) {
      return false;
    }
    updateSectionOrder(List.of(order));
    return true;
  }

  Future<void> loadOrderFromPrefs() async {
    final raw =
        (await SharedPreferences.getInstance()).getString('sectionOrder');
    if (raw == null) return;
    try {
      final entries = jsonDecode(raw);
      if (entries is! List) return;
      final valid = {for (final s in LibrarySection.values) s.toString(): s};
      updateSectionOrder({
        for (final name in entries)
          if (valid.containsKey(name)) valid[name]!,
        ...LibrarySection.values,
      }.toList());
    } on FormatException {
      // Keep the default order when the old preference is unreadable.
    }
  }
}
