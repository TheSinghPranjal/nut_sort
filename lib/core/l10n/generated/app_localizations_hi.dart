// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get subtitle => 'कलर पज़ल';

  @override
  String get play => 'खेलें';

  @override
  String get continueGame => 'जारी रखें';

  @override
  String get levels => 'लेवल';

  @override
  String get island => 'द्वीप';

  @override
  String levelNumber(int level) {
    return 'लेवल $level';
  }

  @override
  String completedOf(int done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get music => 'संगीत';

  @override
  String get sound => 'साउंड इफ़ेक्ट';

  @override
  String get vibration => 'वाइब्रेशन';

  @override
  String get language => 'भाषा';

  @override
  String get systemLanguage => 'डिवाइस की भाषा';

  @override
  String get appearance => 'दिखावट';

  @override
  String get lightMode => 'लाइट मोड';

  @override
  String get darkMode => 'डार्क मोड';

  @override
  String get systemTheme => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get privacyPolicy => 'प्राइवेसी पॉलिसी';

  @override
  String get privacyBody =>
      'Nut Sort आपकी प्रोग्रेस, इनाम और सेटिंग्स सिर्फ़ इसी डिवाइस पर रखता है। कोई अकाउंट नहीं है और हम आपका नाम, संपर्क या लोकेशन इकट्ठा नहीं करते।\n\nविज्ञापन Google AdMob देता है। विज्ञापन दिखाने और मापने के लिए Google आपके डिवाइस की विज्ञापन आईडी, आईपी पता और विज्ञापनों से जुड़ी जानकारी प्रोसेस कर सकता है। जहाँ कानून ज़रूरी बनाता है, वहाँ पहले आपकी सहमति ली जाती है और आप उसे बाद में सेटिंग्स में बदल सकते हैं।\n\n“प्रोग्रेस मिटाएँ” से या गेम हटाकर आप सारा डेटा कभी भी मिटा सकते हैं।';

  @override
  String get adPrivacy => 'विज्ञापन प्राइवेसी विकल्प';

  @override
  String get resetProgress => 'प्रोग्रेस मिटाएँ';

  @override
  String get resetBody => 'आपके लेवल, सिक्के और द्वीप हमेशा के लिए मिट जाएँगे।';

  @override
  String get reset => 'मिटाएँ';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get back => 'वापस';

  @override
  String get undo => 'अनडू';

  @override
  String get addBolt => 'बोल्ट';

  @override
  String get hint => 'हिंट';

  @override
  String get restart => 'फिर से';

  @override
  String get restartBody => 'यह लेवल शुरू से खेलें?';

  @override
  String get moves => 'चालें';

  @override
  String get movesLeft => 'बची चालें';

  @override
  String get victoryTitle => 'शाबाश!';

  @override
  String get alreadyRewarded => 'इनाम पहले ही मिल चुका है';

  @override
  String get nextLevel => 'अगला लेवल';

  @override
  String get replay => 'दोबारा खेलें';

  @override
  String get home => 'होम';

  @override
  String get allLevelsDone => 'आपने सभी लेवल पूरे कर लिए!';

  @override
  String get stuckTitle => 'कोई चाल नहीं बची';

  @override
  String get stuckBody =>
      'कुछ चालें अनडू करें, बोल्ट जोड़ें या फिर से शुरू करें।';

  @override
  String get limitTitle => 'चालें ख़त्म';

  @override
  String get limitBody =>
      'चालें वापस पाने के लिए अनडू करें या फिर से शुरू करें।';

  @override
  String get hintDeadEnd => 'यह बोर्ड अब हल नहीं हो सकता। कुछ चालें अनडू करें।';

  @override
  String get hintUnknown =>
      'यहाँ कोई हिंट नहीं मिला। कुछ चालें अनडू करके देखें।';

  @override
  String get hintPlay => 'यह चाल चलें';

  @override
  String get nothingToUndo => 'अनडू करने को कुछ नहीं';

  @override
  String get boltLimit => 'हर लेवल में सिर्फ़ एक अतिरिक्त बोल्ट';

  @override
  String unlocksAt(int level) {
    return 'लेवल $level पर खुलेगा';
  }

  @override
  String offerUndo(int count) {
    return '$count और अनडू पाएँ';
  }

  @override
  String get offerBolt => 'इस लेवल के लिए एक अतिरिक्त बोल्ट पाएँ';

  @override
  String offerHint(int count) {
    return '$count और हिंट पाएँ';
  }

  @override
  String get watchAd => 'विज्ञापन देखें';

  @override
  String get noThanks => 'नहीं, धन्यवाद';

  @override
  String get notEnoughCoins => 'सिक्के कम हैं';

  @override
  String get adNotReady => 'अभी कोई विज्ञापन नहीं है';

  @override
  String get tipSelect => 'ऊपर का नट उठाने के लिए बोल्ट पर टैप करें';

  @override
  String get tipPlace => 'अब इसे रखने के लिए इस बोल्ट पर टैप करें';

  @override
  String get tipMatch => 'नट खाली बोल्ट पर या अपने रंग पर ही जाता है';

  @override
  String get tipGoal => 'जीतने के लिए हर रंग एक बोल्ट पर जमा करें';

  @override
  String get tipEmpty => 'खाली बोल्ट आपके काम की जगह हैं';

  @override
  String get tipUndo => 'ग़लत चाल? अनडू से वापस लें';

  @override
  String get tipDrag => 'आप नट को खींचकर भी ले जा सकते हैं';

  @override
  String get tipHint => 'अटक गए? हिंट अच्छी चाल दिखाता है';

  @override
  String get tipPlan => 'चलने से पहले देखें कि नीचे क्या है';

  @override
  String get tipStars => 'कम चालें, ज़्यादा सितारे';

  @override
  String get tipReady => 'अब आप सब जानते हैं। मज़े करें!';

  @override
  String get tipExtraBolt => 'नया: जगह कम हो तो एक अतिरिक्त बोल्ट जोड़ें';

  @override
  String get tipLocked => 'ताला खोलने के लिए उस पर लिखे जितने रंग पूरे करें';

  @override
  String get tipLimit => 'चुनौती: चालें ख़त्म होने से पहले हल करें';

  @override
  String get tipTall => 'लंबे बोल्ट पर एक रंग के ज़्यादा नट आते हैं';

  @override
  String get tipMystery => 'छिपे नट ऊपर आने पर अपना रंग दिखाते हैं';

  @override
  String get tipFrozen => 'नट छुड़ाने के लिए ताले पर लिखे रंग पूरे करें';

  @override
  String get tipReveal => 'हर पूरा रंग और छिपे नट दिखाता है';

  @override
  String get challenge => 'चुनौती';

  @override
  String get beginner => 'शुरुआती';

  @override
  String get easy => 'आसान';

  @override
  String get medium => 'मध्यम';

  @override
  String get intermediate => 'इंटरमीडिएट';

  @override
  String get advanced => 'एडवांस्ड';

  @override
  String get hard => 'कठिन';

  @override
  String get expert => 'एक्सपर्ट';

  @override
  String get master => 'मास्टर';

  @override
  String get legend => 'लीजेंड';

  @override
  String get mythic => 'मिथिक';

  @override
  String get immortal => 'अमर';

  @override
  String get levelLocked => 'पहले पिछला लेवल पूरा करें';

  @override
  String get build => 'बनाएँ';

  @override
  String get built => 'बन गया';

  @override
  String needLevels(int count) {
    return '$count लेवल पूरे करें';
  }

  @override
  String get needScrews => 'स्क्रू पाने के लिए लेवल जीतें';

  @override
  String get islandEmpty => 'अपनी पहली सजावट बनाएँ';

  @override
  String get itemPalm => 'ताड़ का पेड़';

  @override
  String get itemBeach => 'बीच';

  @override
  String get itemGarden => 'बग़ीचा';

  @override
  String get itemCottage => 'कॉटेज';

  @override
  String get itemBridge => 'पुल';

  @override
  String get itemFountain => 'फव्वारा';

  @override
  String get itemPine => 'चीड़ का पेड़';

  @override
  String get itemWindmill => 'पवनचक्की';

  @override
  String get itemStatue => 'सुनहरा नट';

  @override
  String get itemLighthouse => 'लाइटहाउस';

  @override
  String get itemBalloon => 'गुब्बारा';

  @override
  String get itemCastle => 'महल';

  @override
  String coinsLabel(int count) {
    return '$count सिक्के';
  }

  @override
  String screwsLabel(int count) {
    return '$count स्क्रू';
  }

  @override
  String starsLabel(int count) {
    return '3 में से $count सितारे';
  }

  @override
  String boltLabel(int number, int count, int capacity) {
    return 'बोल्ट $number, $capacity में से $count नट';
  }
}
