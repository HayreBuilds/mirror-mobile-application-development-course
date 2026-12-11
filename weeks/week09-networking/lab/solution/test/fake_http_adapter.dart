import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Replaces dio's network layer with a function. Each test decides what
/// the "server" answers, so no socket is opened and no backend is needed.
///
/// Usage:
///   dio.httpClientAdapter = FakeHttpAdapter((req) => FakeResponse.json(200, {...}));
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  final Future<FakeResponse> Function(RequestOptions request) handler;

  /// Every request dio sent, for assertions.
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = await handler(options);
    if (response.delay != null) {
      await Future<void>.delayed(response.delay!);
    }
    return ResponseBody.fromString(
      response.body,
      response.status,
      headers: {
        Headers.contentTypeHeader: [response.contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeResponse {
  const FakeResponse(
    this.status,
    this.body, {
    this.contentType = 'application/json; charset=utf-8',
    this.delay,
  });

  FakeResponse.json(this.status, Object body, {this.delay})
      : body = jsonEncode(body),
        contentType = 'application/json; charset=utf-8';

  final int status;
  final String body;
  final String contentType;
  final Duration? delay;
}
