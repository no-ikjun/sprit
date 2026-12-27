import 'package:flutter/foundation.dart';

bool get usesUIKit => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
