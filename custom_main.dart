import 'package:flutter/material.dart';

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
                menuItem(context, 'القرآن الكريم', Icons.menu_book,
                    const QuranPage()),
                menuItem(context, 'الأذكار', Icons.spa,
                    const AdhkarPage()),
                menuItem(context, 'الأدعية', Icons.volunteer_activism,
                    const DuaPage()),
                menuItem(context, 'المسبحة', Icons.circle,
                    const TasbeehPage()),
                menuItem(context, 'مواقيت الصلاة', Icons.mosque,
                    const PrayerPage()),
                menuItem(context, 'صدقة جارية', Icons.favorite,
                    const CharityPage()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget menuItem(BuildContext context, String title, IconData icon,
      Widget page) {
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
                    color: cream, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class BasePage extends StatelessWidget {
  final String title;
  final Widget child;

  const BasePage({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: child,
    );
  }
}

class QuranPage extends StatelessWidget {
  const QuranPage({super.key});

  static const surahs = [
    'الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام',
    'الأعراف','الأنفال','التوبة','يونس','هود','يوسف','الرعد',
    'إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه',
    'الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء',
    'النمل','القصص','العنكبوت','الروم','لقمان','السجدة',
    'الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر',
    'غافر','فصلت','الشورى','الزخرف','الدخان','الجاثية',
    'الأحقاف','محمد','الفتح','الحجرات','ق','الذاريات',
    'الطور','النجم','القمر','الرحمن','الواقعة','الحديد',
    'المجادلة','الحشر','الممتحنة','الصف','الجمعة',
    'المنافقون','التغابن','الطلاق','التحريم','الملك',
    'القلم','الحاقة','المعارج','نوح','الجن','المزمل',
    'المدثر','القيامة','الإنسان','المرسلات','النبأ',
    'النازعات','عبس','التكوير','الانفطار','المطففين',
    'الانشقاق','البروج','الطارق','الأعلى','الغاشية',
    'الفجر','البلد','الشمس','الليل','الضحى','الشرح',
    'التين','العلق','القدر','البينة','الزلزلة','العاديات',
    'القارعة','التكاثر','العصر','الهمزة','الفيل','قريش',
    'الماعون','الكوثر','الكافرون','النصر','المسد',
    'الإخلاص','الفلق','الناس'
  ];

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'القرآن الكريم',
      child: ListView.builder(
        itemCount: surahs.length,
        itemBuilder: (context, index) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: green,
              child: Text('${index + 1}',
                  style: const TextStyle(color: gold)),
            ),
            title: Text('سورة ${surahs[index]}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: green)),
            trailing: const Icon(Icons.arrow_back_ios, color: gold),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('سيتم تجهيز المصحف لسورة ${surahs[index]}'),
                ),
              );
            },
          ),
        ),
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
                    color: green, fontSize: 65,
                    fontWeight: FontWeight.bold)),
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
