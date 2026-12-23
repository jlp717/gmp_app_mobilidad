import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gmp_app_mobilidad/core/cache/cache_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  const secureStorageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  late Directory cacheDirectory;
  final secureValues = <String, String>{};

  setUpAll(() async {
    cacheDirectory = await Directory.systemTemp.createTemp('cache_expiry_');
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
      return cacheDirectory.path;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
      final args = Map<String, dynamic>.from(call.arguments as Map);
      final key = args['key'] as String?;
      switch (call.method) {
        case 'write':
          secureValues[key!] = args['value'] as String;
          return null;
        case 'read':
          return secureValues[key];
        case 'delete':
          secureValues.remove(key);
          return null;
        case 'deleteAll':
          secureValues.clear();
          return null;
      }
      return null;
    });
    await CacheService.init();
  });

  tearDown(() async {
    await CacheService.clearAll();
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  test('una venta guardada sin caducidad no se sirve como si fuera de hoy',
      () async {
    await CacheService.set<Map<String, dynamic>>(
      'commissions_probe',
      {'diciembre': 40132.36},
      ttl: const Duration(minutes: 15),
    );
    expect(
      CacheService.get<Map<String, dynamic>>('commissions_probe'),
      isNotNull,
    );

    final metadata = Hive.box<dynamic>('cache_metadata');
    final expiryKeys = metadata.keys
        .where((key) => key.toString().endsWith('_expiry'))
        .toList();
    expect(expiryKeys, isNotEmpty);
    for (final key in expiryKeys) {
      await metadata.delete(key);
    }
    CacheService.clearMemoryCache();

    expect(CacheService.get<Map<String, dynamic>>('commissions_probe'), isNull);
  });
}
