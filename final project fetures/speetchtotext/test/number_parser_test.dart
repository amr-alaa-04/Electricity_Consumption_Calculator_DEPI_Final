import 'package:flutter_test/flutter_test.dart';
import 'package:speetchtotext/number_parser.dart';

void main() {
  group('SpeechNumberParser Tests', () {
    test('Arabic natural numbers', () {
      expect(SpeechNumberParser.extractNumber('العداد ألف ومائتين وخمسين'), equals('1250'));
      expect(SpeechNumberParser.extractNumber('القراءة هي ثلاثة آلاف وخمسمائة'), equals('3500'));
      expect(SpeechNumberParser.extractNumber('ألفان وخمسمائة'), equals('2500'));
      expect(SpeechNumberParser.extractNumber('ألفين وسبعمائة'), equals('2700'));
      expect(SpeechNumberParser.extractNumber('خمستاشر ألف'), equals('15000'));
      expect(SpeechNumberParser.extractNumber('سبعة وعشرين'), equals('27'));
      expect(SpeechNumberParser.extractNumber('مائة وواحد'), equals('101'));
      expect(SpeechNumberParser.extractNumber('خمسة وثلاثين ألف وسبعمائة وواحد وعشرين'), equals('35721'));
      expect(SpeechNumberParser.extractNumber('25 ألف'), equals('25000'));
    });

    test('Arabic digit by digit', () {
      expect(SpeechNumberParser.extractNumber('واحد اثنين خمسة صفر'), equals('1250'));
      expect(SpeechNumberParser.extractNumber('العداد واحد اثنين خمسة صفر'), equals('1250'));
      expect(SpeechNumberParser.extractNumber('صفر واحد اثنين ثلاثة'), equals('0123'));
      expect(SpeechNumberParser.extractNumber('زيرو واحد اتنين تلاتة'), equals('0123'));
    });

    test('English natural numbers', () {
      expect(SpeechNumberParser.extractNumber('One thousand two hundred fifty'), equals('1250'));
      expect(SpeechNumberParser.extractNumber('Meter reading is 2500'), equals('2500'));
      expect(SpeechNumberParser.extractNumber('two thousand five hundred'), equals('2500'));
      expect(SpeechNumberParser.extractNumber('twenty one thousand three hundred forty five'), equals('21345'));
      expect(SpeechNumberParser.extractNumber('one million five hundred thousand'), equals('1500000'));
      expect(SpeechNumberParser.extractNumber('one hundred and five'), equals('105'));
    });

    test('English digit by digit', () {
      expect(SpeechNumberParser.extractNumber('One two five zero'), equals('1250'));
      expect(SpeechNumberParser.extractNumber('zero five four three two one'), equals('054321'));
    });

    test('Arabic-Indic digits', () {
      expect(SpeechNumberParser.extractNumber('رقم العداد ١٢٣٤٥٦'), equals('123456'));
      expect(SpeechNumberParser.extractNumber('العداد ١٢٥٠'), equals('1250'));
      expect(SpeechNumberParser.extractNumber('٠١٢٣٤٥'), equals('012345'));
    });

    test('Western digits', () {
      expect(SpeechNumberParser.extractNumber('رقم العداد 123456'), equals('123456'));
      expect(SpeechNumberParser.extractNumber('Meter reading is 2500'), equals('2500'));
      expect(SpeechNumberParser.extractNumber('12 34 56'), equals('123456'));
    });

    test('No numbers in text', () {
      expect(SpeechNumberParser.extractNumber('مرحبا بكم في التطبيق'), isNull);
      expect(SpeechNumberParser.extractNumber('Hello world how are you'), isNull);
      expect(SpeechNumberParser.extractNumber('قراءة عداد الكهرباء'), isNull);
      expect(SpeechNumberParser.extractNumber(''), isNull);
      expect(SpeechNumberParser.extractNumber('   '), isNull);
    });
  });
}
