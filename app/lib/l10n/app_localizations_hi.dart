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
  String get intro => 'Helpmate में इस्तेमाल करने के लिए अपनी भाषा चुनें।';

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
  String get private => 'ऑफ़लाइन इस्तेमाल के लिए';

  @override
  String get models => 'स्थानीय मॉडल';

  @override
  String get importHint => 'दस्तावेज़ समझाने के लिए भरोसेमंद GGUF मॉडल इंस्टॉल करें। छोटे मॉडल कुछ बातें छोड़ सकते हैं।';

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

  @override
  String get details => 'डिवाइस की जानकारी';

  @override
  String get manage => 'मॉडल इंस्टॉल या प्रबंधित करें';

  @override
  String get tools => 'विकास में मौजूद टूल';

  @override
  String get changeLanguage => 'भाषा बदलें';

  @override
  String get plans => 'प्लान';

  @override
  String get forever => 'हमेशा मुफ़्त';

  @override
  String get freeNote => 'ऑफ़लाइन असीमित इस्तेमाल। डिवाइस पर सभी एआई सुविधाएँ मुफ़्त रहेंगी।';

  @override
  String get currentPlan => 'वर्तमान प्लान';

  @override
  String get preview => 'ये प्रस्तावित सुविधाएँ और अनुमानित कीमतें हैं। सशुल्क प्लान अभी उपलब्ध नहीं हैं।';

  @override
  String foreverPrice(Object price) {
    return 'हमेशा ₹$price';
  }

  @override
  String monthly(Object price) {
    return '₹$price/माह';
  }

  @override
  String yearly(Object price) {
    return '₹$price/वर्ष';
  }

  @override
  String includes(Object plan) {
    return '$plan की सभी सुविधाओं के साथ';
  }

  @override
  String upgrade(Object plan) {
    return '$plan में अपग्रेड';
  }

  @override
  String get plusNote => 'बैकअप रखें और डिवाइस सिंक करें। टेम्पलेट से एक्सपोर्ट करें और ईमेल सहायता पाएँ।';

  @override
  String get proNote => 'टीम के साथ कई दस्तावेज़ों पर काम करें। क्लाउड एआई आपकी अनुमति तक बंद रहेगा।';

  @override
  String get paperHint => 'फ़ोटो, PDF या टेक्स्ट पढ़ें';

  @override
  String get offline => 'डिवाइस पर';

  @override
  String get openDoc => 'दस्तावेज़ खोलें';

  @override
  String get formats => 'PDF, JPG या PNG 12 MB तक · TXT 16,000 अक्षर तक';

  @override
  String get pasteHint => 'या अपना टेक्स्ट यहाँ लिखें या पेस्ट करें…';

  @override
  String get example => 'उदाहरण देखें';

  @override
  String get sampleText => 'पुस्तकालय की सूचना\nआपका कार्ड 30 जून को समाप्त होगा। कृपया 25 जून तक अपना पहचान पत्र काउंटर पर जमा करें। नवीनीकरण शुल्क ₹50 है।';

  @override
  String get clearDoc => 'दस्तावेज़ हटाएँ';

  @override
  String get review => 'आगे बढ़ने से पहले टेक्स्ट जाँचें। स्कैन में शब्द या अंक छूट सकते हैं।';

  @override
  String get readNow => 'मुख्य बातें देखें';

  @override
  String get reading => 'डिवाइस पर पढ़ रहे हैं…';

  @override
  String pageCount(Object now, Object total) {
    return 'पेज $now / $total';
  }

  @override
  String get prevPage => 'पिछला पेज';

  @override
  String get nextPage => 'अगला पेज';

  @override
  String get readError => 'फ़ाइल नहीं पढ़ पाए। बिना पासवर्ड वाली PDF, साफ़ फ़ोटो या टेक्स्ट आज़माएँ।';

  @override
  String get largeDoc => '12 MB तक की फ़ाइल और 16,000 अक्षरों तक का पेज या टेक्स्ट चुनें।';

  @override
  String get emptyDoc => 'टेक्स्ट नहीं मिला। दूसरा पेज आज़माएँ या टेक्स्ट पेस्ट करें।';

  @override
  String get highlights => 'एक नज़र में';

  @override
  String get keyLines => 'दस्तावेज़ से';

  @override
  String get actionsFound => 'संभावित अगले कदम';

  @override
  String get figures => 'तारीखें और अंक';

  @override
  String get editDoc => 'मूल टेक्स्ट देखें';

  @override
  String get explainNow => 'स्थानीय एआई से समझें';

  @override
  String get aiTitle => 'सरल शब्दों में';

  @override
  String get aiHint => 'एआई एक मुख्य पंक्ति चुनता है। कुछ वाक्यांश इसी डिवाइस पर सरल किए जाते हैं। मूल टेक्स्ट जाँचें।';

  @override
  String get noAI => 'सरल विवरण दिखाया गया है। एआई से मुख्य बात चुनने के लिए स्थानीय मॉडल इंस्टॉल करें।';

  @override
  String get aiError => 'सरल विवरण दिखाया गया है। 64-बिट डिवाइस पर छोटा चैट मॉडल आज़माएँ।';

  @override
  String get thinking => 'समझा रहे हैं…';

  @override
  String get stopAI => 'रोकें';

  @override
  String get copyResults => 'मुख्य बातें कॉपी करें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String get sourceOnly => 'इस पेज की चुनी हुई पंक्तियाँ। पूरी जानकारी के लिए मूल टेक्स्ट जाँचें।';

  @override
  String get speechHint => 'बिना इंटरनेट बोलें या सुनें';

  @override
  String get speechText => 'टेक्स्ट लिखें, पेस्ट करें या बोलें';

  @override
  String get listening => 'सुन रहे हैं…';

  @override
  String get playing => 'पढ़ रहे हैं…';

  @override
  String get readAloud => 'सुनें';

  @override
  String get dictate => 'बोलकर लिखें';

  @override
  String get voiceError => 'सेटिंग में इस भाषा की ऑफ़लाइन आवाज़ इंस्टॉल करें।';

  @override
  String get micError => 'माइक की अनुमति और ऑफ़लाइन भाषा पैक जाँचें। बोलकर लिखने के लिए Android 12 या नया और स्थानीय पहचान सेवा चाहिए।';

  @override
  String get account => 'डिवाइस खाता';

  @override
  String get accountInfo => 'वैकल्पिक। बिना खाते भी सभी ऑफ़लाइन टूल चलते हैं। Netlify को एक रैंडम खाता कुंजी और आईपी मिलता है। पंजीकरण की तारीख सहेजी जाती है। ईमेल, दस्तावेज़ या आवाज़ नहीं भेजे जाते। ऐप हटाने से पहले रिकवरी कुंजी सहेजें।';

  @override
  String get registerDevice => 'डिवाइस खाता बनाएँ';

  @override
  String get registered => 'डिवाइस पंजीकृत है';

  @override
  String get deleteDevice => 'डिवाइस खाता मिटाएँ';

  @override
  String get report => 'सक्रियता की तारीख साझा करें';

  @override
  String get reportInfo => 'सक्रिय खाते गिनने के लिए आज और फिर ऐप खोलने पर दिन में एक बार तारीख भेजें। बंद करने पर ऑनलाइन होने पर आखिरी तारीख हटती है। पुराने कुल आँकड़े रहते हैं।';

  @override
  String get accountError => 'सिंक नहीं हुआ। इंटरनेट और सुरक्षित स्टोरेज जाँचें और फिर प्रयास करें।';

  @override
  String get letterHint => 'बिना मॉडल या इंटरनेट के पत्र का मसौदा बनाएँ।';

  @override
  String get letterLanguage => 'पत्र की भाषा';

  @override
  String get letterTemplate => 'पत्र का प्रकार';

  @override
  String get letterLeave => 'अवकाश आवेदन';

  @override
  String get letterRequest => 'अनुरोध पत्र';

  @override
  String get letterComplaint => 'शिकायत पत्र';

  @override
  String get letterCustom => 'अन्य पत्र';

  @override
  String get letterRecipient => 'प्राप्तकर्ता का नाम या पद';

  @override
  String get letterSender => 'आपका नाम';

  @override
  String get letterSubject => 'विषय';

  @override
  String get letterDetails => 'पत्र में शामिल करने वाली बातें';

  @override
  String get letterLeaveHint => 'अवकाश की तारीखें और वह कारण लिखें जिसे आप बताना चाहते हैं।';

  @override
  String get letterRequestHint => 'बताएँ कि आपको क्या चाहिए और क्यों।';

  @override
  String get letterComplaintHint => 'बताएँ कि क्या हुआ और आप क्या समाधान चाहते हैं।';

  @override
  String get letterCustomHint => 'अपनी मुख्य बात अपने शब्दों में लिखें।';

  @override
  String get letterRequired => 'यह जानकारी भरना ज़रूरी है।';

  @override
  String get letterGenerate => 'मसौदा बनाएँ';

  @override
  String get letterKeep => 'मौजूदा मसौदे पर लौटें';

  @override
  String get letterReview => 'नाम, तारीखें और विवरण जाँचें। बंद करने से पहले कॉपी या सेव करें; मसौदा अपने-आप सेव नहीं होता।';

  @override
  String get letterDraft => 'संपादन योग्य मसौदा';

  @override
  String get letterCopy => 'पत्र कॉपी करें';

  @override
  String get letterSave => 'टेक्स्ट (.txt) के रूप में सेव करें';

  @override
  String get letterEditDetails => 'विवरण बदलें';

  @override
  String get letterCopied => 'पत्र क्लिपबोर्ड पर कॉपी हो गया।';

  @override
  String get letterCopyError => 'पत्र कॉपी नहीं हो सका।';

  @override
  String get letterSaved => 'टेक्स्ट फ़ाइल सेव हो गई।';

  @override
  String get letterSaveError => 'पत्र सेव नहीं हो सका। दूसरा फ़ोल्डर चुनें या टेक्स्ट कॉपी करें।';

  @override
  String get letterReplace => 'यह मसौदा बदलें?';

  @override
  String get letterReplaceNote => 'नया मसौदा बनाने पर मौजूदा मसौदे में किए गए बदलाव हट जाएँगे।';

  @override
  String get restoreKey => 'खाता बहाल करें';

  @override
  String get showKey => 'रिकवरी कुंजी दिखाएँ';

  @override
  String get keyLabel => 'रिकवरी कुंजी';

  @override
  String get invalidKey => 'ठीक 64 अक्षर (a–f) या अंक डालें।';

  @override
  String get keyWarning => 'कुंजी पासवर्ड मैनेजर में रखें। इससे कोई भी आपका खाता मिटा सकता है। बहाली पर यहाँ रिपोर्टिंग बंद होगी। पहले पुराने डिवाइस से ऐप का डेटा हटाएँ।';

  @override
  String get privacyLink => 'गोपनीयता, शर्तें और खाता मिटाना';

  @override
  String get playWarning => 'सिर्फ़ परीक्षण के लिए। स्टेजिंग खाते और टेस्ट कार्ड का उपयोग करें। असली भुगतान न करें।';

  @override
  String get playError => 'प्लस की पुष्टि नहीं हुई। टेस्ट खाता जाँचें या खरीद बहाल करें।';

  @override
  String get wordExport => 'वर्ड दस्तावेज़ सहेजें';

  @override
  String get testPlus => 'Google Play पर प्लस जाँचें';

  @override
  String get restorePlus => 'खरीद बहाल करें';

  @override
  String get studio => 'टेक्स्ट स्टूडियो';

  @override
  String get studioHint => 'खाली जगह सुधारें, खोजें और बदलें, सुनें और PDF बनाएँ।';

  @override
  String get studioInfo => 'कॉपी में बदलाव करें। बाहर जाने से पहले सहेजें या कॉपी करें। साझा करने तक पाठ डिवाइस पर ही रहता है।';

  @override
  String get studioLabel => 'लिखें या पेस्ट करें';

  @override
  String get words => 'शब्द';

  @override
  String get clean => 'खाली जगह सुधारें';

  @override
  String get undoClean => 'बदलाव वापस लें';

  @override
  String get studioFindReplace => 'खोजें और बदलें';

  @override
  String get studioFind => 'ठीक यही पाठ खोजें';

  @override
  String get studioReplace => 'इससे बदलें (हटाने के लिए खाली छोड़ें)';

  @override
  String studioMatches(int count) {
    return 'मिले: $count';
  }

  @override
  String get studioReplaceLimit => 'यह बदलाव 16,000 अक्षरों की सीमा पार कर देगा।';

  @override
  String get studioApplyReplace => 'सभी बदलें';

  @override
  String get copyText => 'टेक्स्ट कॉपी करें';

  @override
  String get pdfSave => 'PDF सहेजें';

  @override
  String get pdfDone => 'PDF सहेजी गई।';

  @override
  String get copiedText => 'टेक्स्ट कॉपी हुआ।';

  @override
  String get exportFailed => 'निर्यात नहीं हुआ। छोटा दस्तावेज़ या दूसरा फ़ोल्डर चुनें।';

  @override
  String get openStudio => 'कॉपी टेक्स्ट स्टूडियो में खोलें';

  @override
  String get voiceShort => 'बोलें या सुनें';

  @override
  String get writeShort => 'पत्र बनाएँ';
}
