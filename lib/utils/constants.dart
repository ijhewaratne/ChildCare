// /lib/utils/constants.dart
// Agent C: Shared constants, colors, and trilingual strings.

import 'package:flutter/material.dart';

/// Muted color palette per Phase 1 PRD.
/// No red for non-emergency UI (red triggers anxiety in autistic children).
/// Amber/orange for warnings. Teal/blue for calm.
abstract class AppColors {
  static const Color primary = Color(0xFF00897B);       // Teal
  static const Color primaryDark = Color(0xFF004D40);   // Deep teal (Meltdown bg)
  static const Color secondary = Color(0xFF2196F3);     // Blue
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF5F5F5);    // Light grey
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF616161);
  static const Color error = Color(0xFFF44336);         // Red — emergency ONLY
  static const Color warning = Color(0xFFFF9800);       // Amber/orange
  static const Color success = Color(0xFF4CAF50);       // Green
  static const Color foodDrink = Color(0xFF4CAF50);
  static const Color actions = Color(0xFFFF9800);
  static const Color people = Color(0xFF2196F3);
  static const Color placesSocial = Color(0xFF9C27B0);
  static const Color feelingsBody = Color(0xFFFFC107);
  static const Color descriptors = Color(0xFF9E9E9E);
  static const Color emergency = Color(0xFFF44336);
}

/// Grid layout constants.
abstract class GridConfig {
  static const int columns = 4;
  static const int rowsPerPage = 3;
  static const int symbolsPerPage = columns * rowsPerPage; // 12
  static const double cellMinSize = 80.0; // 80x80 dp minimum tap target
  static const double cellSpacing = 8.0;
  static const double categoryTabHeight = 64.0;
  static const double captionBarHeight = 56.0;
  static const double bottomNavHeight = 72.0;
}

/// Category display metadata (labels, colors, icon hints).
abstract class Categories {
  static const List<String> orderedKeys = [
    'food_drink',
    'actions',
    'people',
    'places_social',
    'feelings_body',
    'descriptors',
    'emergency',
  ];

  static String label(String category, String language) {
    switch (category) {
      case 'food_drink':
        return _tr(language, en: 'Food', si: 'කෑම', ta: 'உணவு');
      case 'actions':
        return _tr(language, en: 'Do', si: 'කරන්න', ta: 'செய்');
      case 'people':
        return _tr(language, en: 'People', si: 'මිනිස්සු', ta: 'மக்கள்');
      case 'places_social':
        return _tr(language, en: 'Places', si: 'ස්ථාන', ta: 'இடம்');
      case 'feelings_body':
        return _tr(language, en: 'Feel', si: 'හැඟීම්', ta: 'உணர்வு');
      case 'descriptors':
        return _tr(language, en: 'More', si: 'වැඩි', ta: 'மேலும்');
      case 'emergency':
        return _tr(language, en: 'SOS', si: 'අනතුරු', ta: 'அவசரம்');
      default:
        return category;
    }
  }

  static Color color(String category) {
    switch (category) {
      case 'food_drink': return AppColors.foodDrink;
      case 'actions': return AppColors.actions;
      case 'people': return AppColors.people;
      case 'places_social': return AppColors.placesSocial;
      case 'feelings_body': return AppColors.feelingsBody;
      case 'descriptors': return AppColors.descriptors;
      case 'emergency': return AppColors.emergency;
      default: return AppColors.textSecondary;
    }
  }
}

/// Screen titles in all 3 languages.
abstract class Tr {
  static String appTitle(String lang) =>
      _tr(lang, en: 'Sahaya Voice', si: 'Sahaya Voice', ta: 'Sahaya Voice');

  static String aacBoard(String lang) =>
      _tr(lang, en: 'Talk', si: 'කතා කරන්න', ta: 'பேசு');

  static String firstThen(String lang) =>
      _tr(lang, en: 'First-Then', si: 'පළමු-පසුව', ta: 'முதலில்-பிறகு');

  static String meltdownHelper(String lang) =>
      _tr(lang, en: 'Help', si: 'උදව්', ta: 'உதவி');

  static String crisisCard(String lang) =>
      _tr(lang, en: 'Help Card', si: 'උදව් කාඩ්', ta: 'உதவி அட்டை');

  static String moodLog(String lang) =>
      _tr(lang, en: 'Log', si: 'ලාගු', ta: 'பதிவு');

  static String settings(String lang) =>
      _tr(lang, en: 'Settings', si: 'සැකසුම්', ta: 'அமைப்புகள்');

  static String share(String lang) =>
      _tr(lang, en: 'Share', si: 'බෙදාගන්න', ta: 'பகிர்');

