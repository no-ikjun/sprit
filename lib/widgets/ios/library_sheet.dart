import 'package:flutter/services.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/library_section_order.dart';

/// While a sheet is visible, UIKit keeps the draft and asks Dart to commit
/// only on Done. A failed commit leaves the same draft open for another try.
class LibrarySheet {
  static const _channel = MethodChannel('sprit/library');
  static bool _showing = false;
  static const states = {
    'BEFORE': '앞으로 읽을 책',
    'READING': '읽는 중인 책',
    'AFTER': '모두 읽은 책',
  };
  static const _sections = {
    LibrarySection.bookMark: '책갈피',
    LibrarySection.bookInfo: '나의 책 정보',
    LibrarySection.phrase: '저장된 문구 (스크랩)',
    LibrarySection.report: '독후감',
  };

  static Future<bool> filter(LibraryBookListState model) => _present('filter', {
        'title': '표시할 책',
        'note': '표시할 상태를 모두 선택하세요.',
        'items': [
          for (final s in LibraryBookState.values) states[s.name.toUpperCase()]!
        ],
        'indices': model.getLibraryBookState.map((s) => s.index).toList(),
      }, (draft) async {
        final result = _decode(draft, LibraryBookState.values);
        return result.isNotEmpty && await model.saveBookState(result);
      });

  static Future<bool> order(LibrarySectionOrderState model) =>
      _present('order', {
        'title': '서재 순서 변경',
        'note': '손잡이를 끌어 순서를 바꿔보세요.',
        'items': [for (final s in LibrarySection.values) _sections[s]!],
        'indices': model.getSectionOrder.map((s) => s.index).toList(),
      }, (draft) async {
        final result = _decode(draft, LibrarySection.values);
        return result.length == LibrarySection.values.length &&
            await model.saveOrder(result);
      });

  static List<T> _decode<T>(Object? draft, List<T> values) {
    if (draft is! List ||
        draft.toSet().length != draft.length ||
        draft.any((i) => i is! int || i < 0 || i >= values.length)) {
      return [];
    }
    return [for (final index in draft.cast<int>()) values[index]];
  }

  static Future<bool> report(
          String title, String text, Future<bool> Function(String) save) =>
      _present(
          'report',
          {'title': '독후감 수정', 'note': title, 'text': text},
          (draft) async =>
              draft is String &&
              draft.trim().isNotEmpty &&
              (draft == text || await save(draft)));

  static Future<bool> _present(String kind, Map<String, Object> args,
      Future<bool> Function(Object?) save) async {
    if (_showing) return false;
    _showing = true;
    var saving = false;
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'save' || saving) return false;
      saving = true;
      try {
        return await save(call.arguments);
      } catch (_) {
        return false;
      } finally {
        saving = false;
      }
    });
    try {
      return await _channel.invokeMethod<bool>(kind, {
            ...args,
            'ink': ColorSet.textPrimary.toARGB32(),
            'action': ColorSet.textAction.toARGB32(),
            'canvas': ColorSet.surfaceCanvas.toARGB32(),
            'secondary': ColorSet.textSecondary.toARGB32(),
          }) ??
          false;
    } finally {
      _channel.setMethodCallHandler(null);
      _showing = false;
    }
  }
}
