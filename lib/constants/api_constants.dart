class ApiConstants {
  // Default server base URL (Hosted on Vercel)
  static const String defaultBaseUrl = 'https://project-backend-kasir.vercel.app';

  // Current active base URL
  static String baseUrl = defaultBaseUrl;

  // Endpoints
  static String get login => '$baseUrl/api/login';
  static String get logout => '$baseUrl/api/logout';
  static String get me => '$baseUrl/api/me';
  static String get users => '$baseUrl/api/users';
  static String userDetail(int id) => '$baseUrl/api/users/$id';

  static String get categories => '$baseUrl/api/categories';
  static String categoryDetail(int id) => '$baseUrl/api/categories/$id';

  static String get products => '$baseUrl/api/products';
  static String productDetail(int id) => '$baseUrl/api/products/$id';
  static String productVisibility(int id) => '$baseUrl/api/products/$id/visibility';
  static String productStock(int id) => '$baseUrl/api/products/$id/stock';

  static String get shifts => '$baseUrl/api/shifts';
  static String get shiftOpen => '$baseUrl/api/shifts/open';
  static String get shiftCurrent => '$baseUrl/api/shifts/current';
  static String get shiftClose => '$baseUrl/api/shifts/close';
  static String shiftDetail(int id) => '$baseUrl/api/shifts/$id';

  static String get orders => '$baseUrl/api/orders';
  static String orderDetail(int id) => '$baseUrl/api/orders/$id';
  static String orderStatus(int id) => '$baseUrl/api/orders/$id/status';
  static String orderPayment(int id) => '$baseUrl/api/orders/$id/payment';
  static String receipt(String token) => '$baseUrl/api/orders/receipt/$token';
}
