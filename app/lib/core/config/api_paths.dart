/// The backend's indicative API contract is centralized for deployment alignment.
abstract final class ApiPaths {
  static const groups = '/groups';
  static const events = '/events';
  static const profile = '/users/me';
  static const notifications = '/notifications';
  static const quickPlan = '/quick-plan';
  static String group(String id) => '/groups/$id';
  static String event(String id) => '/events/$id';
  static String plan(String id) => '/plans/$id';
  static String importJob(String id) => '/import/$id';
}
