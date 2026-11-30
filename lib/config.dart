/// Base URL of the Django REST Framework backend.
///
/// 10.0.2.2 is the alias the Android emulator uses for the host machine's
/// localhost, so the usual run target needs no flag. Everything else overrides
/// it, for example --dart-define=API_BASE_URL=http://localhost:8000 for Chrome.
/// The value is a compile time constant, so a changed flag only takes effect
/// after a full restart, not on hot reload.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);
