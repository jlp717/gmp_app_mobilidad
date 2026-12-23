import 'package:flutter_test/flutter_test.dart';
import 'package:gmp_app_mobilidad/core/cache/fresh_fetch.dart';

void main() {
  final now = DateTime(2026, 12, 23, 10, 9);

  test('al volver a Comisiones tras 10 minutos se pide la venta otra vez', () {
    expect(
      shouldRefreshKeptAlivePage(
        becameVisible: true,
        loading: false,
        lastFetch: now.subtract(const Duration(days: 4)),
        now: now,
      ),
      isTrue,
    );
  });

  test('si la carga es de hace un minuto no se vuelve a pedir', () {
    expect(
      shouldRefreshKeptAlivePage(
        becameVisible: true,
        loading: false,
        lastFetch: now.subtract(const Duration(minutes: 1)),
        now: now,
      ),
      isFalse,
    );
  });

  test('mientras carga no se lanza otra petición', () {
    expect(
      shouldRefreshKeptAlivePage(
        becameVisible: true,
        loading: true,
        lastFetch: now.subtract(const Duration(days: 4)),
        now: now,
      ),
      isFalse,
    );
  });

  test('si la pestaña no acaba de mostrarse no se recarga', () {
    expect(
      shouldRefreshKeptAlivePage(
        becameVisible: false,
        loading: false,
        lastFetch: now.subtract(const Duration(days: 4)),
        now: now,
      ),
      isFalse,
    );
  });
}