  static String tapToSpeak(String lang) =>
      _tr(lang, en: 'Tap a picture to speak', si: 'කතා කිරීමට රූපයක් තට්ටු කරන්න', ta: 'பேச படத்தைத் தட்டவும்');

  static String clear(String lang) =>
      _tr(lang, en: 'Clear', si: 'මකන්න', ta: 'அழி');

  static String play(String lang) =>
      _tr(lang, en: 'Play', si: 'වාදනය', ta: 'இயக்கு');

  static String recordVoice(String lang) =>
      _tr(lang, en: 'Record Voice', si: 'හඬ පටිගත කරන්න', ta: 'குரலைப் பதிவு செய்');

  static String holdToRecord(String lang) =>
      _tr(lang, en: 'Hold to record', si: 'පටිගත කිරීමට තබාගන්න', ta: 'பதிவு செய்ய அழுத்தவும்');

  static String sos(String lang) =>
      _tr(lang, en: 'SOS — Send Help', si: 'SOS — උදව් යවන්න', ta: 'SOS — உதவி அனுப்பு');

  static String sosMessage(String lang) =>
      _tr(lang, en: 'SOS: I need immediate help. Location: ', si: 'SOS: මට වහාම උදව් අවශ්‍යයි. ස්ථානය: ', ta: 'SOS: எனக்கு உடனடி உதவி தேவை. இடம்: ');

  static String breathe(String lang) =>
      _tr(lang, en: 'Breathe with me...', si: 'මා සමඟ හුස්ම ගන්න...', ta: 'என்னுடன் மூச்சு விடுங்கள்...');

  static String first(String lang) =>
      _tr(lang, en: 'First', si: 'පළමු', ta: 'முதலில்');

  static String then(String lang) =>
      _tr(lang, en: 'Then', si: 'පසුව', ta: 'பிறகு');

  static String done(String lang) =>
      _tr(lang, en: 'Done!', si: 'ඉවරයි!', ta: 'முடிந்தது!');

  static String selectMood(String lang) =>
      _tr(lang, en: 'How did they feel?', si: 'ඔවුන්ට කෙසේ දැනුණාද?', ta: 'அவர்களுக்கு எப்படி இருந்தது?');

  static String selectTrigger(String lang) =>
      _tr(lang, en: 'What happened?', si: 'මොකක් වුණාද?', ta: 'என்ன நடந்தது?');

  static String selectResolution(String lang) =>
      _tr(lang, en: 'What helped?', si: 'උදව් වුණේ මොකක්ද?', ta: 'எது உதவியது?');

  static String save(String lang) =>
      _tr(lang, en: 'Save', si: 'සුරකින්න', ta: 'சேமி');

  static String myNameIs(String lang) => 'MY NAME IS'; // Always English on Crisis Card for strangers

  static String cannotSpeak(String lang) =>
      _tr(lang, en: 'I CANNOT SPEAK', si: 'මට කථා කිරීමට නොහැක', ta: 'என்னால் பேச முடியாது');

  static String howToHelp(String lang) =>
      _tr(lang, en: 'How to Help', si: 'උදව් කරන්නේ කෙසේද', ta: 'எப்படி உதவுவது');

  static String emergencyContact(String lang) =>
      _tr(lang, en: 'Emergency Contact', si: 'අනතුරු සබඳතා', ta: 'அவசர தொடர்பு');

  static String celebrationMessage(String lang, String symbolName, int count) {
    switch (lang) {
      case 'si':
        return 'ඔබ දින 7ක් Sahaya Voice භාවිතා කළා! ඔබේ දරුවා \'$symbolName\' ලකුණ $count වතාවක් තැබූවා. ඔබ එක්ව ඔවුන්ගේ හඬ ගොඩනඟමින් සිටිනවා.';
      case 'ta':
        return 'நீங்கள் 7 நாட்கள் Sahaya Voice பயன்படுத்தினீர்கள்! உங்கள் குழந்தை \'$symbolName\' ஐ $count முறைத் தட்டினார்கள். நீங்கள் ஒன்றாக அவர்களின் குரலைக் கட்டுகிறீர்கள்.';
      case 'en':
      default:
        return 'You used Sahaya Voice for 7 days! Your child tapped \'$symbolName\' $count times. You are building their voice together.';
    }
  }
}

// ── Private translation helper ──

String _tr(
  String lang, {
  required String en,
  required String si,
  required String ta,
}) {
  switch (lang) {
    case 'si': return si;
    case 'ta': return ta;
    case 'en':
    default: return en;
  }
}
