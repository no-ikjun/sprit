import 'package:flutter/widgets.dart';

/// Split the available content width after dialog padding and sheet insets.
class ModalActions extends StatelessWidget {
  const ModalActions({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: left),
          const SizedBox(width: 10),
          Expanded(child: right),
        ],
      );
}
