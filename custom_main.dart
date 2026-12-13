import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:html' as html;

void main() {
  runApp(const MuslimApp());
}

const green = Color(0xFF102F29);
const gold = Color(0xFFD5B779);
const cream = Color(0xFFFFF8E9);

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مُسلم',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        appBarTheme: const AppBarTheme(
          backgroundColor: green,
          foregroundColor: gold,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مُسلم',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(Icons.mosque, color: gold, size: 55),
                  SizedBox(height: 15),
                  Text(
                    '﴿ وَاذْكُرُوا اللَّهَ كَثِيرًا ﴾',
                    style: TextStyle(
                      color: gold,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'اجعل ذكر الله نور يومك',
                    style: TextStyle(color: cream),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                menuItem(context, 'القرآن الكريم',
                    Icons.menu_book, const QuranPage()),
                menuItem(context, 'الأذكار',
                    Icons.spa, const AdhkarPage()),
                menuItem(context, 'الأدعية',
                    Icons.volunteer_activism, const DuaPage()),
                menuItem(context, 'المسبحة',
                    Icons.circle, const TasbeehPage()),
                menuItem(context, 'مواقيت الصلاة',
                    Icons.mosque, const PrayerPage()),
                menuItem(context, 'صدقة جارية',
                    Icons.favorite, const CharityPage()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget menuItem(BuildContext context, String title,
      IconData icon, Widget page) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gold),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: gold, size: 35),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(
                    color: cream,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class BasePage extends StatelessWidget {
  final String title;
  final Widget child;

  const BasePage({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: child,
    );
  }
}

// القرآن الكريم من مصدر إلكتروني
class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  List surahs = [];
  bool loading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    loadSurahs();
  }

  Future<void> loadSurahs() async {
    try {
      final response = await html.HttpRequest.getString(
        'https://api.alquran.cloud/v1/surah',
      );
      final data = jsonDecode(response);
      if (data['code'] == 200) {
        setState(() {
          surahs = data['data'];
          loading = false;
        });
      } else {
        throw Exception('تعذر تحميل السور');
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = 'تعذر الاتصال بالمصدر. تأكد من الإنترنت وحاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'القرآن الكريم',
      child: loading
          ? const Center(
              child: CircularProgressIndicator(color: gold))
          : error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off,
                          color: green, size: 45),
                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(error,
                            textAlign: TextAlign.center),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            loading = true;
                            error = '';
                          });
                          loadSurahs();
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: surahs.length,
                  itemBuilder: (context, index) {
                    final surah = surahs[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: green,
                          child: Text('${surah['number']}',
                              style: const TextStyle(color: gold)),
                        ),
                        title: Text(
                          'سورة ${surah['name']}',
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: green,
                          ),
                        ),
                        subtitle: Text(
                          '${surah['numberOfAyahs']} آية',
                          textDirection: TextDirection.rtl,
                        ),
                        trailing: const Icon(
                          Icons.arrow_back_ios,
                          color: gold,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahReader(
                                number: surah['number'],
                                name: surah['name'],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

class SurahReader extends StatefulWidget {
  final int number;
  final String name;

  const SurahReader({
    super.key,
    required this.number,
    required this.name,
  });

  @override
  State<SurahReader> createState() => _SurahReaderState();
}

class _SurahReaderState extends State<SurahReader> {
  List verses = [];
  bool loading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    loadVerses();
  }

  Future<void> loadVerses() async {
    try {
      final response = await html.HttpRequest.getString(
        'https://api.alquran.cloud/v1/surah/${widget.number}/quran-uthmani',
      );
      final data = jsonDecode(response);

      if (data['code'] == 200) {
        setState(() {
          verses = data['data']['ayahs'];
          loading = false;
        });
      } else {
        throw Exception('تعذر تحميل الآيات');
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = 'تعذر تحميل السورة. حاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text('سورة ${widget.name}'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: gold))
          : error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(error),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            loading = true;
                            error = '';
                          });
                          loadVerses();
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: green,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: gold, width: 2),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: gold,
                              fontSize: 23,
                              height: 2,
                            ),
                          ),
                          const Divider(color: gold),
                          Text(
                            'سورة ${widget.name}',
                            style: const TextStyle(
                              color: cream,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFCF3),
                        border: Border.all(
                          color: gold,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        textDirection: TextDirection.rtl,
                        spacing: 5,
                        runSpacing: 12,
                        children: verses.map((ayah) {
                          return Text(
                            '${ayah['text']} ۞',
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontSize: 23,
                              height: 2.1,
                              color: green,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'تم تحميل نص السورة من المصدر الإلكتروني.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: green),
                    ),
                  ],
                ),
    );
  }
}

