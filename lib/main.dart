import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const QuranApp());
}

class QuranApp extends StatefulWidget {
  const QuranApp({super.key});

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    loadTheme();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDark') ?? false;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = _themeMode == ThemeMode.light;
    await prefs.setBool('isDark', isDark);
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.green.shade50,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        fontFamily: 'KFGQPC Uthmanic Script HAFS',
      ),
      darkTheme: ThemeData.dark().copyWith(
        appBarTheme: const AppBarTheme(backgroundColor: Colors.black87),
      ),
      // الغلاف دائمًا فاتح
      home: const CoverPage(),
    );
  }
}

/// ---------------- Cover Page ----------------
class CoverPage extends StatelessWidget {
  const CoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade100,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.menu_book, size: 100, color: Colors.green),
              const SizedBox(height: 30),
              const Text(
                "صدقة جارية علي روح المغفور له بإذن الله تعالي",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const SizedBox(height: 10),
              const Text(
                "محمد محمود عطية الشافعي",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Text(
                "نسألكم الفاتحة والدعاء له بالرحمة والمغفرة\nوأن يسكنه الله فسيح جناته",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black, fontSize: 20),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SurahListPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
                label: const Text("الدخول إلى القرآن الكريم", style: TextStyle(color: Colors.white, fontSize: 18)),
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------------- Surah List Page ----------------
class SurahListPage extends StatefulWidget {
  const SurahListPage({super.key});

  @override
  State<SurahListPage> createState() => _SurahListPageState();
}

class _SurahListPageState extends State<SurahListPage> {
  List<dynamic> surahs = [];
  String? lastSurah;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadQuran();
    loadLastSurah();
  }

  Future<void> loadQuran() async {
    try {
      String data = await rootBundle.loadString("assets/Quran.json");
      final jsonResult = json.decode(data);
      setState(() {
        surahs = jsonResult;
      });
    } catch (e) {
      debugPrint("Error loading quran.json: $e");
    }
  }

  Future<void> loadLastSurah() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lastSurah = prefs.getString("lastSurah");
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredSurahs = surahs.where((s) =>
    s['name'].toString().contains(searchQuery) ||
        s['name_translation'].toString().toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("القرآن الكريم"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث عن سورة...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (query) {
                setState(() {
                  searchQuery = query;
                });
              },
            ),
          ),
          Expanded(
            child: filteredSurahs.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              itemCount: filteredSurahs.length,
              itemBuilder: (context, index) {
                final surah = filteredSurahs[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade200,
                      child: Text("${index + 1}"),
                    ),
                    title: Text(surah["name"] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    subtitle: Text(surah["name_translation"] ?? ''),
                    trailing: Icon(
                      (surah['type'] ?? '') == 'مكية'
                          ? FlutterIslamicIcons.solidKaaba
                          : Icons.mosque,
                      color: Colors.black,
                    ),
                    onTap: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString("lastSurah", surah["name"] ?? '');
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => SurahPage(surahIndex: index, allSurahs: filteredSurahs),
                      ));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- Surah Page ----------------
class SurahPage extends StatefulWidget {
  final int surahIndex;
  final List<dynamic> allSurahs;

  const SurahPage({super.key, required this.surahIndex, required this.allSurahs});

  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  late PageController _pageController;
  double fontSize = 28;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.surahIndex);
  }

  String arabicNumber(dynamic number) {
    const arabicDigits = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    return number.toString().split('').map((e) => arabicDigits[int.parse(e)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical, // 👈 السحب للأعلى والأسفل
      itemCount: widget.allSurahs.length,
      itemBuilder: (context, index) {
        final surah = widget.allSurahs[index];
        final List<dynamic> verses = (surah['array'] as List<dynamic>?) ?? [];

        return Scaffold(
          appBar: AppBar(
            title: Text(surah['name'] ?? ''),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Slider(
                value: fontSize,
                min: 20,
                max: 40,
                divisions: 5,
                label: '${fontSize.toInt()}',
                onChanged: (value) {
                  setState(() {
                    fontSize = value;
                  });
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: RichText(
                      textAlign: TextAlign.justify,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: fontSize,
                          height: 2,
                          color: Colors.black,
                          fontFamily: 'KFGQPC Uthmanic Script HAFS',
                        ),
                        children: [
                          if (surah['name'] != "التوبة") const TextSpan(
                            text: "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\n\n",
                            style: TextStyle(
                              fontSize: 28,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          for (var verse in verses) ...[
                            TextSpan(text: verse['ar']),
                            TextSpan(
                              text: '\uFD3F${arabicNumber(verse['id'])}\uFD3E ',
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
