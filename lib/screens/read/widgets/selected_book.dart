import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprit/providers/selected_book.dart';
import 'package:sprit/screens/read/widgets/selected_book_by_info.dart';

class SelectedBook extends StatelessWidget {
  const SelectedBook({
    super.key,
    this.padding = 15,
    this.reserveCloseButton = false,
    required this.isLoading,
  });

  final double padding;
  final bool reserveCloseButton;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final selectedBookInfo =
        context.watch<SelectedBookInfoState>().getSelectedBookInfo;
    return SelectedBookByInfo(
        selectedBookInfo: selectedBookInfo,
        padding: padding,
        reserveCloseButton: reserveCloseButton,
        isLoading: isLoading);
  }
}
