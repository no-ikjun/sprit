import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Single-action notices use UIAlertController on iOS.
abstract class SystemAlert extends StatelessWidget {
  const SystemAlert({super.key});
  String get alertTitle;
  String get alertMessage;
}

/// Retain a Flutter route so existing completion, cancellation and back-stack
/// semantics stay identical for both native and custom dialogs.
class NativeAlert extends StatefulWidget {
  const NativeAlert({super.key, required this.alert, required this.fallback});
  final SystemAlert alert;
  final Widget fallback;

  @override
  State<NativeAlert> createState() => _NativeAlertState();
}

class _NativeAlertState extends State<NativeAlert> {
  static const _channel = MethodChannel('sprit/alerts');
  bool _fallback = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _present());
  }

  Future<void> _present() async {
    if (!mounted) return;
    final alert = widget.alert;
    bool? accepted;
    try {
      accepted = await _channel.invokeMethod<bool>('present', {
        'title': alert.alertTitle,
        'message': alert.alertMessage,
        'confirm': '확인',
      });
    } on PlatformException {
      // Another system presentation may already occupy the view controller.
    } on MissingPluginException {
      // Use the existing in-app dialog when the channel is unavailable.
    }
    if (!mounted) return;
    if (accepted == null) {
      setState(() => _fallback = true);
    } else if (ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_fallback) return const SizedBox.shrink();
    return ColoredBox(color: Colors.black54, child: widget.fallback);
  }
}
