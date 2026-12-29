import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LibraryBookState {
  before,
  reading,
  after,
}

String getSelectedKindString(List<LibraryBookState> libraryBookState) {
  if (libraryBookState.length > 1) {
    return '${libraryBookState.length}개 선택됨';
  } else {
    if (libraryBookState[0] == LibraryBookState.before) {
      return '읽을 책';
    } else if (libraryBookState[0] == LibraryBookState.reading) {
      return '읽고있는 책';
    } else {
      return '읽은 책';
    }
  }
}

class LibraryBookListState with ChangeNotifier {
  List<LibraryBookState> _libraryBookState = [
    LibraryBookState.reading,
  ];

  List<LibraryBookState> get getLibraryBookState => _libraryBookState;

  void updateLibraryBookState(List<LibraryBookState> libraryBookState) {
    _libraryBookState = libraryBookState;
    notifyListeners();
  }

  void removeLibraryBookState() {
    _libraryBookState = [
      LibraryBookState.reading,
    ];
    notifyListeners();
  }

  Future<bool> saveBookState(List<LibraryBookState> states) async {
    if (states.isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
        'bookState', jsonEncode(states.map((s) => s.toString()).toList()))) {
      return false;
    }
    updateLibraryBookState(List.of(states));
    return true;
  }

  Future<void> loadBookStateFromPrefs() async {
    final raw = (await SharedPreferences.getInstance()).getString('bookState');
    if (raw == null) return;
    Object? entries;
    try {
      entries = jsonDecode(raw);
    } on FormatException {
      // Older builds wrote List.toString(), e.g. [LibraryBookState.reading].
      if (!raw.startsWith('[') || !raw.endsWith(']')) return;
      entries = raw
          .substring(1, raw.length - 1)
          .split(',')
          .map((s) => s.trim())
          .toList();
    }
    if (entries is! List) return;
    final states = [
      for (final state in LibraryBookState.values)
        if (entries.contains(state.toString())) state
    ];
    if (states.isNotEmpty) updateLibraryBookState(states);
  }
}
