// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get welcome => 'अपनी भाषा चुनें';

  @override
  String get intro => 'अपने डिवाइस पर दस्तावेज़ समझने, बोलने और लिखने में मदद पाएँ।';

  @override
  String get next => 'आगे बढ़ें';

  @override
  String get doctor => 'हार्डवेयर जाँच';

  @override
  String get check => 'डिवाइस की जाँच हो रही है…';

  @override
  String get unknown => 'डिवाइस की जानकारी नहीं मिली। आप फिर भी Helpmate देख सकते हैं।';

  @override
  String get space => 'सबसे छोटे मॉडल के लिए भी और खाली जगह चाहिए।';

  @override
  String fit(Object size) {
    return 'मेमोरी और खाली जगह के अनुसार $size (क्वांटाइज़्ड) आज़माएँ। यह एक अनुमान है।';
  }

  @override
  String get memory => 'मेमोरी';

  @override
  String get disk => 'खाली जगह';

  @override
  String get cores => 'सीपीयू कोर';

  @override
  String get home => 'होम पर जाएँ';

  @override
  String get headline => 'मैं कैसे मदद करूँ?';

  @override
  String get paper => 'दस्तावेज़ समझें';

  @override
  String get speak => 'बोलें';

  @override
  String get write => 'लिखें';

  @override
  String get soon => 'जल्द आ रहा है';

  @override
  String get private => 'बिना इंटरनेट के चलता है';

  @override
  String get models => 'स्थानीय मॉडल';

  @override
  String get importHint => 'एक मॉडल डिवाइस पर इंस्टॉल करें। एआई सुविधाएँ बाद में आएँगी।';

  @override
  String get chooseFile => 'GGUF फ़ाइल चुनें';

  @override
  String get hashLabel => 'प्रकाशक का SHA-256 (वैकल्पिक)';

  @override
  String get hashHint => 'प्रकाशक का 64 अक्षरों वाला चेकसम डालें।';

  @override
  String get badFile => 'फ़ाइल अधूरी है या इसका GGUF हेडर समर्थित नहीं है।';

  @override
  String get lowSpace => 'फ़ाइल के अलावा 256 MiB जगह खाली करें और फिर कोशिश करें।';

  @override
  String get mismatch => 'चेकसम मेल नहीं खाता। मूल फ़ाइल और प्रकाशक का हैश जाँचें।';

  @override
  String get fileError => 'फ़ाइल या स्टोरेज उपलब्ध नहीं है। फिर कोशिश करें।';

  @override
  String get removeCopy => 'कॉपी हटाएँ';

  @override
  String get removePrompt => 'Helpmate से मॉडल हटाएँ? मूल फ़ाइल सुरक्षित रहेगी।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get installed => 'डिवाइस पर इंस्टॉल है';

  @override
  String get emptyModel => 'कोई मॉडल इंस्टॉल नहीं है';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get downloadModel => 'SmolLM2 डाउनलोड करें · 105.5 MB';

  @override
  String get downloadAction => 'डाउनलोड और इंस्टॉल करें';

  @override
  String get downloadPrompt => 'Hugging Face से SmolLM2 135M Instruct (Q4_K_M) डाउनलोड करें? इसमें 105.5 MB डेटा लगेगा। Helpmate मॉडल सहेजने से पहले SHA-256 जाँचेगा।';

  @override
  String get offlineFile => 'या भरोसेमंद GGUF v2 या v3 फ़ाइल ऑफ़लाइन चुनें';

  @override
  String get downloadError => 'डाउनलोड विफल रहा। इंटरनेट कनेक्शन जाँचकर फिर कोशिश करें।';
}
