import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

class LoggingInterceptor extends Interceptor {
  final Logger log = Logger('Dio Interceptor');

  String _formatRequestBody(dynamic data) {
    try {
      if (data is Map || data is List) {
        return const JsonEncoder.withIndent('  ').convert(data);
      } else if (data is FormData) {
        final fields = data.fields
            .map((e) => '${e.key}: ${e.value}')
            .join(', ');
        final files = data.files
            .map((e) => '${e.key}: ${e.value.filename}')
            .join(', ');
        return 'FormData: { fields: {$fields}, files: {$files} }';
      } else {
        return data.toString();
      }
    } catch (e) {
      return 'Could not format request body: $e';
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log
      ..fine('➡️ Request [${options.method}] => URL: ${options.uri}')
      ..fine('➡️ Headers: ${options.headers}')
      ..info('➡️ On Send Progress: ${options.onSendProgress}');

    if (options.data != null) {
      log.fine('➡️ Body: ${_formatRequestBody(options.data)}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    log.fine('Response: ${response.requestOptions.uri}');
    if (response.data is String) {
      try {
        jsonDecode(response.data as String);
      } catch (_) {}
    }
    if (response.statusCode == 304) {
      log.shout('cache hit: ${response.requestOptions.uri}');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    log
      ..severe('Error: ${err.requestOptions.uri}')
      ..severe('Error: ${err.response?.data}')
      ..severe('Error: ${err.response?.statusCode}');
    super.onError(err, handler);
  }
}
