import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'collections/rubix_server.dart';

/// Manages the single Isar instance for the app.
///
/// Call [open] once at startup (e.g. in main() before runApp).
/// All repositories obtain the instance via [isar].
class RubixStore {
  RubixStore._();
  static final RubixStore instance = RubixStore._();

  Isar? _isar;

  Future<Isar> open({String? directory}) async {
    if (_isar != null && _isar!.isOpen) return _isar!;
    final dir = directory ?? (await getApplicationDocumentsDirectory()).path;
    _isar = await Isar.open(
      [RubixServerSchema],
      directory: dir,
      name: 'block_os',
    );
    return _isar!;
  }

  Isar get isar {
    assert(_isar != null && _isar!.isOpen, 'RubixStore: call open() before accessing isar');
    return _isar!;
  }

  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
