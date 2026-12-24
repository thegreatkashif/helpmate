import 'package:material_ui/material_ui.dart';

import 'account.dart';
import 'document_page.dart';
import 'l10n/app_localizations.dart';
import 'letter_page.dart';
import 'model_page.dart';
import 'plans.dart';
import 'speech_page.dart';
import 'studio.dart';
import 'theme.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) {
        final stacked =
            box.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(16) > 21;
        final voice = _Tool(
          t.speak,
          t.voiceShort,
          Icons.graphic_eq_rounded,
          lilac,
          const SpeechPage(),
        );
        final write = _Tool(
          t.write,
          t.writeShort,
          Icons.edit_note_rounded,
          const Color(0xffffc594),
          const LetterPage(),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Material(
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(26),
              child: Ink(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xffbfffe6), mint, Color(0xff5fc9ce)],
                  ),
                ),
                child: InkWell(
                  onTap: () => _open(context, const DocumentPage()),
                  child: Stack(
                    children: [
                      if (!stacked)
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: ExcludeSemantics(
                            child: CustomPaint(
                              size: Size(102, 132),
                              painter: _Sheets(),
                            ),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          21,
                          20,
                          stacked ? 20 : 100,
                          22,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.document_scanner_outlined,
                                  color: ink,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    t.offline,
                                    style: const TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            Text(
                              t.paper,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: ink,
                                letterSpacing: -.7,
                              ),
                            ),
                            Text(
                              t.paperHint,
                              style: const TextStyle(
                                color: Color(0xff104149),
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (stacked) ...[
              voice,
              write,
            ] else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Expanded(child: voice),
                    Expanded(child: write),
                  ],
                ),
              ),
            Tile(
              icon: Icons.auto_fix_high_rounded,
              title: t.studio,
              note: t.studioHint,
              onTap: () => _open(context, const Studio()),
            ),
            const SizedBox(height: 1),
            Material(
              color: surface,
              shape: shape.copyWith(side: const BorderSide(color: line)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final item in <(IconData, String, Widget)>[
                    (Icons.memory_rounded, t.models, const ModelPage()),
                    (Icons.layers_outlined, t.plans, const PlansPage()),
                    (
                      Icons.person_outline_rounded,
                      t.account,
                      const AccountPage(),
                    ),
                  ]) ...[
                    if (item.$1 != Icons.memory_rounded)
                      const Divider(
                        indent: 56,
                        endIndent: 16,
                        height: 1,
                        color: line,
                      ),
                    ListTile(
                      leading: Icon(item.$1, color: muted),
                      title: Text(
                        item.$2,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: muted,
                      ),
                      onTap: () => _open(context, item.$3),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class _Tool extends StatelessWidget {
  const _Tool(this.title, this.hint, this.icon, this.tint, this.page);
  final String title, hint;
  final IconData icon;
  final Color tint;
  final Widget page;
  @override
  Widget build(BuildContext context) => Material(
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(22),
    child: Ink(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(tint.withValues(alpha: .15), surface),
            surface,
          ],
        ),
        border: Border.all(color: tint.withValues(alpha: .2)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: InkWell(
        onTap: () => _open(context, page),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 32, color: tint),
                  const Icon(Icons.north_east_rounded, color: muted, size: 19),
                ],
              ),
              const SizedBox(height: 14),
              Text(title, style: strong),
              Text(hint, style: sub.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Sheets extends CustomPainter {
  const _Sheets();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    canvas.translate(59, 72);
    for (final (angle, color) in [
      (-.18, const Color(0x40113b47)),
      (.03, const Color(0xff37b6ad)),
      (.23, const Color(0xffedfffa)),
    ]) {
      canvas.save();
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-34, -44, 68, 88),
          const Radius.circular(10),
        ),
        p..color = color,
      );
      if (angle > .2) {
        for (final y in [-24.0, -10.0, 4.0, 18.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(-22, y, y == 18 ? 26 : 44, 5),
              const Radius.circular(3),
            ),
            p..color = y == -24 ? ink : const Color(0xff78bbb3),
          );
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Sheets oldDelegate) => false;
}
