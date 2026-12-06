class TokenInfo {
  final TokenType type;
  final int value;
  final String digitChar;
  final bool isMultiplier;

  const TokenInfo({
    required this.type,
    required this.value,
    this.digitChar = '',
    this.isMultiplier = false,
  });
}

enum TokenType {
  digit,
  rawNumber,
  teen,
  tens,
  hundred,
  scale,
}

class SpeechNumberParser {
  /// Extract numbers from recognized speech text in Arabic or English.
  /// Returns null if no valid numbers are found.
  static String? extractNumber(String text) {
    if (text.trim().isEmpty) return null;

    final normalized = _normalize(text);
    final tokens = _tokenize(normalized);

    if (tokens.isEmpty) return null;

    // Determine if this utterance contains natural number structural words:
    // (scale, hundred, tens, or teen)
    final hasNaturalScale = tokens.any((t) =>
        t.type == TokenType.scale ||
        t.type == TokenType.hundred ||
        t.type == TokenType.tens ||
        t.type == TokenType.teen);

    if (hasNaturalScale) {
      // Natural scale number parsing (e.g. "One thousand two hundred fifty", "ألف ومائتين وخمسين")
      return _parseNaturalNumber(tokens);
    }

    // Digit-by-digit or raw number sequence:
    // (e.g. "One two five zero", "واحد اثنين خمسة صفر", "123456", "12 34 56")
    final buffer = StringBuffer();
    for (final t in tokens) {
      buffer.write(t.digitChar);
    }
    final result = buffer.toString();
    return result.isEmpty ? null : result;
  }

  static String _normalize(String text) {
    // 1. Convert Arabic-Indic / Eastern digits to Western digits
    const arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const easternArabic = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(arabicIndic[i], '$i');
      text = text.replaceAll(easternArabic[i], '$i');
    }

    // 2. Remove Arabic diacritics & tatweel
    text = text.replaceAll(RegExp(r'[\u064B-\u065F\u0640]'), '');

    // 3. Lowercase English letters
    text = text.toLowerCase();

    // 4. Normalize Arabic letters
    text = text.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
    text = text.replaceAll('ة', 'ه');
    text = text.replaceAll('ى', 'ي');

    // 5. Replace non-alphanumeric punctuation with space
    text = text.replaceAll(RegExp(r'[^a-z0-9\s\u0600-\u06FF]'), ' ');

