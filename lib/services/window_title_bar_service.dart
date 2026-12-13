import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:win32/win32.dart';

/// Paints the native Windows title bar with the active application theme.
///
/// Windows 11 supports caption/text/border colors through DWM. Windows 10 only
/// supports the immersive dark-mode flag; unsupported attributes are ignored.
class WindowTitleBarService {
  WindowTitleBarService._();

  static final WindowTitleBarService instance = WindowTitleBarService._();

  static const _dwmaUseImmersiveDarkMode = 20;
  static const _dwmaUseImmersiveDarkModeLegacy = 19;
  static const _dwmaBorderColor = 34;
  static const _dwmaCaptionColor = 35;
  static const _dwmaTextColor = 36;

  int? _lastCaption;
  int? _lastText;
  bool? _lastDark;
  int _generation = 0;

  Future<void> apply(Color color) async {
    if (!Platform.isWindows) return;
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;

    final dark = color.computeLuminance() < 0.5;
    final caption = _colorRef(color);
    final text = _colorRef(dark ? Colors.white : Colors.black);
    if (caption == _lastCaption && text == _lastText && dark == _lastDark) {
      return;
    }
    final generation = ++_generation;

    for (var attempt = 0; attempt < 10; attempt++) {
      if (generation != _generation) return;
      final hwnd = GetActiveWindow();
      if (hwnd != 0) {
        _applyToWindow(hwnd, caption, text, dark);
        _lastCaption = caption;
        _lastText = text;
        _lastDark = dark;
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
  }

  void _applyToWindow(int hwnd, int caption, int text, bool dark) {
    final darkResult = _setDword(hwnd, _dwmaUseImmersiveDarkMode, dark ? 1 : 0);
    if (darkResult != 0) {
      _setDword(hwnd, _dwmaUseImmersiveDarkModeLegacy, dark ? 1 : 0);
    }
    _setDword(hwnd, _dwmaCaptionColor, caption);
    _setDword(hwnd, _dwmaTextColor, text);
    _setDword(hwnd, _dwmaBorderColor, caption);
  }

  int _setDword(int hwnd, int attribute, int value) {
    final pointer = calloc<Uint32>();
    try {
      pointer.value = value;
      return DwmSetWindowAttribute(hwnd, attribute, pointer, sizeOf<Uint32>());
    } catch (_) {
      return -1;
    } finally {
      calloc.free(pointer);
    }
  }

  int _colorRef(Color color) {
    final red = (color.r * 255).round().clamp(0, 255);
    final green = (color.g * 255).round().clamp(0, 255);
    final blue = (color.b * 255).round().clamp(0, 255);
    return (blue << 16) | (green << 8) | red;
  }
}
