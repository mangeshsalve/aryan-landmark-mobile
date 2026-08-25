/// Centralized route path constants — feature widgets navigate via
/// `context.go(RoutePaths.x)`, never with hard-coded path strings
/// (CLAUDE.md section 11).
abstract final class RoutePaths {
  static const String splash = '/';
  static const String login = '/login';

  // Authenticated application shell branches (CLAUDE.md section 9).
  static const String dashboard = '/dashboard';
  static const String customers = '/customers';
  static const String properties = '/properties';
  static const String inquiries = '/inquiries';

  // Pushed on top of the shell, not a bottom-nav/rail destination.
  static const String profile = '/profile';

  // Nested under the customers branch. Backed by `GET /customers/{id}` —
  // the id is authoritative; any `extra` passed from the list is only an
  // optimistic preview while that fetch is in flight.
  static String customerDetail(String customerId) => '$customers/$customerId';

  static const String createCustomer = '$customers/create';

  // Nested under the properties branch. Backed by `GET /properties/{id}` —
  // the id is authoritative; any `extra` passed from the list is only an
  // optimistic preview while that fetch is in flight.
  static String propertyDetail(String propertyId) => '$properties/$propertyId';

  static const String createProperty = '$properties/create';

  // Nested under the inquiries branch. Backed by `GET /inquiries/{id}` —
  // the id is authoritative; any `extra` passed from the list is only an
  // optimistic preview while that fetch is in flight.
  static String inquiryDetail(String inquiryId) => '$inquiries/$inquiryId';

  static const String createInquiry = '$inquiries/create';

  // Backed by `GET /inquiries/{id}/matches` — the id is authoritative;
  // the match list itself is always fetched fresh, never passed via
  // `extra` (CLAUDE.md Phase 12 Part 13).
  static String inquiryMatches(String inquiryId) => '${inquiryDetail(inquiryId)}/matches';

  // Unauthenticated, reachable regardless of session state — see the
  // `_redirect` exemption in app_router.dart (CLAUDE.md Phase 8
  // sections 9, 10).
  static const String publicProperties = '/public-properties';
}
