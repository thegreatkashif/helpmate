import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

enum InstallIssue { invalid, storage, cancelled, busy, checksum }

typedef InstalledModel = ({String digest, int size});

class _DigestSink implements Sink<Digest> {
  late String value;
  @override
  void add(Digest digest) => value = digest.toString();
  @override
  void close() {}
}

/// One private model slot. A same-directory rename publishes a complete import.
class ModelStore {
  ModelStore(this.directory);
  final Directory directory;
  static const reserve = 256 * 1024 * 1024;
  static final _filename = RegExp(r'^([a-f0-9]{64})\.gguf$');
  // Separate screens can open the same slot in this isolate. Keep it reserved
  // until the operation and any partial-file cleanup have both finished.
  static final _busy = <Uri>{};

  Future<T> _exclusive<T>(Future<T> Function() action) async {
    final slot = directory.absolute.uri.normalizePath();
    if (!_busy.add(slot)) throw InstallIssue.busy;
    try {
      return await action();
    } finally {
      _busy.remove(slot);
    }
  }

  Future<InstalledModel?> current() async {
    await directory.create(recursive: true);
    await for (final entry in directory.list(followLinks: false)) {
      final match = _filename.firstMatch(entry.uri.pathSegments.last);
      if (entry is File && match != null) {
        return (digest: match[1]!, size: await entry.length());
      }
    }
    return null;
  }

  Future<void> remove(InstalledModel model) => _exclusive(() async {
    if (await current() != model) throw InstallIssue.busy;
    await File('${directory.path}/${model.digest}.gguf').delete();
  });

  Future<InstalledModel> install({
    required String name,
    required int size,
    required int available,
    required Stream<List<int>> bytes,
    required void Function(double) progress,
    required bool Function() cancelled,
    String expectedHash = '',
  }) => _exclusive(() async {
    if (cancelled()) throw InstallIssue.cancelled;
    final temp = File('${directory.path}/import.part');
    try {
      if (await current() != null) throw InstallIssue.busy;
      if (await temp.exists()) await temp.delete();
      if (!name.toLowerCase().endsWith('.gguf') || size < 128) {
        throw InstallIssue.invalid;
      }
      if (size + reserve > available) throw InstallIssue.storage;
      final header = BytesBuilder();
      final output = _DigestSink();
      final hash = sha256.startChunkedConversion(output);
      final file = await temp.open(mode: FileMode.write);
      var total = 0;
      try {
        if (cancelled()) throw InstallIssue.cancelled;
        await for (final block in bytes) {
          if (cancelled()) throw InstallIssue.cancelled;
          total += block.length;
          if (total > size) throw InstallIssue.invalid;
          if (header.length < 24) {
            header.add(block.take(24 - header.length).toList());
            if (header.length == 24) _checkHeader(header.toBytes(), size);
          }
          hash.add(block);
          await file.writeFrom(block);
          progress(total / size);
        }
        if (total != size) throw InstallIssue.invalid;
        hash.close();
        if (expectedHash.isNotEmpty &&
            expectedHash.toLowerCase() != output.value) {
          throw InstallIssue.checksum;
        }
        await file.flush();
      } finally {
        await file.close();
      }
      if (cancelled()) throw InstallIssue.cancelled;
      await temp.rename('${directory.path}/${output.value}.gguf');
      return (digest: output.value, size: size);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  });

  // Basic GGUF envelope checks only. No parsing or execution of tensor data.
  void _checkHeader(Uint8List data, int size) {
    final view = ByteData.sublistView(data);
    final version = view.getUint32(4, Endian.little);
    final tensors = view.getInt64(8, Endian.little);
    final metadata = view.getInt64(16, Endian.little);
    if (String.fromCharCodes(data.take(4)) != 'GGUF' ||
        (version != 2 && version != 3) ||
        tensors < 1 ||
        metadata < 1 ||
        tensors > size ~/ 24 ||
        metadata > size ~/ 12) {
      throw InstallIssue.invalid;
    }
  }
}
