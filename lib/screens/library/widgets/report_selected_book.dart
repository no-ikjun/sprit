import 'package:flutter/material.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/screens/read/widgets/selected_book_by_info.dart';
import 'package:sprit/widgets/ios/native_components.dart';

class ReportSelectedBook extends StatefulWidget {
  final String bookUuid;
  final ValueChanged<String> onTitle;
  const ReportSelectedBook(
      {super.key, required this.bookUuid, required this.onTitle});

  @override
  State<ReportSelectedBook> createState() => _ReportSelectedBookState();
}

class _ReportSelectedBookState extends State<ReportSelectedBook> {
  late Future<BookInfo> _book = _load();

  Future<BookInfo> _load() async {
    final info = await BookInfoService.getBookInfoByUuid(widget.bookUuid);
    if (mounted) widget.onTitle(info.title);
    return info;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<BookInfo>(
        future: _book,
        builder: (_, snapshot) {
          if (snapshot.hasError) {
            return TextButton(
                onPressed: () => setState(() {
                      _book = _load();
                    }),
                child: const Text('책 정보 다시 불러오기'));
          }
          if (!snapshot.hasData) {
            return const SizedBox(
                height: 140, child: Center(child: PlatformSpinner()));
          }
          return SelectedBookByInfo(
              selectedBookInfo: snapshot.requireData, isLoading: false);
        },
      );
}
