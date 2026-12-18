// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcome => 'Choose your language';

  @override
  String get intro => 'Get help with documents, speaking and writing, right on your device.';

  @override
  String get next => 'Continue';

  @override
  String get doctor => 'Hardware Doctor';

  @override
  String get check => 'Checking your device…';

  @override
  String get unknown => 'We couldn\'t measure this device. You can still explore Helpmate.';

  @override
  String get space => 'More free space is needed for even the smallest model.';

  @override
  String fit(Object size) {
    return 'Based on memory and free space, try $size (quantized). This is an estimate.';
  }

  @override
  String get memory => 'Memory';

  @override
  String get disk => 'Free space';

  @override
  String get cores => 'CPU cores';

  @override
  String get home => 'Go to home';

  @override
  String get headline => 'How can I help?';

  @override
  String get paper => 'Explain a paper';

  @override
  String get speak => 'Speak';

  @override
  String get write => 'Write';

  @override
  String get soon => 'Coming soon';

  @override
  String get private => 'Works offline';

  @override
  String get models => 'Local model';

  @override
  String get importHint => 'Install one local model. AI features are coming later.';

  @override
  String get chooseFile => 'Choose GGUF file';

  @override
  String get hashLabel => 'Publisher SHA-256 (optional)';

  @override
  String get hashHint => 'Use the 64-character checksum from the publisher.';

  @override
  String get badFile => 'This file is incomplete or has an unsupported GGUF header.';

  @override
  String get lowSpace => 'Free up space for the file plus 256 MiB, then try again.';

  @override
  String get mismatch => 'Checksum mismatch. Check the original file and publisher hash.';

  @override
  String get fileError => 'Could not access the file or storage. Try again.';

  @override
  String get removeCopy => 'Remove copy';

  @override
  String get removePrompt => 'Remove this model from Helpmate? Any original file stays in place.';

  @override
  String get cancel => 'Cancel';

  @override
  String get installed => 'Installed locally';

  @override
  String get emptyModel => 'No model installed';

  @override
  String get retry => 'Retry';

  @override
  String get downloadModel => 'Download SmolLM2 · 105.5 MB';

  @override
  String get downloadAction => 'Download and install';

  @override
  String get downloadPrompt => 'Download SmolLM2 135M Instruct (Q4_K_M) from Hugging Face? This uses 105.5 MB of data. Helpmate checks the SHA-256 before saving the model.';

  @override
  String get offlineFile => 'Or import a trusted GGUF v2 or v3 file offline';

  @override
  String get downloadError => 'Download failed. Check your connection and retry.';
}
