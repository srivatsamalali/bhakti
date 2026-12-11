/// Comprehensive localized devotional helper for Japa Mala and Sacred Sankalpa.
/// Supports: Kannada (kn), Marathi (mr), Hindi (hi), Telugu (te), Tamil (ta), Malayalam (ml), English (en)
class DevotionalLocalizations {
  DevotionalLocalizations._();

  static String japaMalaTitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಜಪಮಾಲೆ';
      case 'mr': return 'जपमाळ';
      case 'hi': return 'जपमाला';
      case 'te': return 'జపమాల';
      case 'ta': return 'ஜபமாலை';
      case 'ml': return 'ജപമാല';
      default: return 'Japa Mala';
    }
  }

  static String japaMalaSubtitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಪವಿತ್ರ ಮಂತ್ರ ಜಪ';
      case 'mr': return 'पवित्र मंत्र जप';
      case 'hi': return 'पवित्र मंत्र जप';
      case 'te': return 'పవిత్ర మంత్ర జపం';
      case 'ta': return 'புனித மந்திர ஜபம்';
      case 'ml': return 'പവിത്ര മന്ത്ര ജപം';
      default: return 'Chant sacred mantras';
    }
  }

  static String beadsBadge(String lang, int count) {
    switch (lang) {
      case 'kn': return '$count ಮಣಿಗಳು';
      case 'mr': return '$count मणी';
      case 'hi': return '$count मनके';
      case 'te': return '$count పూసలు';
      case 'ta': return '$count மணிகள்';
      case 'ml': return '$count മണികൾ';
      default: return '$count BEADS';
    }
  }

  static String sankalpaTitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಪವಿತ್ರ ಸಂಕಲ್ಪ';
      case 'mr': return 'पवित्र संकल्प';
      case 'hi': return 'पवित्र संकल्प';
      case 'te': return 'పవిత్ర సంకల్పం';
      case 'ta': return 'புனித சங்கல்பம்';
      case 'ml': return 'പവിത്ര സങ്കല്പം';
      default: return 'Sankalpa';
    }
  }

  static String sankalpaSubtitle(String lang) {
    switch (lang) {
      case 'kn': return 'ದೈನಂದಿನ ಸಾಧನಾ ವ್ರತ';
      case 'mr': return 'दैनिक साधना व्रत';
      case 'hi': return 'दैनिक साधना व्रत';
      case 'te': return 'రోజువారీ సాధనా వ్రతం';
      case 'ta': return 'தினசரி சாதனை விரதம்';
      case 'ml': return 'നിത്യ സാധനാ വ്രതം';
      default: return 'Daily spiritual goals';
    }
  }

  static String doneToday(String lang) {
    switch (lang) {
      case 'kn': return 'ಇಂದು ಸಂಪನ್ನ';
      case 'mr': return 'आज संपन्न';
      case 'hi': return 'आज संपन्न';
      case 'te': return 'నేడు పూర్తయింది';
      case 'ta': return 'இன்று முடிந்தது';
      case 'ml': return 'ഇന്ന് പൂർത്തിയായി';
      default: return 'DONE TODAY';
    }
  }

  static String newVow(String lang) {
    switch (lang) {
      case 'kn': return 'ಹೊಸ ಸಂಕಲ್ಪ';
      case 'mr': return 'नवीन संकल्प';
      case 'hi': return 'नया संकल्प';
      case 'te': return 'కొత్త సంకల్పం';
      case 'ta': return 'புதிய சங்கல்பம்';
      case 'ml': return 'പുതിയ സങ്കല്പം';
      default: return 'NEW VOW';
    }
  }

  static String streakText(String lang, int streak) {
    switch (lang) {
      case 'kn': return '$streak ದಿನಗಳ ಸರಣಿ';
      case 'mr': return '$streak दिवस सलग';
      case 'hi': return '$streak दिन लकीर';
      case 'te': return '$streak రోజుల సాధన';
      case 'ta': return '$streak நாட்கள் சாதனை';
      case 'ml': return '$streak ദിവസങ്ങൾ';
      default: return '${streak}D STREAK';
    }
  }

  static String dayProgress(String lang, int completed, int target) {
    switch (lang) {
      case 'kn': return 'ದಿನ $completed / $target';
      case 'mr': return 'दिवस $completed / $target';
      case 'hi': return 'दिन $completed / $target';
      case 'te': return 'రోజు $completed / $target';
      case 'ta': return 'நாள் $completed / $target';
      case 'ml': return 'ദിവസം $completed / $target';
      default: return 'Day $completed of $target';
    }
  }

  static String fulfilledText(String lang, int percent) {
    switch (lang) {
      case 'kn': return '$percent% ಸಂಪನ್ನ';
      case 'mr': return '$percent% पूर्ण';
      case 'hi': return '$percent% पूर्ण';
      case 'te': return '$percent% పూర్తయింది';
      case 'ta': return '$percent% நிறைவேறியது';
      case 'ml': return '$percent% പൂർത്തിയായി';
      default: return '$percent% Fulfilled';
    }
  }

  static String completeTodayBtn(String lang) {
    switch (lang) {
      case 'kn': return 'ಇಂದಿನ ಸಾಧನೆ ಪೂರ್ಣಗೊಳಿಸಿ';
      case 'mr': return 'आजची साधना पूर्ण करा';
      case 'hi': return 'आज की साधना पूर्ण करें';
      case 'te': return 'నేటి సాధన పూర్తి చేయండి';
      case 'ta': return 'இன்றைய சாதனையை முடிக்கவும்';
      case 'ml': return 'ഇന്നത്തെ സാധന പൂർത്തിയാക്കുക';
      default: return "COMPLETE TODAY'S DEVOTION";
    }
  }

  static String devotionCompletedBtn(String lang) {
    switch (lang) {
      case 'kn': return 'ಇಂದಿನ ಸೇವೆ ಸಂಪನ್ನವಾಗಿದೆ 🙏';
      case 'mr': return 'आजची साधना संपन्न झाली 🙏';
      case 'hi': return 'आज की साधना संपन्न हुई 🙏';
      case 'te': return 'నేటి సేవ పూర్తయింది 🙏';
      case 'ta': return 'இன்றைய சேவை முடிவடைந்தது 🙏';
      case 'ml': return 'ഇന്നത്തെ സാധന പൂർത്തിയായി 🙏';
      default: return 'DEVOTION COMPLETED TODAY 🙏';
    }
  }

  static String tapToChant(String lang) {
    switch (lang) {
      case 'kn': return 'ಜಪಿಸಲು ಸ್ಪರ್ಶಿಸಿ (ಎಲ್ಲಿಯಾದರೂ ಮುಟ್ಟಿ)';
      case 'mr': return 'जप करण्यासाठी स्पर्श करा (कुठेही दाबा)';
      case 'hi': return 'जप के लिए स्पर्श करें (कहीं भी छुएं)';
      case 'te': return 'జపం చేయడానికి తాకండి (ఎక్కడైనా తాకండి)';
      case 'ta': return 'ஜபம் செய்ய தொடவும் (எங்கு வேண்டுமானாலும்)';
      case 'ml': return 'ജപം ചെയ്യാൻ സ്പർശിക്കുക (എവിടെയും)';
      default: return 'TAP TO CHANT (OR TAP ANYWHERE)';
    }
  }

  static String lifetimeChantsText(String lang, int count) {
    switch (lang) {
      case 'kn': return 'ಒಟ್ಟು ಪವಿತ್ರ ಸಮರ್ಪಣೆ: $count ಜಪ';
      case 'mr': return 'एकूण पवित्र समर्पण: $count जप';
      case 'hi': return 'कुल पवित्र समर्पण: $count जप';
      case 'te': return 'మొత్తం పవిత్ర సమర్పణ: $count జపం';
      case 'ta': return 'மொத்த புனித சமர்ப்பணம்: $count ஜபம்';
      case 'ml': return 'ആകെ പവിത്ര സമർപ്പണം: $count ജപം';
      default: return 'Lifetime Sacred Offerings: $count chants';
    }
  }

  static String celebrationTitle(String lang) {
    switch (lang) {
      case 'kn': return '೧೦೮ ಪವಿತ್ರ ಜಪ ಸಂಪೂರ್ಣವಾಯಿತು!';
      case 'mr': return '१०८ पवित्र जप संपन्न झाले!';
      case 'hi': return '१०८ पवित्र जप संपन्न हुए!';
      case 'te': return '108 పవిత్ర జపం పూర్తయింది!';
      case 'ta': return '108 புனித ஜபம் முடிவடைந்தது!';
      case 'ml': return '108 പവിത്ര ജപം പൂർത്തിയായി!';
      default: return '108 Sacred Chants Completed!';
    }
  }

  static String celebrationSubtitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಒಂದು ಪವಿತ್ರ ಜಪಮಾಲೆ ಸಿದ್ಧಿಸಿದೆ. ಭಗವಂತನ ದಿವ್ಯ ಅನುಗ್ರಹ ನಿಮ್ಮ ಮೇಲಿರಲಿ.';
      case 'mr': return 'एक पवित्र जपमाळ पूर्ण झाली. ईश्वराची कृपा सदैव आपल्या पाठीशी राहो.';
      case 'hi': return 'एक पवित्र जपमाला पूर्ण हुई। प्रभु की असीम कृपा आप पर सदैव बनी रहे।';
      case 'te': return 'ఒక పవిత్ర జపమాల పూర్తయింది. భగవంతుని దివ్య అనుగ్రహం మీకు లభించుగాక.';
      case 'ta': return 'ஒரு புனித ஜபமாலை நிறைவடைந்தது. இறைவனின் அருள் என்றும் நிலைக்கட்டும்.';
      case 'ml': return 'ഒരു പവിത്ര ജപമാല പൂർത്തിയായി. ഈശ്വരാനുഗ്രഹം എപ്പോഴും ഉണ്ടാകട്ടെ.';
      default: return 'One sacred mala successfully completed. May the supreme grace be with you.';
    }
  }

  static String chooseMantra(String lang) {
    switch (lang) {
      case 'kn': return 'ಪವಿತ್ರ ಮಂತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ';
      case 'mr': return 'पवित्र मंत्र निवडा';
      case 'hi': return 'पवित्र मंत्र चुनें';
      case 'te': return 'పవిత్ర మంత్రాన్ని ఎంచుకోండి';
      case 'ta': return 'புனித மந்திரத்தைத் தேர்வுசெய்க';
      case 'ml': return 'പവിത്ര മന്ത്രം തിരഞ്ഞെടുക്കുക';
      default: return 'Choose Sacred Mantra';
    }
  }

  static String beadTypeName(String beadKey, String lang) {
    switch (beadKey.toLowerCase()) {
      case 'rudraksha':
        switch (lang) {
          case 'kn': return 'ರುದ್ರಾಕ್ಷಿ';
          case 'mr': return 'रुद्राक्ष';
          case 'hi': return 'रुद्राक्ष';
          case 'te': return 'రుద్రాక్ష';
          case 'ta': return 'ருத்ராட்சம்';
          case 'ml': return 'രുദ്രാക്ഷം';
          default: return 'RUDRAKSHA';
        }
      case 'tulsi':
        switch (lang) {
          case 'kn': return 'ತುಳಸಿ';
          case 'mr': return 'तुळशी';
          case 'hi': return 'तुलसी';
          case 'te': return 'తులసి';
          case 'ta': return 'துளசி';
          case 'ml': return 'തുളസി';
          default: return 'TULSI';
        }
      case 'sphatika':
        switch (lang) {
          case 'kn': return 'ಸ್ಪಟಿಕ';
          case 'mr': return 'स्फटिक';
          case 'hi': return 'स्फटिक';
          case 'te': return 'స్పటికం';
          case 'ta': return 'ஸ்படிகம்';
          case 'ml': return 'സ്ഫടികം';
          default: return 'SPHATIKA';
        }
      case 'lotus':
        switch (lang) {
          case 'kn': return 'ಕಮಲ ಮಣಿ';
          case 'mr': return 'कमळ बीज';
          case 'hi': return 'कमलगट्टा';
          case 'te': return 'కమల పూసలు';
          case 'ta': return 'தாமரை மணி';
          case 'ml': return 'താമര മണി';
          default: return 'LOTUS';
        }
      case 'sandalwood':
        switch (lang) {
          case 'kn': return 'ಶ್ರೀಗಂಧ';
          case 'mr': return 'चंदन';
          case 'hi': return 'चंदन';
          case 'te': return 'చందనం';
          case 'ta': return 'சந்தனம்';
          case 'ml': return 'ചന്ദനം';
          default: return 'SANDALWOOD';
        }
      default:
        return beadKey.toUpperCase();
    }
  }

  static String rankTitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಪ್ರಸ್ತುತ ಸಾಧನಾ ಶ್ರೇಣಿ';
      case 'mr': return 'सध्याची साधना श्रेणी';
      case 'hi': return 'वर्तमान साधना स्तर';
      case 'te': return 'ప్రస్తుత సాధనా స్థాయి';
      case 'ta': return 'தற்போதைய சாதனா நிலை';
      case 'ml': return 'നിലവിലെ സാധനാ തലം';
      default: return 'Current Sadhana Rank';
    }
  }

  static String beginSankalpa(String lang) {
    switch (lang) {
      case 'kn': return 'ಪವಿತ್ರ ಸಂಕಲ್ಪ ಸ್ವೀಕಾರ';
      case 'mr': return 'पवित्र संकल्प स्वीकारा';
      case 'hi': return 'पवित्र संकल्प ग्रहण';
      case 'te': return 'పవిత్ర సంకల్ప స్వీకారం';
      case 'ta': return 'புனித சங்கல்பம் ஏற்பு';
      case 'ml': return 'പവിത്ര സങ്കല്പം സ്വീകരിക്കുക';
      default: return 'Begin a Sacred Sankalpa';
    }
  }

  static String sadhanaTypeLabel(String lang) {
    switch (lang) {
      case 'kn': return 'ಸಾಧನೆಯ ಪ್ರಕಾರ:';
      case 'mr': return 'साधनेचा प्रकार:';
      case 'hi': return 'साधना का प्रकार:';
      case 'te': return 'సాధన రకం:';
      case 'ta': return 'சாதனை வகை:';
      case 'ml': return 'സാധന തരം:';
      default: return 'Sadhana Type:';
    }
  }

  static String vowNameLabel(String lang) {
    switch (lang) {
      case 'kn': return 'ಸಂಕಲ್ಪದ ಹೆಸರು';
      case 'mr': return 'संकल्पाचे नाव';
      case 'hi': return 'संकल्प का नाम';
      case 'te': return 'సంకల్ప నామము';
      case 'ta': return 'சங்கல்பப் பெயர்';
      case 'ml': return 'സങ്കല്പ നാമം';
      default: return 'Sankalpa Vow Name';
    }
  }

  static String intentionLabel(String lang) {
    switch (lang) {
      case 'kn': return 'ಆಧ್ಯಾತ್ಮಿಕ ಹೇತು (ಸಂಕಲ್ಪ ಉದ್ದೇಶ)';
      case 'mr': return 'आध्यात्मिक हेतू (संकल्प उद्देश)';
      case 'hi': return 'आध्यात्मिक हेतु (संकल्प उद्देश्य)';
      case 'te': return 'ఆధ్యాత్మిక ఉద్దేశ్యం (సంకల్ప హేతువు)';
      case 'ta': return 'ஆன்மீக நோக்கம் (சங்கல்ப ஹேது)';
      case 'ml': return 'ആത്മീയ ഉദ്ദേശ്യം (സങ്കല്പ ഹേതു)';
      default: return 'Spiritual Intention (Sankalpa Hetu)';
    }
  }

  static String durationLabel(String lang) {
    switch (lang) {
      case 'kn': return 'ಅವಧಿ (ವೈದಿಕ ಸಾಧನಾ ಚಕ್ರ):';
      case 'mr': return 'कालावधी (वैदिक साधना चक्र):';
      case 'hi': return 'अवधि (वैदिक साधना चक्र):';
      case 'te': return 'కాలపరిమితి (వైదిక సాధనా చక్రం):';
      case 'ta': return 'கால அளவு (வேத சாதனா சுழற்சி):';
      case 'ml': return 'കാലാവധി (വൈദിക സാധനാ ചക്രം):';
      default: return 'Duration (Vedic Sadhana Cycle):';
    }
  }

  static String daysChip(String lang, int days) {
    switch (lang) {
      case 'kn': return '$days ದಿನಗಳು';
      case 'mr': return '$days दिवस';
      case 'hi': return '$days दिन';
      case 'te': return '$days రోజులు';
      case 'ta': return '$days நாட்கள்';
      case 'ml': return '$days ദിവസങ്ങൾ';
      default: return '$days Days';
    }
  }

  static String customDaysLabel(String lang) {
    switch (lang) {
      case 'kn': return 'ನಿಮ್ಮ ಆಯ್ಕೆಯ ದಿನಗಳು (1–365):';
      case 'mr': return 'तुमचे दिवस निवडा (1–365):';
      case 'hi': return 'अपनी पसंद के दिन (1–365):';
      case 'te': return 'మీకు కావాల్సిన రోజులు (1–365):';
      case 'ta': return 'விருப்ப நாட்கள் (1–365):';
      case 'ml': return 'ഇഷ്ടമുള്ള ദിവസങ്ങൾ (1–365):';
      default: return 'Custom Days (1–365):';
    }
  }

  static String customChip(String lang) {
    switch (lang) {
      case 'kn': return 'ಸ್ವಂತ ಆಯ್ಕೆ';
      case 'mr': return 'कस्टम';
      case 'hi': return 'कस्टम';
      case 'te': return 'కస్టమ్';
      case 'ta': return 'விருப்பம்';
      case 'ml': return 'ഇഷ്ടം';
      default: return 'Custom';
    }
  }

  static String sealVowBtn(String lang) {
    switch (lang) {
      case 'kn': return 'ಸಂಕಲ್ಪ ಸ್ವೀಕರಿಸಿ';
      case 'mr': return 'संकल्प ग्रहण करा';
      case 'hi': return 'संकल्प ग्रहण करें';
      case 'te': return 'సంకల్పం స్వీకరించండి';
      case 'ta': return 'சங்கல்பம் ஏற்கவும்';
      case 'ml': return 'സങ്കല്പം സ്വീകരിക്കുക';
      default: return 'Seal Sacred Vow';
    }
  }

  static String categoryName(String cat, String lang) {
    switch (cat.toLowerCase()) {
      case 'pooja':
        switch (lang) {
          case 'kn': return 'ಪೂಜೆ';
          case 'mr': return 'पूजा';
          case 'hi': return 'पूजा';
          case 'te': return 'పూజ';
          case 'ta': return 'பூஜை';
          case 'ml': return 'പൂജ';
          default: return 'POOJA';
        }
      case 'japa':
        switch (lang) {
          case 'kn': return 'ಜಪ';
          case 'mr': return 'जप';
          case 'hi': return 'जप';
          case 'te': return 'జపం';
          case 'ta': return 'ஜபம்';
          case 'ml': return 'ജപം';
          default: return 'JAPA';
        }
      case 'stotra':
        switch (lang) {
          case 'kn': return 'ಸ್ತೋತ್ರ';
          case 'mr': return 'स्तोत्र';
          case 'hi': return 'स्तोत्र';
          case 'te': return 'స్తోత్రం';
          case 'ta': return 'ஸ்தோத்திரம்';
          case 'ml': return 'സ്തോത്രം';
          default: return 'STOTRA';
        }
      case 'dhyana':
        switch (lang) {
          case 'kn': return 'ಧ್ಯಾನ';
          case 'mr': return 'ध्यान';
          case 'hi': return 'ध्यान';
          case 'te': return 'ధ్యానం';
          case 'ta': return 'தியானம்';
          case 'ml': return 'ധ്യാനം';
          default: return 'DHYANA';
        }
      default:
        return cat.toUpperCase();
    }
  }

  static Map<String, String> getPresetVow(String category, int days, String lang) {
    String name;
    String hetu;

    switch (category) {
      case 'pooja':
        switch (lang) {
          case 'kn':
            name = '$days-ದಿನಗಳ ಪ್ರಾತಃಕಾಲ ಪೂಜೆ';
            hetu = 'ಶಾಂತಿ, ಏಕಾಗ್ರತೆ ಮತ್ತು ದೈವಿಕ ಕೃಪೆಗಾಗಿ';
            break;
          case 'mr':
            name = '$days-दिवसीय प्रातःकालीन पूजा';
            hetu = 'शांती, आध्यात्मिक एकाग्रता आणि ईश्वरीय कृपेसाठी';
            break;
          case 'hi':
            name = '$days-दिवसीय प्रातःकालीन पूजा';
            hetu = 'शांति, आध्यात्मिक एकाग्रता और दैवीय कृपा हेतु';
            break;
          case 'te':
            name = '$days-రోజుల ప్రాతఃకాల పూజ';
            hetu = 'శాంతి, ఆధ్యాత్మిక ఏకాగ్రత మరియు దైవ కృప కోసం';
            break;
          case 'ta':
            name = '$days-நாள் காலை பூஜை';
            hetu = 'அமைதி, ஆன்மீகக் கவனம் மற்றும் தெய்வீக அருளுக்காக';
            break;
          case 'ml':
            name = '$days-ദിവസത്തെ പ്രഭാത പൂജ';
            hetu = 'ശാന്തി, ആത്മീയ ഏകാഗ്രത, ദൈവ കൃപയ്ക്കായി';
            break;
          default:
            name = '$days-Day Pratahkaala Pooja';
            hetu = 'For peace, spiritual focus, and divine grace';
        }
        break;
      case 'japa':
        switch (lang) {
          case 'kn':
            name = '$days-ದಿನಗಳ ಮಂತ್ರ ಜಪ';
            hetu = 'ಮನಸ್ಸಿನ ಶಾಂತಿ ಮತ್ತು ಆಧ್ಯಾತ್ಮಿಕ ಜಾಗೃತಿಗಾಗಿ';
            break;
          case 'mr':
            name = '$days-दिवसीय मंत्र जप';
            hetu = 'मनाची शांती आणि आंतरिक आध्यात्मिक जागृतीसाठी';
            break;
          case 'hi':
            name = '$days-दिवसीय मंत्र जप';
            hetu = 'मन की शांति और आंतरिक आध्यात्मिक जागृति हेतु';
            break;
          case 'te':
            name = '$days-రోజుల మంత్ర జపం';
            hetu = 'మనశ్శాంతి మరియు ఆంతరిక ఆధ్యాత్మిక జాగృతి కోసం';
            break;
          case 'ta':
            name = '$days-நாள் மந்திர ஜபம்';
            hetu = 'மன அமைதி மற்றும் ஆன்மீக விழிப்புணர்வுக்கு';
            break;
          case 'ml':
            name = '$days-ദിവസത്തെ മന്ത്ര ജപം';
            hetu = 'മനസ്സിന്റെ ശാന്തിക്കും ആത്മീയ ഉണർവിനുമായി';
            break;
          default:
            name = '$days-Day Mantra Japa';
            hetu = 'To calm the mind and awaken inner spiritual consciousness';
        }
        break;
      case 'stotra':
        switch (lang) {
          case 'kn':
            name = '$days-ದಿನಗಳ ಸ್ತೋತ್ರ ಪಾರಾಯಣ';
            hetu = 'ರಕ್ಷಣೆ ಮತ್ತು ಸಮೃದ್ಧಿಗಾಗಿ ನಿತ್ಯ ಪಠಣ';
            break;
          case 'mr':
            name = '$days-दिवसीय स्तोत्र पारायण';
            hetu = 'संरक्षण आणि समृद्धीसाठी नित्य पठण';
            break;
          case 'hi':
            name = '$days-दिवसीय स्तोत्र पारायण';
            hetu = 'सुरक्षा और समृद्धि हेतु नित्य पाठ';
            break;
          case 'te':
            name = '$days-రోజుల స్తోత్ర పారాయణం';
            hetu = 'రక్షణ మరియు శ్రేయస్సు కోసం నిత్య పారాయణం';
            break;
          case 'ta':
            name = '$days-நாள் ஸ்தோத்திர பாராயணம்';
            hetu = 'பாதுகாப்பு மற்றும் செழிப்புக்கான தினசரி பாராயணம்';
            break;
          case 'ml':
            name = '$days-ദിവസത്തെ സ്തോത്ര പാരായണം';
            hetu = 'സംരക്ഷണത്തിനും സമൃദ്ധിക്കുമായി നിത്യ പാരായണം';
            break;
          default:
            name = '$days-Day Stotra Parayana';
            hetu = 'Daily sacred recitation for protection and prosperity';
        }
        break;
      case 'dhyana':
        switch (lang) {
          case 'kn':
            name = '$days-ದಿನಗಳ ಧ್ಯಾನ ಸಾಧನೆ';
            hetu = 'ಮೌನ ಧ್ಯಾನ ಮತ್ತು ಪರಮಾತ್ಮನೊಂದಿಗೆ ಅನುಸಂಧಾನ';
            break;
          case 'mr':
            name = '$days-दिवसीय ध्यान साधना';
            hetu = 'मौन ध्यान आणि परमात्म्याशी अनुसंधान';
            break;
          case 'hi':
            name = '$days-दिवसीय ध्यान साधना';
            hetu = 'मौन ध्यान और परमात्मा से अंतःसंबंध';
            break;
          case 'te':
            name = '$days-రోజుల ధ్యాన సాధన';
            hetu = 'మౌన ధ్యానం మరియు పరమాత్మతో అనుసంధానం';
            break;
          case 'ta':
            name = '$days-நாள் தியான சாதனை';
            hetu = 'மௌன தியானம் மற்றும் பரமாத்மாவுடன் இணைப்பு';
            break;
          case 'ml':
            name = '$days-ദിവസത്തെ ധ്യാന സാധന';
            hetu = 'മൗന ധ്യാനവും പരമാത്മാവുമായുള്ള ബന്ധവും';
            break;
          default:
            name = '$days-Day Dhyana Sadhana';
            hetu = 'Silent meditation and connection with the supreme';
        }
        break;
      default:
        name = '$days-Day Pratahkaala Pooja';
        hetu = 'For peace, spiritual focus, and divine grace';
    }

    return {'title': name, 'intention': hetu};
  }

  static String emptySankalpaTitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಯಾವುದೇ ಸಕ್ರಿಯ ಸಂಕಲ್ಪವಿಲ್ಲ';
      case 'mr': return 'कोणताही सक्रिय संकल्प नाही';
      case 'hi': return 'कोई सक्रिय संकल्प नहीं';
      case 'te': return 'సక్రియ సంకల్పం లేదు';
      case 'ta': return 'செயலில் உள்ள சங்கல்பம் இல்லை';
      case 'ml': return 'സജീവ സങ്കല്പം ലഭ്യമല്ല';
      default: return 'No Active Sankalpa';
    }
  }

  static String emptySankalpaDesc(String lang) {
    switch (lang) {
      case 'kn': return 'ದೈನಂದಿನ ಪೂಜೆ, ಜಪ ಅಥವಾ ಸ್ತೋತ್ರ ಪಠಣದ ಪವಿತ್ರ ಸಂಕಲ್ಪ ಸ್ವೀಕರಿಸಿ. ೨೧ ಅಥವಾ ೪೮ ದಿನಗಳ ದೃಢ ಭಕ್ತಿ ಸಮರ್ಪಿಸಿ.';
      case 'mr': return 'दैनिक पूजा, जप किंवा स्तोत्र पठणाचा पवित्र संकल्प करा. २१ किंवा ४८ दिवसांची दृढ भक्ती समर्पित करा.';
      case 'hi': return 'दैनिक पूजा, जप या स्तोत्र पाठ का पवित्र संकल्प लें। २१ या ४८ दिनों की दृढ़ भक्ति समर्पित करें।';
      case 'te': return 'రోజువారీ పూజ, జపం లేదా స్తోత్ర పారాయణం కోసం పవిత్ర సంకల్పం తీసుకోండి. 21 లేదా 48 రోజుల దృఢ భక్తిని సమర్పించండి.';
      case 'ta': return 'தினசரி பூஜை, ஜபம் அல்லது ஸ்தோத்திர பாராயணத்திற்கு புனித சங்கல்பம் ஏற்கவும். 21 அல்லது 48 நாட்கள் உறுதியான பக்தியை அர்ப்பணிக்கவும்.';
      case 'ml': return 'നിത്യ പൂജ, ജപം അല്ലെങ്കിൽ സ്തോത്ര പാരായണത്തിനായി പവിത്ര സങ്കല്പം സ്വീകരിക്കുക. 21 അല്ലെങ്കിൽ 48 ദിവസത്തെ ഭക്തി സമർപ്പിക്കുക.';
      default: return 'Take a sacred oath to perform daily pooja, japa, or stotra recitation. Dedicate 21 or 48 days of steady devotion.';
    }
  }

  static String takeVowBtn(String lang) {
    switch (lang) {
      case 'kn': return 'ಪವಿತ್ರ ಸಂಕಲ್ಪ ಸ್ವೀಕರಿಸಿ';
      case 'mr': return 'पवित्र संकल्प स्वीकारा';
      case 'hi': return 'पवित्र संकल्प लें';
      case 'te': return 'పవిత్ర సంకల్పం తీసుకోండి';
      case 'ta': return 'புனித சங்கல்பம் ஏற்கவும்';
      case 'ml': return 'പവിത്ര സങ്കല്പം സ്വീകരിക്കുക';
      default: return 'Take a Sacred Vow (Sankalpa)';
    }
  }

  static String sadhanaCalendar(String lang) {
    switch (lang) {
      case 'kn': return 'ಸಾಧನಾ ಮಂಡಲ ಕ್ಯಾಲೆಂಡರ್';
      case 'mr': return 'साधना मंडल कॅलेंडर';
      case 'hi': return 'साधना मंडल कैलेंडर';
      case 'te': return 'సాధనా మండల క్యాలెండర్';
      case 'ta': return 'சாதனா மண்டல காலண்டர்';
      case 'ml': return 'സാധനാ മണ്ഡല കലണ്ടർ';
      default: return 'Sadhana Mandala Calendar';
    }
  }

  static String checkInCelebrationTitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಪವಿತ್ರ ವ್ರತ ಸಮರ್ಪಿಸಲಾಗಿದೆ!';
      case 'mr': return 'पवित्र व्रत संपन्न झाले!';
      case 'hi': return 'पवित्र व्रत संपन्न हुआ!';
      case 'te': return 'పవిత్ర వ్రతం సమర్పించబడింది!';
      case 'ta': return 'புனித விரதம் நிறைவேறியது!';
      case 'ml': return 'പവിത്ര വ്രതം സമർപ്പിച്ചു!';
      default: return 'Sacred Vow Honored!';
    }
  }

  static String checkInCelebrationMsg(String lang, int day) {
    switch (lang) {
      case 'kn': return '$dayನೇ ದಿನದ ಸಾಧನೆ ಭಕ್ತಿಯಿಂದ ಸಂಪನ್ನವಾಗಿದೆ. ಭಗವಂತನ ಕೃಪೆ ನಿಮ್ಮ ಮೇಲಿರಲಿ.';
      case 'mr': return '$day व्या दिवसाची साधना भक्तीभावाने संपन्न झाली. ईश्वराची कृपा सदैव आपल्यावर राहो.';
      case 'hi': return '$day वें दिन की साधना भक्तिभाव से संपन्न हुई। प्रभु की कृपा आप पर बनी रहे।';
      case 'te': return '$day వ రోజు సాధన భక్తితో పూర్తయింది. దైవ కృప మీపై ఉండుగాక.';
      case 'ta': return '$day வது நாள் சாதனை பக்தியுடன் முடிந்தது. இறைவனின் அருள் கிடைக்கட்டும்.';
      case 'ml': return '$day-ാം ദിവസത്തെ സാധന ഭക്തിയോടെ പൂർത്തിയായി. ദൈവ കൃപ ഉണ്ടാകട്ടെ.';
      default: return 'Day $day completed with true devotion. May the grace of the divine bless your thoughts and actions today.';
    }
  }

  static String spiritualBadgeText(int completedDays, String lang) {
    if (completedDays >= 48) {
      switch (lang) {
        case 'kn': return 'ತಪಸ್ವಿ (ಮಹಾ ಸಾಧಕ)';
        case 'mr': return 'तपस्वी (महा साधक)';
        case 'hi': return 'तपस्वी (महा साधक)';
        case 'te': return 'తపస్వి (మహా సాధకుడు)';
        case 'ta': return 'தபஸ்வி (மகா சாதகர்)';
        case 'ml': return 'തപസ്വി (മഹാ സാധകൻ)';
        default: return 'Tapasvi (Maha Sadhaka)';
      }
    } else if (completedDays >= 21) {
      switch (lang) {
        case 'kn': return 'ನಿಯಮ ಪಾಲಕ (ನಿಷ್ಠಾವಂತ ಭಕ್ತ)';
        case 'mr': return 'नियम पालक (निष्ठित भक्त)';
        case 'hi': return 'नियम पालक (निष्ठित भक्त)';
        case 'te': return 'నియమ పాలక (నిష్ఠావంతుడు)';
        case 'ta': return 'நியம பாலகர் (ஒழுங்கான பக்தர்)';
        case 'ml': return 'നിയമ പാലകൻ (നിഷ്ഠയുള്ള ഭക്തൻ)';
        default: return 'Niyama Palaka (Disciplined Devotee)';
      }
    } else if (completedDays >= 7) {
      switch (lang) {
        case 'kn': return 'ಸಾಧಕ (ದೀಕ್ಷಿತ)';
        case 'mr': return 'साधक (दीक्षित)';
        case 'hi': return 'साधक (दीक्षित)';
        case 'te': return 'సాధకుడు (దీక్షితుడు)';
        case 'ta': return 'சாதகர் (தீட்சை பெற்றவர்)';
        case 'ml': return 'സാധകൻ (ദീക്ഷിതൻ)';
        default: return 'Sadhaka (Initiated)';
      }
    } else {
      switch (lang) {
        case 'kn': return 'ಆರಂಭಕ (ಜಿಜ್ಞಾಸು)';
        case 'mr': return 'आरंभक (जिज्ञासू)';
        case 'hi': return 'आरंभक (जिज्ञासु)';
        case 'te': return 'ఆరంభకుడు (జిజ్ఞాసి)';
        case 'ta': return 'ஆரம்பகர் (ஆர்வலர்)';
        case 'ml': return 'ആരംഭകൻ (അന്വേഷി)';
        default: return 'Aarambhaka (Seeker)';
      }
    }
  }

  static String malaNumberBadge(String lang, int count) {
    switch (lang) {
      case 'kn': return 'ಮಾಲೆ #$count';
      case 'mr': return 'माळ #$count';
      case 'hi': return 'माला #$count';
      case 'te': return 'మాల #$count';
      case 'ta': return 'மாலை #$count';
      case 'ml': return 'മാല #$count';
      default: return 'Mala #$count';
    }
  }

  static String resetMalaTitle(String lang) {
    switch (lang) {
      case 'kn': return 'ಪ್ರಸ್ತುತ ಜಪಮಾಲೆ ಮರುಹೊಂದಿಸಬೇಕೆ?';
      case 'mr': return 'सध्याची जपमाळ रीसेट करायची का?';
      case 'hi': return 'क्या वर्तमान जपमाला रीसेट करें?';
      case 'te': return 'ప్రస్తుత జపమాలను రీసెట్ చేయాలా?';
      case 'ta': return 'தற்போதைய ஜபமாலையை மீட்டமைக்கவா?';
      case 'ml': return 'നിലവിലെ ജപമാല റീസെറ്റ് ചെയ്യണോ?';
      default: return 'Reset Current Mala?';
    }
  }

  static String resetMalaDesc(String lang, int currentBead) {
    switch (lang) {
      case 'kn': return 'ಇದು ನಿಮ್ಮ ಪ್ರಸ್ತುತ ಮಣಿಗಳ ಎಣಿಕೆಯನ್ನು $currentBead ರಿಂದ 0 ಕ್ಕೆ ಮರುಹೊಂದಿಸುತ್ತದೆ. ಒಟ್ಟು ಜಪದ ಎಣಿಕೆ ಸಂರಕ್ಷಿತವಾಗಿರುತ್ತದೆ.';
      case 'mr': return 'यामुळे तुमची सध्याची मणी संख्या $currentBead वरून ० वर येईल. एकूण जप संख्या सुरक्षित राहील.';
      case 'hi': return 'यह आपकी वर्तमान मनका गिनती $currentBead से ० पर रीसेट कर देगा। कुल जप संख्या सुरक्षित रहेगी।';
      case 'te': return 'ఇది మీ ప్రస్తుత పూసల సంఖ్యను $currentBead నుండి 0 కి రీసెట్ చేస్తుంది. మొత్తం జపం సంఖ్య సురక్షితంగా ఉంటుంది.';
      case 'ta': return 'இது உங்கள் தற்போதைய மணி எண்ணிக்கையை $currentBead இலிருந்து 0 ஆக மீட்டமைக்கும். மொத்த ஜப எண்ணிக்கை பாதுகாப்பாக இருக்கும்.';
      case 'ml': return 'ഇത് നിങ്ങളുടെ നിലവിലെ മണി എണ്ണം $currentBead-ൽ നിന്ന് 0 ആക്കും. ആകെ ജപ എണ്ണം നിലനിൽക്കും.';
      default: return 'This will reset your current bead count from $currentBead back to 0. Lifetime chants will be preserved.';
    }
  }

  static String cancelBtn(String lang) {
    switch (lang) {
      case 'kn': return 'ರದ್ದು';
      case 'mr': return 'रद्द करा';
      case 'hi': return 'रद्द करें';
      case 'te': return 'రద్దు';
      case 'ta': return 'ரத்து செய்';
      case 'ml': return 'റദ്ദാക്കുക';
      default: return 'Cancel';
    }
  }

  static String resetBtn(String lang) {
    switch (lang) {
      case 'kn': return 'ಮರುಹೊಂದಿಸಿ';
      case 'mr': return 'रीसेट करा';
      case 'hi': return 'रीसेट करें';
      case 'te': return 'రీసెట్';
      case 'ta': return 'மீட்டமை';
      case 'ml': return 'റീസെറ്റ്';
      default: return 'Reset';
    }
  }
}
