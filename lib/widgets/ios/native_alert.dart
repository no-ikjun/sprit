import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Simple notices and confirmations can use UIAlertController. Forms keep
/// their Flutter layout with individual native controls.
abstract class SystemAlert extends StatelessWidget {
  const SystemAlert({super.key});
  String get alertTitle;
  String get alertMessage;
  String get confirmLabel => '확인';
  bool get destructive => false;
  bool get cancellable => false;
  void cancel(BuildContext context) => Navigator.pop(context);
  void confirm(BuildContext context) => Navigator.pop(context);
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
        'confirm': alert.confirmLabel,
        'destructive': alert.destructive,
        'cancellable': alert.cancellable,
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
      if (accepted) {
        alert.confirm(context);
      } else {
        alert.cancel(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_fallback) return const SizedBox.shrink();
    return ColoredBox(color: Colors.black54, child: widget.fallback);
  }
}
