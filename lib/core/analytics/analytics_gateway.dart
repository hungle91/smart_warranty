/// Thin seam over Firebase so the service can be tested without the plugin.
abstract interface class AnalyticsGateway {
  /// False when Firebase cannot start (no `google-services.json`, no Play
  /// Services); the caller then stays on `NoopAnalytics`.
  Future<bool> init();
  Future<void> setCollectionEnabled(bool enabled);
  Future<void> logEvent(String name, Map<String, Object> params);
  Future<void> setKey(String key, Object value);
}
