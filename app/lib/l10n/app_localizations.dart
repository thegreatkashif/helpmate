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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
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
  /// **'Install a trusted GGUF model for optional document explanations. Smaller models may miss details.'**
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

  /// No description provided for @paperHint.
  ///
  /// In en, this message translates to:
  /// **'Read a photo, PDF or text'**
  String get paperHint;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get offline;

  /// No description provided for @openDoc.
  ///
  /// In en, this message translates to:
  /// **'Open a document'**
  String get openDoc;

  /// No description provided for @formats.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG up to 12 MB · TXT up to 16,000 characters'**
  String get formats;

  /// No description provided for @pasteHint.
  ///
  /// In en, this message translates to:
  /// **'Or type or paste your text here…'**
  String get pasteHint;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'Try a sample'**
  String get example;

  /// No description provided for @sampleText.
  ///
  /// In en, this message translates to:
  /// **'Library renewal notice\nYour library card expires on 30 June. Please bring your ID to the front desk by 25 June. The renewal fee is ₹50.'**
  String get sampleText;

  /// No description provided for @clearDoc.
  ///
  /// In en, this message translates to:
  /// **'Clear document'**
  String get clearDoc;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Check the text before continuing. Scans can miss words or numbers.'**
  String get review;

  /// No description provided for @readNow.
  ///
  /// In en, this message translates to:
  /// **'Show highlights'**
  String get readNow;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading on this device…'**
  String get reading;

  /// No description provided for @pageCount.
  ///
  /// In en, this message translates to:
  /// **'Page {now} of {total}'**
  String pageCount(Object now, Object total);

  /// No description provided for @prevPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get prevPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @readError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read this file. Try an unlocked PDF, a clearer image or paste text.'**
  String get readError;

  /// No description provided for @largeDoc.
  ///
  /// In en, this message translates to:
  /// **'Choose a file up to 12 MB and a page or text under 16,000 characters.'**
  String get largeDoc;

  /// No description provided for @emptyDoc.
  ///
  /// In en, this message translates to:
  /// **'No readable text. Try another page or paste text.'**
  String get emptyDoc;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get highlights;

  /// No description provided for @keyLines.
  ///
  /// In en, this message translates to:
  /// **'From the document'**
  String get keyLines;

  /// No description provided for @actionsFound.
  ///
  /// In en, this message translates to:
  /// **'Possible next steps'**
  String get actionsFound;

  /// No description provided for @figures.
  ///
  /// In en, this message translates to:
  /// **'Dates and numbers'**
  String get figures;

  /// No description provided for @editDoc.
  ///
  /// In en, this message translates to:
  /// **'Review original'**
  String get editDoc;

  /// No description provided for @explainNow.
  ///
  /// In en, this message translates to:
  /// **'Explain with local AI'**
  String get explainNow;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'In simple words'**
  String get aiTitle;

  /// No description provided for @aiHint.
  ///
  /// In en, this message translates to:
  /// **'AI picks a key line. Common phrases are simplified on this device. Check the original.'**
  String get aiHint;

  /// No description provided for @noAI.
  ///
  /// In en, this message translates to:
  /// **'Basic explanation shown. Install a local model to pick the main point with AI.'**
  String get noAI;

  /// No description provided for @aiError.
  ///
  /// In en, this message translates to:
  /// **'Showing a basic explanation. Try a smaller chat model on a 64-bit device.'**
  String get aiError;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Preparing an explanation…'**
  String get thinking;

  /// No description provided for @stopAI.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopAI;

  /// No description provided for @copyResults.
  ///
  /// In en, this message translates to:
  /// **'Copy highlights'**
  String get copyResults;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @sourceOnly.
  ///
  /// In en, this message translates to:
  /// **'Selected lines from this page. Check the original for full details.'**
  String get sourceOnly;

  /// No description provided for @speechHint.
  ///
  /// In en, this message translates to:
  /// **'Dictate or listen with installed offline voices'**
  String get speechHint;

  /// No description provided for @speechText.
  ///
  /// In en, this message translates to:
  /// **'Type or paste text, or tap Dictate'**
  String get speechText;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listening;

  /// No description provided for @playing.
  ///
  /// In en, this message translates to:
  /// **'Reading aloud…'**
  String get playing;

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readAloud;

  /// No description provided for @dictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictate;

  /// No description provided for @voiceError.
  ///
  /// In en, this message translates to:
  /// **'Install an offline voice for this language in system settings.'**
  String get voiceError;

  /// No description provided for @micError.
  ///
  /// In en, this message translates to:
  /// **'Check microphone access and offline speech packs. Android dictation requires Android 12 or later and an on-device recognizer.'**
  String get micError;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Device account'**
  String get account;

  /// No description provided for @accountInfo.
  ///
  /// In en, this message translates to:
  /// **'Optional. All offline tools work without signing up. Registration sends a random device account key and stores your signup date on Netlify. The host receives your IP. No email, documents, transcripts or audio are sent. Save your recovery key before uninstalling.'**
  String get accountInfo;

  /// No description provided for @registerDevice.
  ///
  /// In en, this message translates to:
  /// **'Create device account'**
  String get registerDevice;

  /// No description provided for @registered.
  ///
  /// In en, this message translates to:
  /// **'Device registered'**
  String get registered;

  /// No description provided for @deleteDevice.
  ///
  /// In en, this message translates to:
  /// **'Delete device account'**
  String get deleteDevice;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Share activity date'**
  String get report;

  /// No description provided for @reportInfo.
  ///
  /// In en, this message translates to:
  /// **'Send today’s date now and on app launch once per UTC day to count active accounts. Turning this off removes the last date when online. Past totals remain.'**
  String get reportInfo;

  /// No description provided for @accountError.
  ///
  /// In en, this message translates to:
  /// **'Could not sync. Check connectivity and secure storage, then retry.'**
  String get accountError;

  /// No description provided for @letterHint.
  ///
  /// In en, this message translates to:
  /// **'Draft a letter without a model or internet.'**
  String get letterHint;

  /// No description provided for @letterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Letter language'**
  String get letterLanguage;

  /// No description provided for @letterTemplate.
  ///
  /// In en, this message translates to:
  /// **'Letter type'**
  String get letterTemplate;

  /// No description provided for @letterLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave application'**
  String get letterLeave;

  /// No description provided for @letterRequest.
  ///
  /// In en, this message translates to:
  /// **'Request letter'**
  String get letterRequest;

  /// No description provided for @letterComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint letter'**
  String get letterComplaint;

  /// No description provided for @letterCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom letter'**
  String get letterCustom;

  /// No description provided for @letterRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient name or role'**
  String get letterRecipient;

  /// No description provided for @letterSender.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get letterSender;

  /// No description provided for @letterSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get letterSubject;

  /// No description provided for @letterDetails.
  ///
  /// In en, this message translates to:
  /// **'Details to include'**
  String get letterDetails;

  /// No description provided for @letterLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the leave dates and the reason you want to share.'**
  String get letterLeaveHint;

  /// No description provided for @letterRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Say what you need and why.'**
  String get letterRequestHint;

  /// No description provided for @letterComplaintHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened and what would resolve it.'**
  String get letterComplaintHint;

  /// No description provided for @letterCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Write the main message in your own words.'**
  String get letterCustomHint;

  /// No description provided for @letterRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get letterRequired;

  /// No description provided for @letterGenerate.
  ///
  /// In en, this message translates to:
  /// **'Create draft'**
  String get letterGenerate;

  /// No description provided for @letterKeep.
  ///
  /// In en, this message translates to:
  /// **'Return to current draft'**
  String get letterKeep;

  /// No description provided for @letterReview.
  ///
  /// In en, this message translates to:
  /// **'Check names, dates and details. Copy or save before closing; drafts aren’t saved automatically.'**
  String get letterReview;

  /// No description provided for @letterDraft.
  ///
  /// In en, this message translates to:
  /// **'Editable draft'**
  String get letterDraft;

  /// No description provided for @letterCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy letter'**
  String get letterCopy;

  /// No description provided for @letterSave.
  ///
  /// In en, this message translates to:
  /// **'Save as text (.txt)'**
  String get letterSave;

  /// No description provided for @letterEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get letterEditDetails;

  /// No description provided for @letterCopied.
  ///
  /// In en, this message translates to:
  /// **'Letter copied to the clipboard.'**
  String get letterCopied;

  /// No description provided for @letterCopyError.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the letter.'**
  String get letterCopyError;

  /// No description provided for @letterSaved.
  ///
  /// In en, this message translates to:
  /// **'Text file saved.'**
  String get letterSaved;

  /// No description provided for @letterSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the letter. Choose another folder or copy the text.'**
  String get letterSaveError;

  /// No description provided for @letterReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace this draft?'**
  String get letterReplace;

  /// No description provided for @letterReplaceNote.
  ///
  /// In en, this message translates to:
  /// **'Creating a new draft will replace edits you made to this one.'**
  String get letterReplaceNote;

  /// No description provided for @restoreKey.
  ///
  /// In en, this message translates to:
  /// **'Restore account'**
  String get restoreKey;

  /// No description provided for @showKey.
  ///
  /// In en, this message translates to:
  /// **'Show recovery key'**
  String get showKey;

  /// No description provided for @keyLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get keyLabel;

  /// No description provided for @invalidKey.
  ///
  /// In en, this message translates to:
  /// **'Enter exactly 64 lowercase letters a–f or digits.'**
  String get invalidKey;

  /// No description provided for @keyWarning.
  ///
  /// In en, this message translates to:
  /// **'Keep this key in a password manager. Anyone with it can delete your account. Restoring turns reporting off here. Remove old app data on your previous device first.'**
  String get keyWarning;

  /// No description provided for @privacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy, terms and deletion'**
  String get privacyLink;

  /// No description provided for @playWarning.
  ///
  /// In en, this message translates to:
  /// **'Play test only. Use a registered staging account and a test card. Never use a real payment method.'**
  String get playWarning;

  /// No description provided for @playError.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify Plus. Check the test account or restore your purchase.'**
  String get playError;

  /// No description provided for @wordExport.
  ///
  /// In en, this message translates to:
  /// **'Save Word document'**
  String get wordExport;

  /// No description provided for @testPlus.
  ///
  /// In en, this message translates to:
  /// **'Test Plus on Google Play'**
  String get testPlus;

  /// No description provided for @restorePlus.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get restorePlus;

  /// No description provided for @studio.
  ///
  /// In en, this message translates to:
  /// **'Text studio'**
  String get studio;

  /// No description provided for @studioHint.
  ///
  /// In en, this message translates to:
  /// **'Clean spacing, find and replace, listen and export a PDF.'**
  String get studioHint;

  /// No description provided for @studioInfo.
  ///
  /// In en, this message translates to:
  /// **'Work on a copy. Save or copy before leaving. Text stays on this device unless you share it.'**
  String get studioInfo;

  /// No description provided for @studioLabel.
  ///
  /// In en, this message translates to:
  /// **'Type or paste text'**
  String get studioLabel;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @clean.
  ///
  /// In en, this message translates to:
  /// **'Clean spacing'**
  String get clean;

  /// No description provided for @undoClean.
  ///
  /// In en, this message translates to:
  /// **'Undo change'**
  String get undoClean;

  /// No description provided for @studioFindReplace.
  ///
  /// In en, this message translates to:
  /// **'Find & replace'**
  String get studioFindReplace;

  /// No description provided for @studioFind.
  ///
  /// In en, this message translates to:
  /// **'Find exact text'**
  String get studioFind;

  /// No description provided for @studioReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace with (blank to remove)'**
  String get studioReplace;

  /// No description provided for @studioMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches: {count}'**
  String studioMatches(int count);

  /// No description provided for @studioReplaceLimit.
  ///
  /// In en, this message translates to:
  /// **'This change would exceed 16,000 characters.'**
  String get studioReplaceLimit;

  /// No description provided for @studioApplyReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get studioApplyReplace;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @pdfSave.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get pdfSave;

  /// No description provided for @pdfDone.
  ///
  /// In en, this message translates to:
  /// **'PDF saved.'**
  String get pdfDone;

  /// No description provided for @copiedText.
  ///
  /// In en, this message translates to:
  /// **'Text copied.'**
  String get copiedText;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export. Try a shorter document or another folder.'**
  String get exportFailed;

  /// No description provided for @openStudio.
  ///
  /// In en, this message translates to:
  /// **'Open copy in Text studio'**
  String get openStudio;

  /// No description provided for @voiceShort.
  ///
  /// In en, this message translates to:
  /// **'Talk or listen'**
  String get voiceShort;

  /// No description provided for @writeShort.
  ///
  /// In en, this message translates to:
  /// **'Draft a letter'**
  String get writeShort;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'hi': return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