    return text.trim();
  }

  static List<TokenInfo> _tokenize(String text) {
    final rawWords =
        text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final List<TokenInfo> tokens = [];

    int i = 0;
    while (i < rawWords.length) {
      final word = rawWords[i];

      // Check 2-word combinations first (e.g. "احد عشر", "اثنا عشر", "ثلاثة عشر")
      if (i + 1 < rawWords.length) {
        final pair = '$word ${rawWords[i + 1]}';
        final pairToken = _matchSingleWordOrPair(pair);
        if (pairToken != null) {
          tokens.add(pairToken);
          i += 2;
          continue;
        }

        // Check if leading 'و' is prefixed to the first word of the pair (e.g. "واثنا عشر")
        if (word.startsWith('و') && word.length > 1) {
          final strippedPair = '${word.substring(1)} ${rawWords[i + 1]}';
          final strippedPairToken = _matchSingleWordOrPair(strippedPair);
          if (strippedPairToken != null) {
            tokens.add(strippedPairToken);
            i += 2;
            continue;
          }
        }
      }

      // Check single word
      final token = _matchSingleWordOrPair(word);
      if (token != null) {
        tokens.add(token);
      } else if (word.startsWith('و') && word.length > 1) {
        // Try stripping leading Arabic 'و' (and)
        final stripped = word.substring(1);
        final strippedToken = _matchSingleWordOrPair(stripped);
        if (strippedToken != null) {
          tokens.add(strippedToken);
        }
      }
      i++;
    }

    return tokens;
  }

  static TokenInfo? _matchSingleWordOrPair(String w) {
    // Check if it is a raw digit sequence
    if (RegExp(r'^\d+$').hasMatch(w)) {
      if (w.length == 1) {
        return TokenInfo(
          type: TokenType.digit,
          value: int.parse(w),
          digitChar: w,
        );
      } else {
        return TokenInfo(
          type: TokenType.rawNumber,
          value: int.tryParse(w) ?? 0,
          digitChar: w,
        );
      }
    }

    // Direct word map check
    return _wordMap[w];
  }

  static String _parseNaturalNumber(List<TokenInfo> tokens) {
    int total = 0;
    int currentGroup = 0;

    for (final token in tokens) {
      if (token.type == TokenType.scale) {
        if (token.isMultiplier) {
          int mult = token.value;
          currentGroup = (currentGroup == 0 ? 1 : currentGroup) * mult;
          total += currentGroup;
          currentGroup = 0;
        } else {
          total += token.value;
          currentGroup = 0;
        }
      } else if (token.type == TokenType.hundred) {
        if (token.isMultiplier) {
          int mult = token.value;
          currentGroup = (currentGroup == 0 ? 1 : currentGroup) * mult;
        } else {
          currentGroup += token.value;
        }
      } else if (token.type == TokenType.tens ||
          token.type == TokenType.teen ||
          token.type == TokenType.digit ||
          token.type == TokenType.rawNumber) {
        currentGroup += token.value;
      }
    }

    int result = total + currentGroup;
    return result.toString();
  }

  static final Map<String, TokenInfo> _wordMap = {
    // English Single Digits
    'zero': const TokenInfo(type: TokenType.digit, value: 0, digitChar: '0'),
    'oh': const TokenInfo(type: TokenType.digit, value: 0, digitChar: '0'),
    'nought': const TokenInfo(type: TokenType.digit, value: 0, digitChar: '0'),
    'nil': const TokenInfo(type: TokenType.digit, value: 0, digitChar: '0'),
    'one': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'two': const TokenInfo(type: TokenType.digit, value: 2, digitChar: '2'),
    'three': const TokenInfo(type: TokenType.digit, value: 3, digitChar: '3'),
    'four': const TokenInfo(type: TokenType.digit, value: 4, digitChar: '4'),
    'five': const TokenInfo(type: TokenType.digit, value: 5, digitChar: '5'),
    'six': const TokenInfo(type: TokenType.digit, value: 6, digitChar: '6'),
    'seven': const TokenInfo(type: TokenType.digit, value: 7, digitChar: '7'),
    'eight': const TokenInfo(type: TokenType.digit, value: 8, digitChar: '8'),
    'nine': const TokenInfo(type: TokenType.digit, value: 9, digitChar: '9'),

    // Arabic Single Digits
    'صفر': const TokenInfo(type: TokenType.digit, value: 0, digitChar: '0'),
    'زيرو': const TokenInfo(type: TokenType.digit, value: 0, digitChar: '0'),
    'واحد': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'واحده': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'احد': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'احدي': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'حاد': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'حادي': const TokenInfo(type: TokenType.digit, value: 1, digitChar: '1'),
    'اثنين': const TokenInfo(type: TokenType.digit, value: 2, digitChar: '2'),
    'اثنان': const TokenInfo(type: TokenType.digit, value: 2, digitChar: '2'),
    'اتنين': const TokenInfo(type: TokenType.digit, value: 2, digitChar: '2'),
    'اثنتين': const TokenInfo(type: TokenType.digit, value: 2, digitChar: '2'),
    'تين': const TokenInfo(type: TokenType.digit, value: 2, digitChar: '2'),
    'ثلاثه': const TokenInfo(type: TokenType.digit, value: 3, digitChar: '3'),
    'ثلاث': const TokenInfo(type: TokenType.digit, value: 3, digitChar: '3'),
    'تلاته': const TokenInfo(type: TokenType.digit, value: 3, digitChar: '3'),
    'تلات': const TokenInfo(type: TokenType.digit, value: 3, digitChar: '3'),
    'اربعة': const TokenInfo(type: TokenType.digit, value: 4, digitChar: '4'),
    'اربع': const TokenInfo(type: TokenType.digit, value: 4, digitChar: '4'),
    'خمسه': const TokenInfo(type: TokenType.digit, value: 5, digitChar: '5'),
    'خمس': const TokenInfo(type: TokenType.digit, value: 5, digitChar: '5'),
    'سته': const TokenInfo(type: TokenType.digit, value: 6, digitChar: '6'),
    'ست': const TokenInfo(type: TokenType.digit, value: 6, digitChar: '6'),
    'سبعه': const TokenInfo(type: TokenType.digit, value: 7, digitChar: '7'),
    'سبع': const TokenInfo(type: TokenType.digit, value: 7, digitChar: '7'),
    'ثمانيه': const TokenInfo(type: TokenType.digit, value: 8, digitChar: '8'),
    'ثماني': const TokenInfo(type: TokenType.digit, value: 8, digitChar: '8'),
    'ثمان': const TokenInfo(type: TokenType.digit, value: 8, digitChar: '8'),
    'تمانيه': const TokenInfo(type: TokenType.digit, value: 8, digitChar: '8'),
    'تمان': const TokenInfo(type: TokenType.digit, value: 8, digitChar: '8'),
    'تسعه': const TokenInfo(type: TokenType.digit, value: 9, digitChar: '9'),
    'تسع': const TokenInfo(type: TokenType.digit, value: 9, digitChar: '9'),

    // English Teens
    'eleven': const TokenInfo(type: TokenType.teen, value: 11),
    'twelve': const TokenInfo(type: TokenType.teen, value: 12),
    'thirteen': const TokenInfo(type: TokenType.teen, value: 13),
    'fourteen': const TokenInfo(type: TokenType.teen, value: 14),
    'fifteen': const TokenInfo(type: TokenType.teen, value: 15),
    'sixteen': const TokenInfo(type: TokenType.teen, value: 16),
    'seventeen': const TokenInfo(type: TokenType.teen, value: 17),
    'eighteen': const TokenInfo(type: TokenType.teen, value: 18),
    'nineteen': const TokenInfo(type: TokenType.teen, value: 19),

    // Arabic Teens
    'احداشر': const TokenInfo(type: TokenType.teen, value: 11),
    'احدعشر': const TokenInfo(type: TokenType.teen, value: 11),
    'احداعشر': const TokenInfo(type: TokenType.teen, value: 11),
    'احد عشر': const TokenInfo(type: TokenType.teen, value: 11),
    'احدي عشر': const TokenInfo(type: TokenType.teen, value: 11),
    'احدى عشر': const TokenInfo(type: TokenType.teen, value: 11),
    'اتناشر': const TokenInfo(type: TokenType.teen, value: 12),
    'اثناعشر': const TokenInfo(type: TokenType.teen, value: 12),
    'اثنيعشر': const TokenInfo(type: TokenType.teen, value: 12),
    'اثنا عشر': const TokenInfo(type: TokenType.teen, value: 12),
    'اثني عشر': const TokenInfo(type: TokenType.teen, value: 12),
    'اثنتا عشر': const TokenInfo(type: TokenType.teen, value: 12),
    'اثنتي عشر': const TokenInfo(type: TokenType.teen, value: 12),
    'تلاتاشر': const TokenInfo(type: TokenType.teen, value: 13),
    'ثلاثتاشر': const TokenInfo(type: TokenType.teen, value: 13),
    'ثلاثة عشر': const TokenInfo(type: TokenType.teen, value: 13),
    'ثلاث عشر': const TokenInfo(type: TokenType.teen, value: 13),
    'اربعتاشر': const TokenInfo(type: TokenType.teen, value: 14),
    'اربعة عشر': const TokenInfo(type: TokenType.teen, value: 14),
    'اربع عشر': const TokenInfo(type: TokenType.teen, value: 14),
    'خمستاشر': const TokenInfo(type: TokenType.teen, value: 15),
    'خمسة عشر': const TokenInfo(type: TokenType.teen, value: 15),
    'خمس عشر': const TokenInfo(type: TokenType.teen, value: 15),
    'ستاشر': const TokenInfo(type: TokenType.teen, value: 16),
    'ستة عشر': const TokenInfo(type: TokenType.teen, value: 16),
    'ست عشر': const TokenInfo(type: TokenType.teen, value: 16),
    'سبعتاشر': const TokenInfo(type: TokenType.teen, value: 17),
    'سبعة عشر': const TokenInfo(type: TokenType.teen, value: 17),
    'سبع عشر': const TokenInfo(type: TokenType.teen, value: 17),
    'تمانتاشر': const TokenInfo(type: TokenType.teen, value: 18),
    'ثمانية عشر': const TokenInfo(type: TokenType.teen, value: 18),
    'ثماني عشر': const TokenInfo(type: TokenType.teen, value: 18),
    'ثمان عشر': const TokenInfo(type: TokenType.teen, value: 18),
    'تسعتاشر': const TokenInfo(type: TokenType.teen, value: 19),
    'تسعة عشر': const TokenInfo(type: TokenType.teen, value: 19),
    'تسع عشر': const TokenInfo(type: TokenType.teen, value: 19),

    // English Tens
    'ten': const TokenInfo(type: TokenType.tens, value: 10),
    'twenty': const TokenInfo(type: TokenType.tens, value: 20),
    'thirty': const TokenInfo(type: TokenType.tens, value: 30),
    'forty': const TokenInfo(type: TokenType.tens, value: 40),
    'fifty': const TokenInfo(type: TokenType.tens, value: 50),
    'sixty': const TokenInfo(type: TokenType.tens, value: 60),
    'seventy': const TokenInfo(type: TokenType.tens, value: 70),
    'eighty': const TokenInfo(type: TokenType.tens, value: 80),
    'ninety': const TokenInfo(type: TokenType.tens, value: 90),

    // Arabic Tens
    'عشره': const TokenInfo(type: TokenType.tens, value: 10),
    'عشر': const TokenInfo(type: TokenType.tens, value: 10),
    'عشرون': const TokenInfo(type: TokenType.tens, value: 20),
    'عشرين': const TokenInfo(type: TokenType.tens, value: 20),
    'ثلاثون': const TokenInfo(type: TokenType.tens, value: 30),
    'ثلاثين': const TokenInfo(type: TokenType.tens, value: 30),
    'تلاتين': const TokenInfo(type: TokenType.tens, value: 30),
    'اربعون': const TokenInfo(type: TokenType.tens, value: 40),
    'اربعين': const TokenInfo(type: TokenType.tens, value: 40),
    'خمسون': const TokenInfo(type: TokenType.tens, value: 50),
    'خمسين': const TokenInfo(type: TokenType.tens, value: 50),
    'ستون': const TokenInfo(type: TokenType.tens, value: 60),
    'ستين': const TokenInfo(type: TokenType.tens, value: 60),
    'سبعون': const TokenInfo(type: TokenType.tens, value: 70),
    'سبعين': const TokenInfo(type: TokenType.tens, value: 70),
    'ثمانون': const TokenInfo(type: TokenType.tens, value: 80),
    'ثمانين': const TokenInfo(type: TokenType.tens, value: 80),
    'تمانين': const TokenInfo(type: TokenType.tens, value: 80),
    'تسعون': const TokenInfo(type: TokenType.tens, value: 90),
    'تسعين': const TokenInfo(type: TokenType.tens, value: 90),

    // English Hundreds & Scales
    'hundred': const TokenInfo(
        type: TokenType.hundred, value: 100, isMultiplier: true),
    'thousand': const TokenInfo(
        type: TokenType.scale, value: 1000, isMultiplier: true),
    'million': const TokenInfo(
        type: TokenType.scale, value: 1000000, isMultiplier: true),
    'billion': const TokenInfo(
        type: TokenType.scale, value: 1000000000, isMultiplier: true),

    // Arabic Hundreds
    'مائه': const TokenInfo(
        type: TokenType.hundred, value: 100, isMultiplier: true),
    'مئه': const TokenInfo(
        type: TokenType.hundred, value: 100, isMultiplier: true),
    'ميه': const TokenInfo(
        type: TokenType.hundred, value: 100, isMultiplier: true),
    'مائتان': const TokenInfo(type: TokenType.hundred, value: 200),
    'مائتين': const TokenInfo(type: TokenType.hundred, value: 200),
    'ميتين': const TokenInfo(type: TokenType.hundred, value: 200),
    'مئتان': const TokenInfo(type: TokenType.hundred, value: 200),
    'مئتين': const TokenInfo(type: TokenType.hundred, value: 200),
    'ثلاثمائه': const TokenInfo(type: TokenType.hundred, value: 300),
    'ثلاثمئه': const TokenInfo(type: TokenType.hundred, value: 300),
    'ثلاثميه': const TokenInfo(type: TokenType.hundred, value: 300),
    'تلاتميه': const TokenInfo(type: TokenType.hundred, value: 300),
    'اربعمائه': const TokenInfo(type: TokenType.hundred, value: 400),
    'اربعمئه': const TokenInfo(type: TokenType.hundred, value: 400),
    'اربعميه': const TokenInfo(type: TokenType.hundred, value: 400),
    'خمسمائه': const TokenInfo(type: TokenType.hundred, value: 500),
    'خمسمئه': const TokenInfo(type: TokenType.hundred, value: 500),
    'خمسميه': const TokenInfo(type: TokenType.hundred, value: 500),
    'ستمائه': const TokenInfo(type: TokenType.hundred, value: 600),
    'ستمئه': const TokenInfo(type: TokenType.hundred, value: 600),
    'ستميه': const TokenInfo(type: TokenType.hundred, value: 600),
    'سبعمائه': const TokenInfo(type: TokenType.hundred, value: 700),
    'سبعمئه': const TokenInfo(type: TokenType.hundred, value: 700),
    'سبعميه': const TokenInfo(type: TokenType.hundred, value: 700),
    'ثمانمائه': const TokenInfo(type: TokenType.hundred, value: 800),
    'ثمانمئه': const TokenInfo(type: TokenType.hundred, value: 800),
    'ثمانميه': const TokenInfo(type: TokenType.hundred, value: 800),
    'تمانميه': const TokenInfo(type: TokenType.hundred, value: 800),
    'تسعمائه': const TokenInfo(type: TokenType.hundred, value: 900),
    'تسعمئه': const TokenInfo(type: TokenType.hundred, value: 900),
    'تسعميه': const TokenInfo(type: TokenType.hundred, value: 900),

    // Arabic Scales
    'الف': const TokenInfo(
        type: TokenType.scale, value: 1000, isMultiplier: true),
    'الاف': const TokenInfo(
        type: TokenType.scale, value: 1000, isMultiplier: true),
    'الفان': const TokenInfo(type: TokenType.scale, value: 2000),
    'الفين': const TokenInfo(type: TokenType.scale, value: 2000),
    'مليون': const TokenInfo(
        type: TokenType.scale, value: 1000000, isMultiplier: true),
    'ملايين': const TokenInfo(
        type: TokenType.scale, value: 1000000, isMultiplier: true),
    'مليونان': const TokenInfo(type: TokenType.scale, value: 2000000),
    'مليونين': const TokenInfo(type: TokenType.scale, value: 2000000),
    'مليار': const TokenInfo(
        type: TokenType.scale, value: 1000000000, isMultiplier: true),
    'مليارات': const TokenInfo(
        type: TokenType.scale, value: 1000000000, isMultiplier: true),
    'ملياران': const TokenInfo(type: TokenType.scale, value: 2000000000),
    'مليارين': const TokenInfo(type: TokenType.scale, value: 2000000000),
    'بليون': const TokenInfo(
        type: TokenType.scale, value: 1000000000, isMultiplier: true),
  };
}
