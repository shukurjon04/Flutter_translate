import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:translator/translator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

void main() {
  runApp(const TranslatorApp());
}

class TranslatorApp extends StatelessWidget {
  const TranslatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ko\'p Tilga Tarjimon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const TranslatorHomePage(),
    );
  }
}

class TranslatorHomePage extends StatefulWidget {
  const TranslatorHomePage({Key? key}) : super(key: key);

  @override
  State<TranslatorHomePage> createState() => _TranslatorHomePageState();
}

class _TranslatorHomePageState extends State<TranslatorHomePage> {
  final TextEditingController _textController = TextEditingController();
  final translator = GoogleTranslator();
  final Map<String, String> _translations = {};
  bool _isLoading = false;
  String? _copiedLang;
  bool _hasInternet = true;
  StreamSubscription? _connectivitySubscription;

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'Inglizcha', 'flag': '🇬🇧'},
    {'code': 'ru', 'name': 'Ruscha', 'flag': '🇷🇺'},
    {'code': 'tr', 'name': 'Turkcha', 'flag': '🇹🇷'},
    {'code': 'ar', 'name': 'Arabcha', 'flag': '🇸🇦'},
    {'code': 'de', 'name': 'Nemischa', 'flag': '🇩🇪'},
    {'code': 'fr', 'name': 'Fransuzcha', 'flag': '🇫🇷'},
    {'code': 'es', 'name': 'Ispancha', 'flag': '🇪🇸'},
    {'code': 'it', 'name': 'Italyancha', 'flag': '🇮🇹'},
    {'code': 'ja', 'name': 'Yaponcha', 'flag': '🇯🇵'},
    {'code': 'ko', 'name': 'Koreyscha', 'flag': '🇰🇷'},
    {'code': 'zh-cn', 'name': 'Xitoycha', 'flag': '🇨🇳'},
    {'code': 'hi', 'name': 'Hindcha', 'flag': '🇮🇳'},
  ];

  @override
  void initState() {
    super.initState();
    _checkInternet();
  }

  Future<void> _checkInternet() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _hasInternet = connectivityResult != ConnectivityResult.none;
    });
  }

  Future<void> _translateText() async {
    if (_textController.text.trim().isEmpty) return;

    if (!_hasInternet) {
      _showNoInternetDialog();
      return;
    }

    setState(() {
      _isLoading = true;
      _translations.clear();
    });

    for (var lang in _languages) {
      try {
        final translation = await translator.translate(
          _textController.text,
          to: lang['code']!,
        ).timeout(const Duration(seconds: 10));

        if (mounted) {
          setState(() {
            _translations[lang['code']!] = translation.text;
          });
        }
      } catch (e) {
        print('Tarjima xatosi (${lang['name']}): $e');
        if (mounted) {
          setState(() {
            _translations[lang['code']!] = 'Tarjima xatosi: $e';
          });
        }
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showNoInternetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Internet mavjud emas'),
        content: const Text('Tarjima qilish uchun internetga ulanishingiz kerak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text, String langCode) {
    Clipboard.setData(ClipboardData(text: text));
    setState(() {
      _copiedLang = langCode;
    });

    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedLang = null;
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nusxalandi!'),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.translate, size: 28),
            SizedBox(width: 8),
            Text('Ko\'p Tilga Tarjimon'),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!_hasInternet)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.orange.shade800),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Internet ulanmagan! Tarjima qilish uchun internetga ulaning.',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _textController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Tarjima qilish uchun matnni kiriting...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.indigo,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _translateText,
                        icon: _isLoading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.translate),
                        label: Text(
                          _isLoading ? 'Tarjima qilinmoqda...' : 'Tarjima qilish',
                          style: const TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Tarjimalar tayyorlanmoqda...',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),

            if (_translations.isNotEmpty && !_isLoading)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _languages.length,
                itemBuilder: (context, index) {
                  final lang = _languages[index];
                  final translation = _translations[lang['code']];

                  if (translation == null) return const SizedBox.shrink();

                  return _buildTranslationCard(lang, translation);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTranslationCard(Map<String, String> lang, String translation) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  lang['flag']!,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    lang['name']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _copiedLang == lang['code']
                        ? Icons.check
                        : Icons.copy,
                    size: 20,
                    color: _copiedLang == lang['code']
                        ? Colors.green
                        : Colors.grey,
                  ),
                  onPressed: () => _copyToClipboard(translation, lang['code']!),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    translation,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}