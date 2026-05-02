import 'package:isar/isar.dart';

import '../collections/rubix_server.dart';
import '../secrets/secret_store.dart';
import '../store.dart';

/// CRUD for [RubixServer] entries.
///
/// Auth tokens are kept out of Isar and stored via [SecretStore].
/// When a server is deleted its token is removed from the keychain too.
class ServerRepository {
  ServerRepository({RubixStore? store, SecretStore? secrets})
      : _store = store ?? RubixStore.instance,
        _secrets = secrets ?? SecretStore.instance;

  final RubixStore _store;
  final SecretStore _secrets;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  Future<List<RubixServer>> all() async {
    final isar = await _store.open();
    return isar.rubixServers.where().findAll();
  }

  Future<RubixServer?> getById(int id) async {
    final isar = await _store.open();
    return isar.rubixServers.get(id);
  }

  Future<RubixServer?> getDefault() async {
    final isar = await _store.open();
    return isar.rubixServers.filter().isDefaultEqualTo(true).findFirst();
  }

  Future<String?> tokenFor(int serverId) =>
      _secrets.readServerToken(serverId);

  // ---------------------------------------------------------------------------
  // Reactive stream — use in ChangeNotifier / StreamBuilder
  // ---------------------------------------------------------------------------

  Stream<List<RubixServer>> watch() async* {
    final isar = await _store.open();
    yield* isar.rubixServers.where().watch(fireImmediately: true);
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  /// Saves (insert or update) a server and optionally its token.
  Future<RubixServer> save(RubixServer server, {String? token}) async {
    final isar = await _store.open();
    await isar.writeTxn(() => isar.rubixServers.put(server));
    if (token != null) {
      await _secrets.writeServerToken(server.id, token);
    }
    return server;
  }

  /// Makes [serverId] the default, clearing the flag on all others.
  Future<void> setDefault(int serverId) async {
    final isar = await _store.open();
    final all = await isar.rubixServers.where().findAll();
    await isar.writeTxn(() async {
      for (final s in all) {
        s.isDefault = s.id == serverId;
        await isar.rubixServers.put(s);
      }
    });
  }

  Future<void> markConnected(int serverId) async {
    final isar = await _store.open();
    final server = await isar.rubixServers.get(serverId);
    if (server == null) return;
    server.lastConnectedAt = DateTime.now();
    await isar.writeTxn(() => isar.rubixServers.put(server));
  }

  Future<void> delete(int serverId) async {
    final isar = await _store.open();
    await isar.writeTxn(() => isar.rubixServers.delete(serverId));
    await _secrets.deleteServerToken(serverId);
  }

  Future<void> deleteAll() async {
    final all = await this.all();
    for (final s in all) {
      await delete(s.id);
    }
  }
}
