import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get welcome;

  /// No description provided for @intro.
  ///
  /// In en, this message translates to:
  /// **'Choose the language you’d like to use in Helpmate.'**
  String get intro;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get next;

  /// No description provided for @doctor.
  ///
  /// In en, this message translates to:
  /// **'Hardware Doctor'**
  String get doctor;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Checking your device…'**
  String get check;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t measure this device. You can still explore Helpmate.'**
  String get unknown;

  /// No description provided for @space.
  ///
  /// In en, this message translates to:
  /// **'More free space is needed for even the smallest model.'**
  String get space;

  /// No description provided for @fit.
  ///
  /// In en, this message translates to:
  /// **'Based on memory and free space, try {size} (quantized). This is an estimate.'**
  String fit(Object size);

  /// No description provided for @memory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// No description provided for @disk.
  ///
  /// In en, this message translates to:
  /// **'Free space'**
  String get disk;

  /// No description provided for @cores.
  ///
  /// In en, this message translates to:
  /// **'CPU cores'**
  String get cores;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get home;

  /// No description provided for @headline.
  ///
  /// In en, this message translates to:
  /// **'How can I help?'**
  String get headline;

  /// No description provided for @paper.
  ///
  /// In en, this message translates to:
  /// **'Explain a paper'**
  String get paper;

  /// No description provided for @speak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speak;

  /// No description provided for @write.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get write;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get soon;

  /// No description provided for @private.
  ///
  /// In en, this message translates to:
  /// **'Built for offline use'**
  String get private;

  /// No description provided for @models.
  ///
  /// In en, this message translates to:
  /// **'Local model'**
  String get models;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Install one local model. AI features are coming later.'**
  String get importHint;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose GGUF file'**
  String get chooseFile;

  /// No description provided for @hashLabel.
  ///
  /// In en, this message translates to:
  /// **'Publisher SHA-256 (optional)'**
  String get hashLabel;

  /// No description provided for @hashHint.
  ///
  /// In en, this message translates to:
  /// **'Use the 64-character checksum from the publisher.'**
  String get hashHint;

  /// No description provided for @badFile.
  ///
  /// In en, this message translates to:
  /// **'This file is incomplete or has an unsupported GGUF header.'**
  String get badFile;

  /// No description provided for @lowSpace.
  ///
  /// In en, this message translates to:
  /// **'Free up space for the file plus 256 MiB, then try again.'**
  String get lowSpace;

  /// No description provided for @mismatch.
  ///
  /// In en, this message translates to:
  /// **'Checksum mismatch. Check the original file and publisher hash.'**
  String get mismatch;

  /// No description provided for @fileError.
  ///
  /// In en, this message translates to:
  /// **'Could not access the file or storage. Try again.'**
  String get fileError;

  /// No description provided for @removeCopy.
  ///
  /// In en, this message translates to:
  /// **'Remove copy'**
  String get removeCopy;

  /// No description provided for @removePrompt.
  ///
  /// In en, this message translates to:
  /// **'Remove this model from Helpmate? Any original file stays in place.'**
  String get removePrompt;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'Installed locally'**
  String get installed;

  /// No description provided for @emptyModel.
  ///
  /// In en, this message translates to:
  /// **'No model installed'**
  String get emptyModel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download SmolLM2 · 105.5 MB'**
  String get downloadModel;

  /// No description provided for @downloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download and install'**
  String get downloadAction;

  /// No description provided for @downloadPrompt.
  ///
  /// In en, this message translates to:
  /// **'Download SmolLM2 135M Instruct (Q4_K_M) from Hugging Face? This uses 105.5 MB of data. Helpmate checks the SHA-256 before saving the model.'**
  String get downloadPrompt;

  /// No description provided for @offlineFile.
  ///
  /// In en, this message translates to:
  /// **'Or import a trusted GGUF v2 or v3 file offline'**
  String get offlineFile;

  /// No description provided for @downloadError.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and retry.'**
  String get downloadError;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Device details'**
  String get details;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Install or manage a model'**
  String get manage;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools in development'**
  String get tools;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// No description provided for @forever.
  ///
  /// In en, this message translates to:
  /// **'Free forever'**
  String get forever;

  /// No description provided for @freeNote.
  ///
  /// In en, this message translates to:
  /// **'Unlimited offline use. All on-device AI stays free.'**
  String get freeNote;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Planned features • Prices are estimates. Paid plans are not available yet.'**
  String get preview;

  /// No description provided for @foreverPrice.
  ///
  /// In en, this message translates to:
  /// **'₹{price} forever'**
  String foreverPrice(Object price);

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'₹{price}/month'**
  String monthly(Object price);

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'₹{price}/year'**
  String yearly(Object price);

  /// No description provided for @includes.
  ///
  /// In en, this message translates to:
  /// **'Everything in {plan}, plus'**
  String includes(Object plan);

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to {plan}'**
  String upgrade(Object plan);

  /// No description provided for @plusNote.
  ///
  /// In en, this message translates to:
  /// **'Keep a backup and sync between devices. Export with templates and get email support.'**
  String get plusNote;

  /// No description provided for @proNote.
  ///
  /// In en, this message translates to:
  /// **'Work on batches with your team. Optional cloud AI stays off until you choose it.'**
  String get proNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