class AdhkarPage extends StatelessWidget {
  const AdhkarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'أذكار المسلم',
      child: ListView(
        padding: const EdgeInsets.all(15),
        children: const [
          DhikrCard(text: 'أصبحنا وأصبح الملك لله والحمد لله.'),
          DhikrCard(text: 'اللهم بك أصبحنا وبك أمسينا وبك نحيا وبك نموت وإليك النشور.'),
          DhikrCard(text: 'سبحان الله وبحمده، سبحان الله العظيم.'),
          DhikrCard(text: 'أستغفر الله العظيم وأتوب إليه.'),
          DhikrCard(text: 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.'),
        ],
      ),
    );
  }
}

class DuaPage extends StatelessWidget {
  const DuaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'الأدعية',
      child: ListView(
        padding: const EdgeInsets.all(15),
        children: const [
          DhikrCard(text: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ.'),
          DhikrCard(text: 'اللهم اغفر لي ولوالدي وللمؤمنين والمؤمنات.'),
          DhikrCard(text: 'اللهم إني أسألك العفو والعافية في الدنيا والآخرة.'),
          DhikrCard(text: 'اللهم اشرح صدري ويسر أمري.'),
        ],
      ),
    );
  }
}

class DhikrCard extends StatelessWidget {
  final String text;

  const DhikrCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: green,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: cream,
            fontSize: 19,
            height: 2,
          ),
        ),
      ),
    );
  }
}

class TasbeehPage extends StatefulWidget {
  const TasbeehPage({super.key});

  @override
  State<TasbeehPage> createState() => _TasbeehPageState();
}

class _TasbeehPageState extends State<TasbeehPage> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'المسبحة الإلكترونية',
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('سبحان الله وبحمده',
                style: TextStyle(color: green, fontSize: 24)),
            const SizedBox(height: 25),
            Text('$count',
                style: const TextStyle(
                  color: green,
                  fontSize: 65,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: gold,
                padding: const EdgeInsets.symmetric(
                    horizontal: 50, vertical: 20),
              ),
              onPressed: () => setState(() => count++),
              child: const Text('تسبيح'),
            ),
            TextButton(
              onPressed: () => setState(() => count = 0),
              child: const Text('تصفير العداد'),
            ),
          ],
        ),
      ),
    );
  }
}

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BasePage(
      title: 'الصلاة والقبلة',
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Text(
            'سيتم إضافة مواقيت الصلاة واتجاه القبلة في المرحلة التالية.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 21, color: green),
          ),
        ),
      ),
    );
  }
}

class CharityPage extends StatelessWidget {
  const CharityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'صدقة جارية',
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold),
            ),
            child: const Column(
              children: [
                Icon(Icons.favorite, color: gold, size: 50),
                SizedBox(height: 20),
                Text(
                  'صدقة جارية على روح',
                  style: TextStyle(color: gold, fontSize: 23),
                ),
                SizedBox(height: 15),
                Text(
                  'الحاج أحمد أبو عبده\n\n'
                  'الأستاذ عماد السلسيلي\n\n'
                  'الحاجة عز أحمد عبده\n\n'
                  'الحاجة حليمه حسن الكناني',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cream,
                    fontSize: 20,
                    height: 1.7,
                  ),
                ),
                Divider(color: gold, height: 35),
                Text(
                  'اللهم اغفر لهم وارحمهم، ونوّر قبورهم، '
                  'واجعلها روضة من رياض الجنة، '
                  'وارفع درجاتهم في المهديين.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: gold,
                    fontSize: 19,
                    height: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
