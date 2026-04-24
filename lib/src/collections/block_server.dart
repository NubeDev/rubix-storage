import 'package:isar/isar.dart';

part 'block_server.g.dart';

/// A Block OS server connection entry.
/// The auth token is NOT stored here — use [SecretStore.writeServerToken].
@collection
class BlockServer {
  Id id = Isar.autoIncrement;

  /// Human-readable label, e.g. "Office Rack", "Site A".
  late String name;

  /// Base URL including scheme and optional port, e.g. "http://192.168.1.10:8080".
  @Index(unique: true)
  late String baseUrl;

  /// Whether this is the active/default server the app connects to on launch.
  bool isDefault = false;

  DateTime createdAt = DateTime.now();
  DateTime? lastConnectedAt;
}
