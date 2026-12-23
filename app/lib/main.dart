import 'studio.dart';
import 'play_test_store.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'account.dart';
import 'device.dart';
import 'doctor.dart';
import 'document_page.dart';
import 'l10n/app_localizations.dart';
import 'letter_page.dart';
import 'theme.dart';
import 'speech_page.dart';
import 'model_page.dart';
import 'plans.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Helpmate());
  Registration.launch();
  PlayTestStore.start();
}

class Helpmate extends StatefulWidget {
  const Helpmate({super.key, this.catalog, this.measure = readDevice});
  final String? catalog;
  final Future<DeviceProfile> Function() measure;
  @override
  State<Helpmate> createState() => _HelpmateState();
}

class _HelpmateState extends State<Helpmate> {
  String language = 'en';
  int step = 0;
  late final rules =
      (widget.catalog == null
              ? rootBundle.loadString('assets/models.json')
              : Future.value(widget.catalog!))
          .then(ModelRecommender.new);
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Helpmate',
    theme: theme,
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(builder: _screen),
  );
  void go(int page) => setState(() => step = page);

  Widget _screen(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    final bar = BrandBar(
      back: step == 0 ? null : () => go(step - 1),
      trailing: step == 2
          ? IconButton(
              tooltip: t.changeLanguage,
              onPressed: () => go(0),
              icon: const Icon(Icons.translate_rounded, color: mint),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int n = 0; n < 2; n++)
                  Container(
                    width: 22,
                    height: 5,
                    margin: const EdgeInsets.only(left: 5),
                    decoration: BoxDecoration(
                      color: n <= step ? mint : line,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
              ],
            ),
    );
    final intro = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Orbit(compact: step != 0),
        Heading([t.welcome, t.doctor, t.headline][step]),
        if (step == 0) Text(t.intro, textAlign: TextAlign.center, style: sub),
      ],
    );
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (done, _) {
        if (!done && step > 0) go(step - 1);
      },
      child: AdaptivePage(
        key: ValueKey(step),
        header: bar,
        intro: intro,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            if (step == 0) ...[
              for (final (code, label, icon) in [
                ('en', 'English', Icons.language_rounded),
                ('hi', 'हिन्दी', Icons.translate_rounded),
              ])
                Tile(
                  icon: icon,
                  title: label,
                  note: '',
                  selected: language == code,
                  onTap: () => setState(() => language = code),
                ),
            ] else if (step == 1)
              _DeviceCard(measure: widget.measure, rules: rules)
            else ...[
              _DocumentCard(onOpen: () => open(const DocumentPage())),
              Tile(
                icon: Icons.graphic_eq_rounded,
                title: t.speak,
                note: t.speechHint,
                tint: lilac,
                onTap: () => open(const SpeechPage()),
              ),
              Tile(
                icon: Icons.edit_outlined,
                title: t.write,
                note: t.letterHint,
                tint: lilac,
                onTap: () => open(const LetterPage()),
              ),
              Tile(
                icon: Icons.auto_fix_high_rounded,
                title: t.studio,
                note: t.studioHint,
                onTap: () => open(const Studio()),
              ),
              Tile(
                icon: Icons.memory_rounded,
                title: t.models,
                note: t.manage,
                onTap: () => open(const ModelPage()),
              ),
              Tile(
                icon: Icons.layers_outlined,
                title: t.plans,
                note: t.forever,
                tint: lilac,
                onTap: () => open(const PlansPage()),
              ),
              Tile(
                icon: Icons.person_outline,
                title: t.account,
                note: '',
                onTap: () => open(const AccountPage()),
              ),
            ],
            if (step < 2) ...[
              const SizedBox(height: 2),
              FilledButton(
                onPressed: () => go(step + 1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        step == 0 ? t.next : t.home,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.arrow_forward_rounded),
                  ],
                ),
              ),
            ],
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 7,
              children: [
                const Icon(Icons.shield_outlined, size: 17, color: muted),
                Text(
                  t.private,
                  style: const TextStyle(color: muted, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceCard extends StatefulWidget {
  const _DeviceCard({required this.measure, required this.rules});
  final Future<DeviceProfile> Function() measure;
  final Future<ModelRecommender> rules;
  @override
  State<_DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<_DeviceCard> {
  late final result = (widget.measure(), widget.rules).wait;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: result,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(t.unknown, style: sub);
        if (!snapshot.hasData) return Text(t.check, style: sub);
        final (p, rules) = snapshot.requireData;
        final info = rules.explain(
          p,
          t.localeName,
          unknown: t.unknown,
          space: t.space,
          fit: t.fit,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [Color(0xff174643), Color(0xff132d3e)],
                ),
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  info,
                  style: strong.copyWith(color: mint, height: 1.4),
                ),
              ),
            ),
            Text(t.details, style: sub),
            for (final (icon, label, value) in [
              (Icons.devices_rounded, p.platform, p.abi),
              (Icons.memory, t.memory, '${p.ramGB.toStringAsFixed(1)} GB'),
              (
                Icons.storage_rounded,
                t.disk,
                '${p.freeGB.toStringAsFixed(1)} GB',
              ),
              (Icons.developer_board, t.cores, '${p.cores}'),
            ])
              Row(
                children: [
                  Icon(icon, color: muted, size: 21),
                  const SizedBox(width: 10),
                  Expanded(child: Text(label, style: sub)),
                  Flexible(
                    child: Text(value, style: strong, textAlign: TextAlign.end),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.onOpen});
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      container: true,
      child: Material(
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xffbcffe3), mint, Color(0xff67d2e0)],
            ),
          ),
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.document_scanner_outlined,
                        color: ink,
                        size: 30,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.offline,
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const CircleAvatar(
                        backgroundColor: ink,
                        foregroundColor: mint,
                        child: Icon(Icons.arrow_outward_rounded),
                      ),
                    ],
                  ),
                  Text(
                    t.paper,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 25,
                      letterSpacing: -.6,
                    ),
                  ),
                  Text(
                    t.paperHint,
                    style: const TextStyle(color: ink, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
