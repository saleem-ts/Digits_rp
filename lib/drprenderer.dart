import 'dart:convert';
import 'package:flutter/services.dart';

class DigitsDrpRenderer {
  static const MethodChannel _channel = MethodChannel('digits_drp_renderer');

  static Future<Uint8List> renderPdfBytes({
    required String drpJson,
    Map<String, dynamic> parameters = const {},
    Map<String, dynamic> datasets = const {},
  }) async {
    final bytes = await _channel.invokeMethod<Uint8List>('renderPdfBytes', {
      'drpJson': drpJson,
      'parametersJson': jsonEncode(parameters),
      'datasetsJson': jsonEncode(datasets),
    });
    if (bytes == null || bytes.isEmpty) {
      throw StateError('DRP renderer returned an empty PDF.');
    }
    return bytes;
  }

  static Future<String> renderPdfFilePath({
    required String drpJson,
    Map<String, dynamic> parameters = const {},
    Map<String, dynamic> datasets = const {},
  }) async {
    final path = await _channel.invokeMethod<String>('renderPdfFilePath', {
      'drpJson': drpJson,
      'parametersJson': jsonEncode(parameters),
      'datasetsJson': jsonEncode(datasets),
    });
    if (path == null || path.isEmpty) {
      throw StateError('DRP renderer returned no PDF file path.');
    }
    return path;
  }
}
