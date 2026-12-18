import 'package:material_ui/material_ui.dart';

final theme = ThemeData(
  scaffoldBackgroundColor: const Color(0xfff7f8f4),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xff006256),
    primary: const Color(0xff00594e),
    onPrimary: Colors.white,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 58),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  ),
);

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 34,
        height: 1.22,
        fontWeight: FontWeight.w800,
        color: Color(0xff132f31),
      ),
    ),
  );
}
