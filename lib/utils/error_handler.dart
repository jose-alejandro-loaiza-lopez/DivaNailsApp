import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/translation_service.dart';
import 'app_logger.dart';

class ErrorHandler {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void _copyAndNotify(String msg) {
    Clipboard.setData(ClipboardData(text: msg));
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          TranslationService.instance.translate(
            'Error copiado al portapapeles',
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static void show(dynamic error) {
    final msg = error.toString();
    AppLogger.instance.log('ui', error, StackTrace.current);
    debugPrint('Error: $msg');
    _showSnackBar(
      SnackBar(
        content: GestureDetector(
          onTap: () => _copyAndNotify(msg),
          child: Text(
            TranslationService.instance.translate(
              'Ocurrió un error inesperado. Toca para copiar el detalle.',
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 6),
      ),
    );
  }

  static void showMessage(String message, {bool isError = false}) {
    final translated = TranslationService.instance.translate(message);
    debugPrint('Message: $translated');
    _showSnackBar(
      SnackBar(
        content: Text(translated),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void _showSnackBar(SnackBar snackBar) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(snackBar);
  }
}
