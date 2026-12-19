import 'dart:io';

import 'package:helpmate/explanation.dart';

Future<void> main(List<String> arguments) async {
  final answer = await Explanation()
      .generate(
        arguments.single,
        'The library is closed on Monday for repairs. It reopens on Tuesday.',
        hindi: false,
      )
      .join();
  if (answer.trim().isEmpty) throw StateError('Empty response');
  stdout.writeln(answer);
}
