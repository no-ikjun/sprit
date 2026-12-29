import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/native_control.dart';

/// Keep the original field (and its controller and callbacks) on other platforms.
extension PlatformTextInput on TextField {
  Widget platformInput() => usesUIKit ? _Input(this) : this;
}

class _Input extends StatefulWidget {
  const _Input(this.field);
  final TextField field;

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  TextEditingController? get _controller => widget.field.controller;
  late String _lastText;
  late String _externalText;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _externalText = _lastText = _controller?.text ?? '';
    _controller?.addListener(_syncController);
  }

  @override
  void didUpdateWidget(_Input oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.field.controller != _controller) {
      oldWidget.field.controller?.removeListener(_syncController);
      _controller?.addListener(_syncController);
      _syncController();
    }
  }

  // Only push external edits back to UIKit. Echoing each keystroke over the
  // channel can overwrite a newer edit or interrupt Hangul composition.
  void _syncController() {
    final value = _controller?.text ?? '';
    if (_lastText != value) {
      setState(() {
        _externalText = _lastText = value;
        _revision++;
      });
    }
  }

  void _onEvent(String event, Object? value) {
    if (value is! String) return;
    if (_lastText != value) {
      _lastText = value;
      _controller?.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
      widget.field.onChanged?.call(value);
    }
    if (event == 'submit') widget.field.onSubmitted?.call(value);
  }

  @override
  void dispose() {
    _controller?.removeListener(_syncController);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final lines = field.maxLines ?? 1;
    final search = field.textInputAction == TextInputAction.search;
    final number = field.keyboardType == TextInputType.number;
    final centered = field.textAlign == TextAlign.center;
    final size = field.style?.fontSize ?? 17;
    final limits =
        field.inputFormatters?.whereType<LengthLimitingTextInputFormatter>();
    return SizedBox(
      height:
          lines == 1 ? 48 : lines * size * (field.style?.height ?? 1.4) + 30,
      child: NativeControl(
        'input',
        properties: {
          'text': _externalText,
          'revision': _revision,
          'hint': field.decoration?.hintText,
          'label': field.decoration?.labelText,
          'placeholderColor': ColorSet.textPlaceholder.toARGB32(),
          'multiline': lines > 1,
          'size': size,
          'number': number,
          'center': centered,
          if (!search) ...{
            'radius': number && centered ? 10 : 12,
            'canvas': ColorSet.surfaceCanvas.toARGB32(),
            'ink': ColorSet.textPrimary.toARGB32(),
            'border': ColorSet.borderSubtle.toARGB32(),
            'focus': ColorSet.actionPrimary.toARGB32(),
          },
          'autofocus': field.autofocus,
          'search': search,
          'secure': field.obscureText,
          'limit': field.maxLength ?? limits?.firstOrNull?.maxLength,
        },
        onEvent: _onEvent,
      ),
    );
  }
}
