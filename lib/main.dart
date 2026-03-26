import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(SafePathApp());
}

class SafePathApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late stt.SpeechToText _speech;
  late FlutterTts tts;

  bool _isListening = false;
  bool _mapOpened = false;

  String _text = "Tap to Speak";

  @override
  void initState() {
    super.initState();

    _speech = stt.SpeechToText();
    tts = FlutterTts();

    tts.setLanguage("en-US");
    tts.setSpeechRate(0.5);
    tts.setVolume(1.0);
    tts.setPitch(1.0);
  }

  // 🔊 Speak function
  void speak(String text) async {
    await tts.speak(text);
  }

  // 🎤 Listen function
  void listen() async {
    _mapOpened = false; // reset

    if (!_isListening) {
      bool available = await _speech.initialize();

      if (available) {
        setState(() => _isListening = true);

        _speech.listen(
          onResult: (val) {
            setState(() {
              _text = val.recognizedWords;

              if (!_mapOpened && _text.isNotEmpty) {
                _mapOpened = true;

                _speech.stop();

                String cleanText =
                    _text.replaceAll("go to", "").trim();

                openMap(cleanText);
              }
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  // 🗺️ Open Google Maps
  void openMap(String destination) async {
    speak("Navigation started to $destination");

    await Future.delayed(Duration(seconds: 2));

    final url =
        "https://www.google.com/maps/dir/?api=1&destination=$destination";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Text(
              "SafePath",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 40),

            GestureDetector(
              onTap: listen,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue,
                child: Icon(Icons.mic, size: 40, color: Colors.white),
              ),
            ),

            SizedBox(height: 20),

            Text(
              _text,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}