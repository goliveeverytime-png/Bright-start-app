class ChapterData {
  final String name;
  final int pdfCount;
  final int videoCount;
  final String code;
  const ChapterData(this.name, this.pdfCount, this.videoCount, this.code);
  String get ncertUrl => 'https://ncert.nic.in/ncerts/l/$code.pdf';
}

class SubjectData {
  final String name;
  final String icon;
  final List<ChapterData> chapters;
  const SubjectData(this.name, this.icon, this.chapters);
  int get pdfCount => chapters.fold(0, (sum, c) => sum + c.pdfCount);
  int get videoCount => chapters.fold(0, (sum, c) => sum + c.videoCount);
}

class AppData {
  static const List<String> classNames = ['Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10', 'Class 11', 'Class 12'];

  static const Map<String, List<String>> _cbse = {
    '6-8': ['Hindi', 'English', 'Maths', 'Science', 'Social Science', 'Sanskrit'],
    '9-10': ['Hindi', 'English', 'Maths', 'Science', 'Social Science', 'IT'],
    'science': ['Physics', 'Chemistry', 'Maths', 'Biology', 'English'],
    'commerce': ['Accountancy', 'Business Studies', 'Economics', 'English'],
    'arts': ['History', 'Geography', 'Political Science', 'Hindi', 'English'],
  };
  static const Map<String, List<String>> _up = {
    '6-8': ['Hindi', 'English', 'Maths', 'Vigyan', 'Samajik Vigyan', 'Sanskrit'],
    '9-10': ['Hindi', 'English', 'Maths', 'Vigyan', 'Samajik Vigyan'],
    '11-12': ['Hindi', 'English', 'Maths', 'Physics', 'Chemistry', 'Biology', 'Economics', 'History', 'Geography', 'Civics'],
  };

  static List<String> subjectsFor(String board, int grade, [String stream = 'Science']) {
    if (board == 'UP Board') {
      if (grade <= 8) return _up['6-8']!;
      if (grade <= 10) return _up['9-10']!;
      return _up['11-12']!;
    }
    if (grade <= 8) return _cbse['6-8']!;
    if (grade <= 10) return _cbse['9-10']!;
    return _cbse[stream.toLowerCase()] ?? _cbse['science']!;
  }

  static List<SubjectData> subjectData(String board, int grade, [String stream = 'Science']) {
    final names = subjectsFor(board, grade, stream);
    return List.generate(names.length, (i) {
      final subject = names[i];
      final chapters = List.generate(5, (j) {
        final chapterNo = j + 1;
        final code = '${grade}${(i + 1).toString().padLeft(2, '0')}${chapterNo.toString().padLeft(2, '0')}';
        return ChapterData('Chapter $chapterNo: ${_chapterTitle(subject, chapterNo)}', 2 + (j % 2), 1 + (j % 3), code);
      });
      return SubjectData(subject, _iconFor(subject), chapters);
    });
  }

  static String _chapterTitle(String subject, int n) {
    const titles = ['Introduction and Basics', 'Core Concepts', 'Understanding the Topic', 'Practice and Application', 'Revision and Assessment'];
    return '${subject} - ${titles[n - 1]}';
  }

  static String _iconFor(String subject) {
    final s = subject.toLowerCase();
    if (s.contains('math') || s.contains('account')) return 'calculate';
    if (s.contains('science') || s.contains('vigyan') || s.contains('physics') || s.contains('chemistry') || s.contains('biology')) return 'science';
    if (s.contains('history') || s.contains('geography') || s.contains('social') || s.contains('civics') || s.contains('political')) return 'public';
    if (s.contains('english') || s.contains('hindi') || s.contains('sanskrit')) return 'menu_book';
    if (s.contains('economics') || s.contains('business')) return 'trending_up';
    return 'school';
  }
}
