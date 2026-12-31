import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  String language = 'English';
  bool isDark = true;
  bool isReadingMode = false;
  bool isCalculatorOpen = false;
  bool isOnline = true;
  String role = 'Student';
  String phone = '';
  String displayName = 'Bright Star Learner';
  String board = 'CBSE';
  String stream = 'Science';
  List<int> selectedClasses = [];
  List<Map<String, dynamic>> uploadedPDFs = [];
  List<Map<String, dynamic>> uploadedVideos = [];
  List<Map<String, dynamic>> uploadedTests = [];
  List<Map<String, dynamic>> testResults = [];
  List<Map<String, dynamic>> doubts = [];
  List<Map<String, dynamic>> notifications = [];
  Set<String> bookmarks = {};
  Set<String> downloaded = {};
  Map<String, int> progress = {};
  Map<String, int> lastReadPage = {};
  Set<String> completedItems = {};

  static const Map<String, Map<String, String>> _translations = {
    'welcome': {'English': 'Welcome to Bright Star', 'Hindi': 'Bright Star में आपका स्वागत है', 'Bangla': 'Bright Star-এ স্বাগতম'},
    'home': {'English': 'Home', 'Hindi': 'होम', 'Bangla': 'হোম'},
    'test': {'English': 'Test Series', 'Hindi': 'टेस्ट सीरीज़', 'Bangla': 'টেস্ট সিরিজ'},
    'account': {'English': 'Account', 'Hindi': 'अकाउंट', 'Bangla': 'অ্যাকাউন্ট'},
    'upload': {'English': 'Upload', 'Hindi': 'अपलोड', 'Bangla': 'আপলোড'},
    'subjects': {'English': 'Subjects', 'Hindi': 'विषय', 'Bangla': 'বিষয়'},
    'search': {'English': 'Search classes, subjects, chapters, PDFs', 'Hindi': 'कक्षा, विषय, अध्याय, PDF खोजें', 'Bangla': 'ক্লাস, বিষয়, অধ্যায়, PDF খুঁজুন'},
    'test_series': {'English': 'TEST SERIES', 'Hindi': 'टेस्ट सीरीज़', 'Bangla': 'টেস্ট সির��জ'},
    'continue': {'English': 'Continue', 'Hindi': 'आगे बढ़ें', 'Bangla': 'এগিয়ে যান'},
    'select_language': {'English': 'Choose your language', 'Hindi': 'अपनी भाषा चुनें', 'Bangla': 'আপনার ভাষা বেছে নিন'},
    'select_role': {'English': 'Choose your role', 'Hindi': 'अपनी भूमिका चुनें', 'Bangla': 'আপনার ভূমিকা বেছে নিন'},
    'mobile_login': {'English': 'Mobile number', 'Hindi': 'मोबाइल नंबर', 'Bangla': 'মোবাইল নম্বর'},
    'enter_otp': {'English': 'Enter demo OTP (123456)', 'Hindi': 'डेमो OTP डालें (123456)', 'Bangla': 'ডেমো OTP দিন (123456)'},
    'choose_board': {'English': 'Choose board', 'Hindi': 'बोर्ड चुनें', 'Bangla': 'বোর্ড বেছে নিন'},
    'choose_class': {'English': 'Choose class', 'Hindi': 'कक्षा चुनें', 'Bangla': 'ক্লাস বেছে নিন'},
    'chapters': {'English': 'Chapters', 'Hindi': 'अध्याय', 'Bangla': 'অধ্যায়'},
    'pdf_notes': {'English': 'PDF NOTES', 'Hindi': 'PDF नोट्स', 'Bangla': 'PDF নোটস'},
    'videos': {'English': 'VIDEO LECTURES', 'Hindi': 'वीडियो लेक्चर', 'Bangla': 'ভিডিও লেকচার'},
    'saved': {'English': 'My Saved', 'Hindi': 'मेरी सेव की गई चीज़ें', 'Bangla': 'আমার সংরক্ষিত'},
    'notifications': {'English': 'Notifications', 'Hindi': 'सूचनाएँ', 'Bangla': 'বিজ্ঞপ্তি'},
    'doubts': {'English': 'Doubts', 'Hindi': 'सवाल पूछें', 'Bangla': 'প্রশ্ন করুন'},
    'downloads': {'English': 'Downloads', 'Hindi': 'डाउनलोड', 'Bangla': 'ডাউনলোড'},
    'logout': {'English': 'Logout', 'Hindi': 'लॉग आउट', 'Bangla': 'লগ আউট'},
    'no_content': {'English': 'Nothing here yet. Your teacher will add content soon.', 'Hindi': 'अभी यहाँ कुछ नहीं है। शिक्षक जल्द सामग्री जोड़ेंगे।', 'Bangla': 'এখানে এখনও কিছু নেই। শিক্ষক শীঘ্রই যোগ করবেন।'},
    'offline': {'English': 'You are Offline', 'Hindi': 'आप ऑफलाइन हैं', 'Bangla': 'আপনি অফলাইনে আছেন'},
  };

  String t(String key) => _translations[key]?[language] ?? _translations[key]?['English'] ?? key;
  void setLanguage(String value) { language = value; save(); notifyListeners(); }
  void setRole(String value) { role = value; selectedClasses.clear(); save(); notifyListeners(); }
  void setPhone(String value) { phone = value; save(); notifyListeners(); }
  void setDisplayName(String value) { displayName = value; save(); notifyListeners(); }
  void setBoard(String value) { board = value; save(); notifyListeners(); }
  void setStream(String value) { stream = value; save(); notifyListeners(); }
  void toggleDark() { isDark = !isDark; save(); notifyListeners(); }
  void toggleReadingMode() { isReadingMode = !isReadingMode; save(); notifyListeners(); }
  void setOnline(bool value) { isOnline = value; notifyListeners(); }
  void toggleCalculator() { isCalculatorOpen = !isCalculatorOpen; notifyListeners(); }

  void toggleClass(int value) {
    if (role == 'Student') {
      selectedClasses = [value];
    } else if (selectedClasses.contains(value)) {
      selectedClasses.remove(value);
    } else {
      selectedClasses.add(value);
      selectedClasses.sort();
    }
    save(); notifyListeners();
  }

  void addPDF(Map<String, dynamic> item) {
    uploadedPDFs.insert(0, {...item, 'id': 'pdf_${DateTime.now().microsecondsSinceEpoch}'});
    notifications.insert(0, {'title': 'New PDF Uploaded', 'body': item['title'] ?? 'New notes added', 'time': DateTime.now().toIso8601String()});
    save(); notifyListeners();
  }
  void addVideo(Map<String, dynamic> item) {
    uploadedVideos.insert(0, {...item, 'id': 'video_${DateTime.now().microsecondsSinceEpoch}'});
    notifications.insert(0, {'title': 'New Video Uploaded', 'body': item['title'] ?? 'New lecture added', 'time': DateTime.now().toIso8601String()});
    save(); notifyListeners();
  }
  void addTest(Map<String, dynamic> item) {
    uploadedTests.insert(0, {...item, 'id': 'test_${DateTime.now().microsecondsSinceEpoch}'});
    notifications.insert(0, {'title': 'New Test Available', 'body': item['title'] ?? 'A new test is ready', 'time': DateTime.now().toIso8601String()});
    save(); notifyListeners();
  }
  void saveTestResult(Map<String, dynamic> result) { testResults.insert(0, result); save(); notifyListeners(); }
  void addDoubt(String question) {
    doubts.insert(0, {'question': question, 'answer': '', 'created': DateTime.now().toIso8601String()});
    save(); notifyListeners();
  }
  void answerDoubt(int index, String answer) {
    if (index >= 0 && index < doubts.length) { doubts[index]['answer'] = answer; save(); notifyListeners(); }
  }
  void toggleBookmark(String id) {
    if (!bookmarks.add(id)) bookmarks.remove(id);
    save(); notifyListeners();
  }
  bool isBookmarked(String id) => bookmarks.contains(id);
  void markDownloaded(String id) { downloaded.add(id); save(); notifyListeners(); }
  bool isDownloaded(String id) => downloaded.contains(id);
  void setProgress(String key, int value) { progress[key] = value.clamp(0, 100); save(); notifyListeners(); }
  void setLastReadPage(String key, int value) { lastReadPage[key] = value; save(); }
  void markCompleted(String key) { completedItems.add(key); save(); notifyListeners(); }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('language', language);
    await p.setBool('isDark', isDark);
    await p.setBool('isReadingMode', isReadingMode);
    await p.setString('role', role);
    await p.setString('phone', phone);
    await p.setString('displayName', displayName);
    await p.setString('board', board);
    await p.setString('stream', stream);
    await p.setStringList('selectedClasses', selectedClasses.map((e) => '$e').toList());
    await p.setString('uploadedPDFs', jsonEncode(uploadedPDFs));
    await p.setString('uploadedVideos', jsonEncode(uploadedVideos));
    await p.setString('uploadedTests', jsonEncode(uploadedTests));
    await p.setString('testResults', jsonEncode(testResults));
    await p.setString('doubts', jsonEncode(doubts));
    await p.setString('notifications', jsonEncode(notifications));
    await p.setStringList('bookmarks', bookmarks.toList());
    await p.setStringList('downloaded', downloaded.toList());
    await p.setString('progress', jsonEncode(progress));
    await p.setString('lastReadPage', jsonEncode(lastReadPage));
    await p.setStringList('completedItems', completedItems.toList());
  }

  Future<void> loadSaved() async {
    final p = await SharedPreferences.getInstance();
    language = p.getString('language') ?? language;
    isDark = p.getBool('isDark') ?? isDark;
    isReadingMode = p.getBool('isReadingMode') ?? isReadingMode;
    role = p.getString('role') ?? role;
    phone = p.getString('phone') ?? phone;
    displayName = p.getString('displayName') ?? displayName;
    board = p.getString('board') ?? board;
    stream = p.getString('stream') ?? stream;
    selectedClasses = (p.getStringList('selectedClasses') ?? []).map((e) => int.tryParse(e) ?? 0).where((e) => e >= 6 && e <= 12).toList();
    uploadedPDFs = _decodeList(p.getString('uploadedPDFs'));
    uploadedVideos = _decodeList(p.getString('uploadedVideos'));
    uploadedTests = _decodeList(p.getString('uploadedTests'));
    testResults = _decodeList(p.getString('testResults'));
    doubts = _decodeList(p.getString('doubts'));
    notifications = _decodeList(p.getString('notifications'));
    bookmarks = (p.getStringList('bookmarks') ?? []).toSet();
    downloaded = (p.getStringList('downloaded') ?? []).toSet();
    progress = _decodeMap(p.getString('progress')).map((k, v) => MapEntry(k, (v as num).toInt()));
    lastReadPage = _decodeMap(p.getString('lastReadPage')).map((k, v) => MapEntry(k, (v as num).toInt()));
    completedItems = (p.getStringList('completedItems') ?? []).toSet();
    notifyListeners();
  }
  List<Map<String, dynamic>> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try { return (jsonDecode(raw) as List).cast<Map<String, dynamic>>(); } catch (_) { return []; }
  }
  Map<String, dynamic> _decodeMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try { return Map<String, dynamic>.from(jsonDecode(raw)); } catch (_) { return {}; }
  }
}
