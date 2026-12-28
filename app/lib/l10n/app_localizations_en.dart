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
  String get intro => 'Choose the language you’d like to use in Helpmate.';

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
  String get private => 'Built for offline use';

  @override
  String get models => 'Local model';

  @override
  String get importHint => 'Install a trusted GGUF model for optional document explanations. Smaller models may miss details.';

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

  @override
  String get details => 'Device details';

  @override
  String get manage => 'Install or manage a model';

  @override
  String get tools => 'Tools in development';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get plans => 'Plans';

  @override
  String get forever => 'Free forever';

  @override
  String get freeNote => 'Unlimited offline use. All on-device AI stays free.';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get preview => 'Planned features • Prices are estimates. Paid plans are not available yet.';

  @override
  String foreverPrice(Object price) {
    return '₹$price forever';
  }

  @override
  String monthly(Object price) {
    return '₹$price/month';
  }

  @override
  String yearly(Object price) {
    return '₹$price/year';
  }

  @override
  String includes(Object plan) {
    return 'Everything in $plan, plus';
  }

  @override
  String upgrade(Object plan) {
    return 'Upgrade to $plan';
  }

  @override
  String get plusNote => 'Keep a backup and sync between devices. Export with templates and get email support.';

  @override
  String get proNote => 'Work on batches with your team. Optional cloud AI stays off until you choose it.';

  @override
  String get paperHint => 'Read a photo, PDF or text';

  @override
  String get offline => 'On device';

  @override
  String get openDoc => 'Open a document';

  @override
  String get formats => 'PDF, JPG or PNG up to 12 MB · TXT up to 16,000 characters';

  @override
  String get pasteHint => 'Or type or paste your text here…';

  @override
  String get example => 'Try a sample';

  @override
  String get sampleText => 'Library renewal notice\nYour library card expires on 30 June. Please bring your ID to the front desk by 25 June. The renewal fee is ₹50.';

  @override
  String get clearDoc => 'Clear document';

  @override
  String get review => 'Check the text before continuing. Scans can miss words or numbers.';

  @override
  String get readNow => 'Show highlights';

  @override
  String get reading => 'Reading on this device…';

  @override
  String pageCount(Object now, Object total) {
    return 'Page $now of $total';
  }

  @override
  String get prevPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get readError => 'Couldn’t read this file. Try an unlocked PDF, a clearer image or paste text.';

  @override
  String get largeDoc => 'Choose a file up to 12 MB and a page or text under 16,000 characters.';

  @override
  String get emptyDoc => 'No readable text. Try another page or paste text.';

  @override
  String get highlights => 'At a glance';

  @override
  String get keyLines => 'From the document';

  @override
  String get actionsFound => 'Possible next steps';

  @override
  String get figures => 'Dates and numbers';

  @override
  String get editDoc => 'Review original';

  @override
  String get explainNow => 'Explain with local AI';

  @override
  String get aiTitle => 'In simple words';

  @override
  String get aiHint => 'AI picks a key line. Common phrases are simplified on this device. Check the original.';

  @override
  String get noAI => 'Basic explanation shown. Install a local model to pick the main point with AI.';

  @override
  String get aiError => 'Showing a basic explanation. Try a smaller chat model on a 64-bit device.';

  @override
  String get thinking => 'Preparing an explanation…';

  @override
  String get stopAI => 'Stop';

  @override
  String get copyResults => 'Copy highlights';

  @override
  String get copied => 'Copied';

  @override
  String get sourceOnly => 'Selected lines from this page. Check the original for full details.';

  @override
  String get speechHint => 'Dictate or listen with installed offline voices';

  @override
  String get speechText => 'Type or paste text, or tap Dictate';

  @override
  String get listening => 'Listening…';

  @override
  String get playing => 'Reading aloud…';

  @override
  String get readAloud => 'Read aloud';

  @override
  String get dictate => 'Dictate';

  @override
  String get voiceError => 'Install an offline voice for this language in system settings.';

  @override
  String get micError => 'Check microphone access and offline speech packs. Android dictation requires Android 12 or later and an on-device recognizer.';

  @override
  String get account => 'Device account';

  @override
  String get accountInfo => 'Optional. All offline tools work without signing up. Registration sends a random device account key and stores your signup date on Netlify. The host receives your IP. No email, documents, transcripts or audio are sent. Save your recovery key before uninstalling.';

  @override
  String get registerDevice => 'Create device account';

  @override
  String get registered => 'Device registered';

  @override
  String get deleteDevice => 'Delete device account';

  @override
  String get report => 'Share activity date';

  @override
  String get reportInfo => 'Send today’s date now and on app launch once per UTC day to count active accounts. Turning this off removes the last date when online. Past totals remain.';

  @override
  String get accountError => 'Could not sync. Check connectivity and secure storage, then retry.';

  @override
  String get letterHint => 'Draft a letter without a model or internet.';

  @override
  String get letterLanguage => 'Letter language';

  @override
  String get letterTemplate => 'Letter type';

  @override
  String get letterLeave => 'Leave application';

  @override
  String get letterRequest => 'Request letter';

  @override
  String get letterComplaint => 'Complaint letter';

  @override
  String get letterCustom => 'Custom letter';

  @override
  String get letterRecipient => 'Recipient name or role';

  @override
  String get letterSender => 'Your name';

  @override
  String get letterSubject => 'Subject';

  @override
  String get letterDetails => 'Details to include';

  @override
  String get letterLeaveHint => 'Enter the leave dates and the reason you want to share.';

  @override
  String get letterRequestHint => 'Say what you need and why.';

  @override
  String get letterComplaintHint => 'Describe what happened and what would resolve it.';

  @override
  String get letterCustomHint => 'Write the main message in your own words.';

  @override
  String get letterRequired => 'This field is required.';

  @override
  String get letterGenerate => 'Create draft';

  @override
  String get letterKeep => 'Return to current draft';

  @override
  String get letterReview => 'Check names, dates and details. Copy or save before closing; drafts aren’t saved automatically.';

  @override
  String get letterDraft => 'Editable draft';

  @override
  String get letterCopy => 'Copy letter';

  @override
  String get letterSave => 'Save as text (.txt)';

  @override
  String get letterEditDetails => 'Edit details';

  @override
  String get letterCopied => 'Letter copied to the clipboard.';

  @override
  String get letterCopyError => 'Could not copy the letter.';

  @override
  String get letterSaved => 'Text file saved.';

  @override
  String get letterSaveError => 'Could not save the letter. Choose another folder or copy the text.';

  @override
  String get letterReplace => 'Replace this draft?';

  @override
  String get letterReplaceNote => 'Creating a new draft will replace edits you made to this one.';

  @override
  String get restoreKey => 'Restore account';

  @override
  String get showKey => 'Show recovery key';

  @override
  String get keyLabel => 'Recovery key';

  @override
  String get invalidKey => 'Enter exactly 64 lowercase letters a–f or digits.';

  @override
  String get keyWarning => 'Keep this key in a password manager. Anyone with it can delete your account. Restoring turns reporting off here. Remove old app data on your previous device first.';

  @override
  String get privacyLink => 'Privacy, terms and deletion';

  @override
  String get playWarning => 'Play test only. Use a registered staging account and a test card. Never use a real payment method.';

  @override
  String get playError => 'Unable to verify Plus. Check the test account or restore your purchase.';

  @override
  String get wordExport => 'Save Word document';

  @override
  String get testPlus => 'Test Plus on Google Play';

  @override
  String get restorePlus => 'Restore purchase';

  @override
  String get studio => 'Text studio';

  @override
  String get studioHint => 'Clean spacing, find and replace, listen and export a PDF.';

  @override
  String get studioInfo => 'Work on a copy. Save or copy before leaving. Text stays on this device unless you share it.';

  @override
  String get studioLabel => 'Type or paste text';

  @override
  String get words => 'Words';

  @override
  String get clean => 'Clean spacing';

  @override
  String get undoClean => 'Undo change';

  @override
  String get studioFindReplace => 'Find & replace';

  @override
  String get studioFind => 'Find exact text';

  @override
  String get studioReplace => 'Replace with (blank to remove)';

  @override
  String studioMatches(int count) {
    return 'Matches: $count';
  }

  @override
  String get studioReplaceLimit => 'This change would exceed 16,000 characters.';

  @override
  String get studioApplyReplace => 'Replace all';

  @override
  String get copyText => 'Copy text';

  @override
  String get pdfSave => 'Save PDF';

  @override
  String get pdfDone => 'PDF saved.';

  @override
  String get copiedText => 'Text copied.';

  @override
  String get exportFailed => 'Could not export. Try a shorter document or another folder.';

  @override
  String get openStudio => 'Open copy in Text studio';

  @override
  String get voiceShort => 'Talk or listen';

  @override
  String get writeShort => 'Draft a letter';
}
