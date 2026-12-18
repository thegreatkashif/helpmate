import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/model_store.dart';

void main() {
  late ModelStore store;
  late Directory dir;
  late Uint8List bytes;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp();
    store = ModelStore(dir);
    bytes = Uint8List(512)
      ..setAll(0, 'GGUF'.codeUnits)
      ..[4] = 3
      ..[8] = 1
      ..[16] = 1;
  });
  tearDown(() => dir.delete(recursive: true));
  final progress = <double>[];
  Future<InstalledModel> add({
    int size = 512,
    String name = '../../file.GGUF',
    int available = 999999999,
    String hash = '',
    bool cancel = false,
    Stream<List<int>>? stream,
  }) {
    progress.clear();
    return store.install(
      name: name,
      size: size,
      available: available,
      expectedHash: hash,
      bytes:
          stream ??
          Stream.fromIterable([bytes.sublist(0, 6), bytes.sublist(6)]),
      progress: progress.add,
      cancelled: () => cancel && progress.isNotEmpty,
    );
  }

  test('split header, hash, restart, no overwrite, removal', () async {
    final digest = sha256.convert(bytes).toString();
    final model = await add(hash: digest.toUpperCase());
    expect(model.digest, digest);
    expect(progress, [6 / 512, 1.0]);
    expect(await ModelStore(dir).current(), model);
    expect(await File('${dir.path}/$digest.gguf').readAsBytes(), bytes);
    await expectLater(add(), throwsA(InstallIssue.busy));
    await store.remove(model);
    expect(await store.current(), isNull);
  });
  test(
    'reject invalid extension, version, magic, counts and short input',
    () async {
      await expectLater(add(name: 'x.bin'), throwsA(InstallIssue.invalid));
      for (final index in [0, 4, 8, 16]) {
        final old = bytes[index];
        bytes[index] = 0;
        await expectLater(add(), throwsA(InstallIssue.invalid));
        bytes[index] = old;
      }
      for (final n in [0, 511, 513]) {
        await expectLater(add(size: n), throwsA(InstallIssue.invalid));
      }
      expect(await dir.list().toList(), isEmpty);
    },
  );
  test('space reserve, cancellation, interrupted stream and mismatch leave no model', () async {
    await expectLater(
      add(available: ModelStore.reserve),
      throwsA(InstallIssue.storage),
    );
    await expectLater(add(cancel: true), throwsA(InstallIssue.cancelled));
    await expectLater(
      add(stream: Stream.error(const FileSystemException())),
      throwsA(isA<FileSystemException>()),
    );
    await expectLater(add(hash: 'f' * 64), throwsA(InstallIssue.checksum));
    expect(await dir.list().toList(), isEmpty);
  });
  test(
    'stale partial replaced on retry and simultaneous install refused',
    () async {
      await File('${dir.path}/import.part').writeAsString('interrupted');
      bytes[4] = 2;
      final first = add();
      await expectLater(add(), throwsA(InstallIssue.busy));
      await first;
      expect(await dir.list().toList(), hasLength(1));
    },
  );

  test('a second store cannot replace an active partial import', () async {
    final first = store;
    final second = ModelStore(Directory('${dir.path}/.'));
    Stream<List<int>> overlapping() async* {
      yield bytes.sublist(0, 128);
      store = second;
      await expectLater(add(), throwsA(InstallIssue.busy));
      yield bytes.sublist(128);
    }

    final model = await add(stream: overlapping());
    expect(await first.current(), model);
    await second.remove(model);
    expect(await first.current(), isNull);
  });

  test('removal reserves the slot until deletion completes', () async {
    final model = await add();
    final removal = store.remove(model);
    await expectLater(
      ModelStore(dir).remove(model),
      throwsA(InstallIssue.busy),
    );
    await removal;
    expect(await add(), model);
  });

  test('cancellation before transfer never reads the source', () async {
    var opened = false;
    Stream<List<int>> source() async* {
      opened = true;
      yield bytes;
    }

    await expectLater(
      store.install(
        name: 'test.gguf',
        size: bytes.length,
        available: ModelStore.reserve + bytes.length,
        bytes: source(),
        progress: (_) {},
        cancelled: () => true,
      ),
      throwsA(InstallIssue.cancelled),
    );
    expect(opened, isFalse);
    expect(await dir.list().toList(), isEmpty);
  });
}
