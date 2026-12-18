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
    return 'मेमोरी और खाली जगह के अनुसार $size (क्वांटाइज़्ड) आज़माएँ। यह एक अनुमान है। कुछ डाउनलोड नहीं हुआ है।';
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
}
