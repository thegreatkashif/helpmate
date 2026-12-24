import 'package:material_ui/material_ui.dart';

const ink = Color(0xff03151c);
const surface = Color(0xff10262f);
const line = Color(0xff28404a);
const mint = Color(0xff74f2cd);
const muted = Color(0xffaec3cc);
const lilac = Color(0xffc6b7ff);
const paper = Color(0xfff4fafc);
const sub = TextStyle(color: muted, fontSize: 16, height: 1.5);
const strong = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w700,
  letterSpacing: -.3,
);
final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
final theme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: mint,
    brightness: Brightness.dark,
    primary: mint,
    onPrimary: ink,
    surface: surface,
    onSurface: paper,
    outline: line,
  ),
  scaffoldBackgroundColor: ink,
  inputDecorationTheme: InputDecorationTheme(
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    filled: true,
    fillColor: surface,
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: line),
      borderRadius: BorderRadius.circular(18),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: mint, width: 1.6),
      borderRadius: BorderRadius.circular(18),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: shape,
      minimumSize: const Size(0, 58),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      textStyle: strong,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      shape: shape,
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      side: const BorderSide(color: line),
      textStyle: strong,
    ),
  ),
);

class Heading extends StatelessWidget {
  const Heading(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: MediaQuery.sizeOf(context).width < 360 ? 29 : 34,
        height: 1.16,
        letterSpacing: -1,
        fontWeight: FontWeight.w800,
        color: paper,
      ),
    ),
  );
}

/// Scrolls as one surface in compact windows. Avoids fixed-height content and
/// uses the actual available width, including split-screen and keyboard insets.
class AdaptivePage extends StatelessWidget {
  const AdaptivePage({
    super.key,
    required this.header,
    required this.intro,
    required this.body,
  });
  final Widget header, intro, body;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-.65, -1),
          radius: 1.25,
          colors: [Color(0xff103338), ink],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final split = box.maxWidth >= 700 * scale.clamp(1, 1.55);
            final pad = box.maxWidth < 360 ? 16.0 : 24.0;
            final gap = box.maxHeight < 600 ? 14.0 : 26.0;
            final content = split
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: intro),
                      const SizedBox(width: 42),
                      Expanded(child: body),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: gap,
                    children: [intro, body],
                  );
            return SingleChildScrollView(
              key: ValueKey(key),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(pad, 10, pad, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: split ? 1050 : 530,
                    minHeight: (box.maxHeight - 30).clamp(0, double.infinity),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: gap,
                    children: [header, content],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class BrandBar extends StatelessWidget {
  const BrandBar({super.key, this.back, this.trailing});
  final VoidCallback? back;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (back != null)
        BackButton(onPressed: back)
      else
        const Icon(Icons.auto_awesome_rounded, color: mint, size: 27),
      const SizedBox(width: 8),
      const Expanded(
        child: Text(
          'Helpmate',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 21,
            letterSpacing: -.7,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

class Orbit extends StatelessWidget {
  const Orbit({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final height = (size.height * (compact ? .21 : .27)).clamp(
      96.0,
      compact ? 210.0 : 310.0,
    );
    return RepaintBoundary(
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: height * 1.5,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/orbit.webp',
                cacheWidth:
                    ((height *
                                    1.5 *
                                    MediaQuery.devicePixelRatioOf(context) /
                                    128)
                                .ceil() *
                            128)
                        .clamp(256, 1008),
                gaplessPlayback: true,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: .51,
                    colors: [Colors.transparent, ink],
                    stops: [.72, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.icon,
    required this.title,
    required this.note,
    this.tint = mint,
    this.onTap,
    this.selected,
  });
  final IconData icon;
  final String title, note;
  final Color tint;
  final VoidCallback? onTap;
  final bool? selected;
  @override
  Widget build(BuildContext context) {
    final active = selected == true;
    final narrow =
        MediaQuery.sizeOf(context).width < 350 ||
        MediaQuery.textScalerOf(context).scale(16) > 24;
    return Semantics(
      selected: selected,
      button: onTap != null,
      container: true,
      child: Material(
        color: active ? const Color(0xff103732) : surface,
        shape: shape.copyWith(
          side: BorderSide(
            color: active ? mint : line,
            width: active ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(narrow ? 12 : 16),
            child: Row(
              children: [
                if (!narrow || selected == null) ...[
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: tint, size: 24),
                  ),
                  SizedBox(width: narrow ? 10 : 15),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: strong),
                      if (note.isNotEmpty)
                        Text(
                          note,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 6),
                  Icon(
                    selected == null
                        ? Icons.arrow_forward_rounded
                        : active
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: active || selected == null ? tint : muted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
