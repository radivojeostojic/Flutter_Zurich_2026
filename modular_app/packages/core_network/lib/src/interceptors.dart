/// Request/response interceptors for logging, retry, and error mapping.
abstract class Interceptor {
  Future<void> onRequest(RequestContext context);
  Future<void> onResponse(ResponseContext context);
  Future<void> onError(ErrorContext context);
}

class RequestContext {
  final String method;
  final String url;
  final Map<String, String> headers;

  RequestContext({
    required this.method,
    required this.url,
    required this.headers,
  });
}

class ResponseContext {
  final int statusCode;
  final String body;
  final Duration duration;

  ResponseContext({
    required this.statusCode,
    required this.body,
    required this.duration,
  });
}

class ErrorContext {
  final Object error;
  final StackTrace stackTrace;

  ErrorContext({required this.error, required this.stackTrace});
}
