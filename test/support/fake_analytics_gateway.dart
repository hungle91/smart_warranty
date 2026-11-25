import 'package:smart_warranty/core/analytics/analytics_gateway.dart';

class FakeAnalyticsGateway implements AnalyticsGateway {
  bool initOk = true;
  int initCalls = 0;
  final collectionCalls = <bool>[];
  final events = <(String, Map<String, Object>)>[];
  final keys = <String, Object>{};

  @override
  Future<bool> init() async {
    initCalls++;
    return initOk;
  }

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      collectionCalls.add(enabled);

  @override
  Future<void> logEvent(String name, Map<String, Object> params) async =>
      events.add((name, params));

  @override
  Future<void> setKey(String key, Object value) async => keys[key] = value;
}
