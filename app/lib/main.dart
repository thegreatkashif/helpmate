import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'device.dart';
import 'doctor.dart';
import 'l10n/app_localizations.dart';
import 'theme.dart';
import 'model_page.dart';

void main() => runApp(const Helpmate());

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
  late final reading = Future.wait<Object>([
    widget.measure(),
    widget.catalog == null
        ? rootBundle.loadString('assets/models.json')
        : Future.value(widget.catalog!),
  ]);
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Helpmate',
    theme: theme,
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) {
        final t = AppLocalizations.of(context)!;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 18,
                    children: [
                      Row(
                        children: [
                          if (step > 0)
                            BackButton(onPressed: () => setState(() => step--)),
                          const CircleAvatar(
                            backgroundColor: Color(0xff00594e),
                            child: Icon(
                              Icons.volunteer_activism,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Helpmate',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 21,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (step == 0) ...[
                        Heading(t.welcome),
                        Text(t.intro, style: const TextStyle(fontSize: 18)),
                        for (final (code, name) in [
                          ('en', 'English'),
                          ('hi', 'हिन्दी'),
                        ])
                          Semantics(
                            selected: language == code,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: language == code
                                    ? const Color(0xffd8f4e8)
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                padding: const EdgeInsets.all(20),
                              ),
                              onPressed: () => setState(() => language = code),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ),
                                  Icon(
                                    language == code
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ] else if (step == 1) ...[
                        Heading(t.doctor),
                        FutureBuilder(
                          future: reading,
                          builder: (context, snapshot) {
                            if (snapshot.hasError) return Text(t.unknown);
                            if (!snapshot.hasData) return Text(t.check);
                            final p = snapshot.data!.first as DeviceProfile;
                            final result =
                                ModelRecommender(snapshot.data!.last as String)
                                    .explain(
                                      p,
                                      language,
                                      unknown: t.unknown,
                                      space: t.space,
                                      fit: t.fit,
                                    );
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 12,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xff00594e),
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  padding: const EdgeInsets.all(22),
                                  child: Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      result,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                Text('${p.platform}  •  ${p.abi}'),
                                for (final line in [
                                  '${t.memory}   ${p.ramGB.toStringAsFixed(1)} GB',
                                  '${t.disk}   ${p.freeGB.toStringAsFixed(1)} GB',
                                  '${t.cores}   ${p.cores}',
                                ])
                                  Text(
                                    line,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ] else ...[
                        Heading(t.headline),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ModelPage(),
                            ),
                          ),
                          icon: const Icon(Icons.storage),
                          label: Text(t.models),
                        ),
                        for (final (icon, label, color) in [
                          (Icons.description_outlined, t.paper, 0xffd8f4e8),
                          (Icons.mic_none, t.speak, 0xffffe7b9),
                          (Icons.edit_outlined, t.write, 0xffe5e4ff),
                        ])
                          Semantics(
                            container: true,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Color(color),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                children: [
                                  Icon(icon, size: 32),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          label,
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(t.soon),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                      if (step < 2)
                        FilledButton(
                          onPressed: () => setState(() => step++),
                          child: Text(step == 0 ? t.next : t.home),
                        ),
                      Text(t.private, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
