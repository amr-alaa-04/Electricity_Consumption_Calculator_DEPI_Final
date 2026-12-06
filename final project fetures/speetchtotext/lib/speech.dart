import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'number_parser.dart';

class SpeechScreen extends StatefulWidget {
  const SpeechScreen({super.key});

  @override
  State<SpeechScreen> createState() => _SpeechScreenState();
}

class _SpeechScreenState extends State<SpeechScreen> {
  final SpeechToText _speechToText = SpeechToText();
  final TextEditingController _textController = TextEditingController();

  bool _speechEnabled = false;
  bool _isInitializing = false;
  String _statusText = '';
  String _lastRecognizedWords = '';

  @override
  void initState() {
    super.initState();
    _requestPermissionAndInit();
  }

  /// طلب إذن المايك وتهيئة المحرك
  Future<void> _requestPermissionAndInit() async {
    setState(() {
      _isInitializing = true;
      _statusText = 'جاري طلب إذن المايك والتهيئة...';
    });

    try {
      _speechEnabled = await _speechToText.initialize(
        onError: (errorNotification) {
          setState(() {
            _statusText = 'خطأ: ${errorNotification.errorMsg}';
          });
        },
        onStatus: (status) {
          if (mounted) setState(() {});
        },
      );

      if (_speechEnabled) {
        _statusText = '';
      } else {
        _statusText = 'تم رفض الإذن أو المايك غير مدعوم على الجهاز';
      }
    } catch (e) {
      _statusText = 'حدث خطأ أثناء طلب الإذن: $e';
    }

    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  /// تشغيل / إيقاف التسجيل
  void _toggleListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
      setState(() {});
    } else {
      _lastRecognizedWords = '';
      setState(() {
        _statusText = '';
      });

      await _speechToText.listen(
        onResult: _onSpeechResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.confirmation,
          localeId: 'ar_EG', // كود اللغة العربية (أو 'en_US' للإنجليزي)
        ),
      );
      setState(() {});
    }
  }

  /// استلام النص المسموع واستخراج الأرقام فقط لكتابتها داخل الـ TextFormField
  void _onSpeechResult(SpeechRecognitionResult result) {
    if (result.recognizedWords.trim() == _lastRecognizedWords.trim()) {
      return;
    }
    _lastRecognizedWords = result.recognizedWords;

    final extractedNumber =
        SpeechNumberParser.extractNumber(result.recognizedWords);

    if (extractedNumber != null && extractedNumber.isNotEmpty) {
      if (_textController.text != extractedNumber) {
        setState(() {
          _textController.text = extractedNumber;
          _textController.selection = TextSelection.fromPosition(
            TextPosition(offset: _textController.text.length),
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isListening = _speechToText.isListening;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Speech to Text'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // TextFormField لعرض الكلام
            TextFormField(
              controller: _textController,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: 'الكلام هيظهر هنا...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),

            // حالة التحميل أثناء طلب الإذن
            if (_isInitializing)
              const CircularProgressIndicator()
            else
              ElevatedButton.icon(
                onPressed: _speechEnabled
                    ? _toggleListening
                    : _requestPermissionAndInit,
                icon: Icon(
                  !_speechEnabled
                      ? Icons.security
                      : (isListening ? Icons.stop : Icons.mic),
                ),
                label: Text(
                  !_speechEnabled
                      ? 'سماح بإذن المايك'
                      : (isListening ? 'Stop' : 'Start'),
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                  backgroundColor: !_speechEnabled
                      ? Colors.orange
                      : (isListening ? Colors.red : Colors.blue),
                  foregroundColor: Colors.white,
                ),
              ),

            if (_statusText.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text(
                _statusText,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
