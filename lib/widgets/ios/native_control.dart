import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/modal_style.dart';

export 'package:sprit/common/util/platform.dart';

/// One channel per mounted control. Only creation parameters cross the bridge
/// on first build. Later rebuilds update the existing UIKit instance in place.
class NativeControl extends StatefulWidget {
  const NativeControl(
    this.kind, {
    super.key,
    this.properties = const {},
    this.onEvent,
    this.captureDrag = false,
  });

  final String kind;
  final Map<String, Object?> properties;
  final void Function(String event, Object? value)? onEvent;
  final bool captureDrag;

  @override
  State<NativeControl> createState() => _NativeControlState();
}

class _NativeControlState extends State<NativeControl> {
  static const _type = 'sprit/controls';
  MethodChannel? _channel;
  bool _pendingUpdate = false;
  Color? _tint;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tint = ModalStyle.accentOf(context) ?? ColorSet.actionPrimary;
    final changed = _tint != null && _tint != tint;
    _tint = tint;
    if (changed) _update();
  }

  void _connect(int id) {
    if (!mounted) return;
    _channel?.setMethodCallHandler(null);
    _channel = MethodChannel('$_type/$id')
      ..setMethodCallHandler((call) async {
        if (!mounted) return;
        widget.onEvent?.call(call.method, call.arguments);
      });
    if (_pendingUpdate) _update();
  }

  Map<String, Object?> get _properties => {
        'tint': _tint!.toARGB32(),
        ...widget.properties,
      };

  void _update() {
    // The Flutter state may change while iOS is creating the view.
    _pendingUpdate = _channel == null;
    _channel?.invokeMethod<void>('update', _properties);
  }

  @override
  void didUpdateWidget(NativeControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) {
      _channel?.setMethodCallHandler(null);
      _channel = null;
      _pendingUpdate = false;
    } else if (!mapEquals(oldWidget.properties, widget.properties)) {
      _update();
    }
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = UiKitView(
      key: ValueKey(widget.kind),
      viewType: _type,
      creationParamsCodec: const StandardMessageCodec(),
      creationParams: {'kind': widget.kind, ..._properties},
      onPlatformViewCreated: _connect,
      gestureRecognizers: widget.captureDrag
          ? {Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new)}
          : {
              Factory<TapGestureRecognizer>(TapGestureRecognizer.new),
              if (widget.kind == 'switch')
                Factory<HorizontalDragGestureRecognizer>(
                    HorizontalDragGestureRecognizer.new),
              if (widget.kind == 'input')
                Factory<LongPressGestureRecognizer>(
                    LongPressGestureRecognizer.new),
              if (widget.properties['multiline'] == true)
                Factory<VerticalDragGestureRecognizer>(
                    VerticalDragGestureRecognizer.new),
            },
    );
    if (widget.kind != 'input') return view;
    return TapRegion(
      onTapOutside: (_) => _channel?.invokeMethod<void>('blur'),
      child: view,
    );
  }
}
