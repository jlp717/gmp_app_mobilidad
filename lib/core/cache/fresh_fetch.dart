/// Skip network refetch on resume/rebuild when the last successful fetch
/// is still inside the given ttl. Pull-to-refresh always passes forceRefresh.
const Duration kDefaultUiFreshness = Duration(minutes: 10);

bool isUiDataFresh(
  DateTime? lastFetch, {
  Duration ttl = kDefaultUiFreshness,
  DateTime? now,
}) {
  if (lastFetch == null) return false;
  return (now ?? DateTime.now()).difference(lastFetch) < ttl;
}

/// La pestaña de comisiones se queda montada al cambiar de pantalla.
/// Al volver a ella, o al reabrir la app, hay que pedir otra vez la venta
/// si la última carga ya no está fresca. Si no, diciembre se queda días
/// en la cifra de la primera visita.
bool shouldRefreshKeptAlivePage({
  required bool becameVisible,
  required bool loading,
  required DateTime? lastFetch,
  DateTime? now,
}) {
  if (!becameVisible || loading) return false;
  return !isUiDataFresh(lastFetch, now: now);
}
