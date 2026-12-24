import 'dashboard.dart';
import 'play_test_store.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'account.dart';
import 'device.dart';
import 'doctor.dart';
import 'l10n/app_localizations.dart';
import 'theme.dart';

const _languageKey = 'preferred-language';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? saved;
  try {
    saved = await Registration.storage
        .read(key: _languageKey)
        .timeout(const Duration(milliseconds: 450));
  } catch (_) {
    // Secure storage may be unavailable. Setup must still work offline.
  }
  runApp(Helpmate(startLanguage: saved));
  Registration.launch();
  PlayTestStore.start();
}

class Helpmate extends StatefulWidget {
  const Helpmate({
    super.key,
    this.startLanguage,
    this.catalog,
    this.measure = readDevice,
  });
  final String? startLanguage;
  final String? catalog;
  final Future<DeviceProfile> Function() measure;
  @override
  State<Helpmate> createState() => _HelpmateState();
}

class _HelpmateState extends State<Helpmate> {
  late String language = widget.startLanguage == 'hi' ? 'hi' : 'en';
  late int step = const ['en', 'hi'].contains(widget.startLanguage) ? 2 : 0;
  Future<void> remember() async {
    try {
      await Registration.storage.write(key: _languageKey, value: language);
    } catch (_) {
      // Preferences are optional.
    }
  }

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
  void go(int page) {
    setState(() => step = page);
    if (page == 2 && widget.catalog == null) remember();
  }

  Widget _screen(BuildContext context) {
    final t = AppLocalizations.of(context)!;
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
        if (step != 2 || MediaQuery.sizeOf(context).width >= 700)
          Orbit(compact: step != 0)
        else
          const SizedBox(height: 2),
        Heading([t.welcome, t.doctor, t.headline][step]),
        if (step == 0) Text(t.intro, textAlign: TextAlign.center, style: sub),
      ],
    );
    return PopScope(
      canPop: step != 1,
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
            else
              const Dashboard(),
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
