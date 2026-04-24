import 'package:isar/isar.dart';

import '../collections/block_server.dart';
import '../secrets/secret_store.dart';
import '../store.dart';

/// CRUD for [BlockServer] entries.
///
/// Auth tokens are kept out of Isar and stored via [SecretStore].
/// When a server is deleted its token is removed from the keychain too.
class ServerRepository {
  ServerRepository({BlockOsStore? store, SecretStore? secrets})
      : _store = store ?? BlockOsStore.instance,
        _secrets = secrets ?? SecretStore.instance;

  final BlockOsStore _store;
  final SecretStore _secrets;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  Future<List<BlockServer>> all() async {
    final isar = await _store.open();
    return isar.blockServers.where().findAll();
  }

  Future<BlockServer?> getById(int id) async {
    final isar = await _store.open();
    return isar.blockServers.get(id);
  }

  Future<BlockServer?> getDefault() async {
    final isar = await _store.open();
    return isar.blockServers.filter().isDefaultEqualTo(true).findFirst();
  }

  Future<String?> tokenFor(int serverId) =>
      _secrets.readServerToken(serverId);

  // ---------------------------------------------------------------------------
  // Reactive stream — use in ChangeNotifier / StreamBuilder
  // ---------------------------------------------------------------------------

  Stream<List<BlockServer>> watch() async* {
    final isar = await _store.open();
    yield* isar.blockServers.where().watch(fireImmediately: true);
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  /// Saves (insert or update) a server and optionally its token.
  Future<BlockServer> save(BlockServer server, {String? token}) async {
    final isar = await _store.open();
    await isar.writeTxn(() => isar.blockServers.put(server));
    if (token != null) {
      await _secrets.writeServerToken(server.id, token);
    }
    return server;
  }

  /// Makes [serverId] the default, clearing the flag on all others.
  Future<void> setDefault(int serverId) async {
    final isar = await _store.open();
    final all = await isar.blockServers.where().findAll();
    await isar.writeTxn(() async {
      for (final s in all) {
        s.isDefault = s.id == serverId;
        await isar.blockServers.put(s);
      }
    });
  }

  Future<void> markConnected(int serverId) async {
    final isar = await _store.open();
    final server = await isar.blockServers.get(serverId);
    if (server == null) return;
    server.lastConnectedAt = DateTime.now();
    await isar.writeTxn(() => isar.blockServers.put(server));
  }

  Future<void> delete(int serverId) async {
    final isar = await _store.open();
    await isar.writeTxn(() => isar.blockServers.delete(serverId));
    await _secrets.deleteServerToken(serverId);
  }

  Future<void> deleteAll() async {
    final all = await this.all();
    for (final s in all) {
      await delete(s.id);
    }
  }
}
