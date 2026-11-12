/// Backend API configuration.
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = 'http://192.168.1.65:5234';

  /// Page size used for list endpoints. The API caps `PageSize` server-side.
  static const int defaultPageSize = 50;
}
