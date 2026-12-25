import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const ApiLibraryApp());

class ApiEntry {
  final String name;
  final String url;
  final String description;
  final String category;
  const ApiEntry(this.name, this.url, this.description, this.category);
}

const apiEntries = <ApiEntry>[
  ApiEntry('ScrapingBee', 'https://app.scrapingbee.com/api/v1', 'جمع بيانات صفحات الويب عبر واجهة مُدارة مع إمكانات التعامل مع بعض أنظمة منع الروبوتات.', 'جمع البيانات وWeb Scraping'),
  ApiEntry('ScraperAPI', 'https://www.scraperapi.com', 'واجهة لخدمات استخراج بيانات الويب وإدارة طلبات الجمع على نطاق واسع.', 'جمع البيانات وWeb Scraping'),
  ApiEntry('ZenRows', 'https://www.zenrows.com', 'خدمة لاستخراج بيانات الويب والتعامل مع تحديات الوصول مثل حجب عناوين IP وCAPTCHA وفق شروط المواقع.', 'جمع البيانات وWeb Scraping'),
  ApiEntry('Vulners', 'https://vulners.com', 'البحث في معلومات الثغرات الأمنية والتنبيهات والتقارير المرتبطة بها.', 'فحص الثغرات والأمن'),
  ApiEntry('Shodan API', 'https://developer.shodan.io', 'البحث عن الأجهزة والخدمات المكشوفة على الإنترنت لأغراض الجرد الأمني والتقييم المصرح به.', 'فحص الثغرات والأمن'),
  ApiEntry('Censys', 'https://censys.io', 'استكشاف الأصول والخدمات المتاحة عبر الإنترنت وتحليل سطح التعرض الأمني.', 'فحص الثغرات والأمن'),
  ApiEntry('NVD', 'https://nvd.nist.gov', 'قاعدة بيانات NIST الوطنية للثغرات الأمنية، وتتضمن معرفات CVE وبياناتها المرجعية.', 'فحص الثغرات والأمن'),
  ApiEntry('WHOIS XML API', 'https://whoisxmlapi.com', 'الاستعلام عن بيانات تسجيل النطاقات ومعلومات WHOIS.', 'معلومات النطاقات وعناوين IP'),
  ApiEntry('IPinfo', 'https://ipinfo.io', 'الحصول على معلومات الشبكة ومزود الخدمة وبيانات تقريبية عن عنوان IP.', 'معلومات النطاقات وعناوين IP'),
  ApiEntry('SecurityTrails', 'https://securitytrails.com', 'استكشاف سجلات DNS وبيانات النطاقات والبنية المرتبطة بها.', 'معلومات النطاقات وعناوين IP'),
  ApiEntry('OpenAI API', 'https://platform.openai.com', 'دمج نماذج الذكاء الاصطناعي لتحليل النصوص وتلخيص البيانات والمساعدة في البرمجة.', 'الذكاء الاصطناعي وتعلم الآلة'),
  ApiEntry('Hugging Face', 'https://huggingface.co/docs/api-inference', 'الوصول إلى نماذج تعلم الآلة والاستدلال، ومنها نماذج معالجة اللغة الطبيعية.', 'الذكاء الاصطناعي وتعلم الآلة'),
  ApiEntry('AWS EC2 API', 'https://aws.amazon.com/ec2/', 'إدارة موارد الحوسبة السحابية مثل المثيلات والخوادم الافتراضية عبر خدمات AWS.', 'السحابة والبنية التحتية'),
  ApiEntry('Docker Hub API', 'https://docs.docker.com/docker-hub/api/latest/', 'التعامل مع مستودعات وصور الحاويات وإدارة موارد Docker Hub.', 'السحابة والبنية التحتية'),
];

const categoryIcons = <String, IconData>{
  'جمع البيانات وWeb Scraping': Icons.travel_explore,
  'فحص الثغرات والأمن': Icons.shield_outlined,
  'معلومات النطاقات وعناوين IP': Icons.language,
  'الذكاء الاصطناعي وتعلم الآلة': Icons.auto_awesome,
  'السحابة والبنية التحتية': Icons.cloud_outlined,
};

class ApiLibraryApp extends StatelessWidget {
  const ApiLibraryApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'مكتبة APIs',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0A1020),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF35D0A0),
            brightness: Brightness.dark,
            surface: const Color(0xFF111B2E),
          ),
          fontFamily: 'Roboto',
          cardTheme: CardThemeData(
            color: const Color(0xFF111B2E),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final searchController = TextEditingController();
  Set<String> favorites = {};
  String selectedCategory = 'الكل';
  bool favoritesOnly = false;
  bool loading = true;

  List<String> get categories => ['الكل', ...categoryIcons.keys];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      favorites = (prefs.getStringList('favorites') ?? []).toSet();
      loading = false;
    });
  }

  Future<void> _toggleFavorite(ApiEntry api) async {
    setState(() {
      if (!favorites.add(api.name)) favorites.remove(api.name);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites.toList());
  }

  List<ApiEntry> get visibleEntries {
    final query = searchController.text.trim().toLowerCase();
    return apiEntries.where((api) {
      final matchesCategory = selectedCategory == 'الكل' || api.category == selectedCategory;
      final matchesFavorite = !favoritesOnly || favorites.contains(api.name);
      final matchesSearch = query.isEmpty ||
          api.name.toLowerCase().contains(query) ||
          api.description.toLowerCase().contains(query) ||
          api.category.toLowerCase().contains(query) ||
          api.url.toLowerCase().contains(query);
      return matchesCategory && matchesFavorite && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = visibleEntries;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header()),
              SliverToBoxAdapter(child: _searchBox()),
              SliverToBoxAdapter(child: _categorySelector()),
              SliverToBoxAdapter(child: _resultsHeader(entries.length)),
              if (loading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (entries.isEmpty)
                SliverFillRemaining(hasScrollBody: false, child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                  sliver: SliverList.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 11),
                    itemBuilder: (context, index) => _apiCard(entries[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF35D0A0), Color(0xFF168CBB)]),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.terminal, color: Color(0xFF06121A), size: 28),
            ),
            const SizedBox(width: 13),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مكتبة APIs', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
              SizedBox(height: 3),
              Text('مرجعك للأمن السيبراني والتطوير', style: TextStyle(color: Color(0xFF9BAAC1), fontSize: 12)),
            ])),
            IconButton.filledTonal(
              tooltip: favoritesOnly ? 'عرض كل الواجهات' : 'المفضلة فقط',
              onPressed: () => setState(() => favoritesOnly = !favoritesOnly),
              icon: Icon(favoritesOnly ? Icons.favorite : Icons.favorite_border, color: const Color(0xFFFF7892)),
            ),
          ]),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF173A42), Color(0xFF14233A)]),
              border: Border.all(color: const Color(0xFF2A665F).withValues(alpha: .5)),
            ),
            child: Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('اكتشف الأدوات المناسبة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('تصفح مجموعة من أشهر واجهات API المصنفة حسب الاستخدام.', style: TextStyle(color: Color(0xFFB5C8D0), height: 1.5, fontSize: 12)),
              ])),
              const SizedBox(width: 10),
              const Icon(Icons.hub_outlined, size: 43, color: Color(0xFF56DDB3)),
            ]),
          ),
          const SizedBox(height: 15),
          Row(children: [
            _stat('${apiEntries.length}', 'واجهة API'),
            const SizedBox(width: 9),
            _stat('${categoryIcons.length}', 'تصنيفات'),
            const SizedBox(width: 9),
            _stat('${favorites.length}', 'مفضلة'),
          ]),
        ]),
      );

  Widget _stat(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(color: const Color(0xFF111B2E), borderRadius: BorderRadius.circular(13)),
          child: Column(children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF54DDB1))),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF9BAAC1))),
          ]),
        ),
      );

  Widget _searchBox() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(
            hintText: 'ابحث عن API أو وظيفة أو رابط...',
            hintStyle: const TextStyle(color: Color(0xFF7888A1), fontSize: 13),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF54DDB1)),
            suffixIcon: searchController.text.isEmpty ? null : IconButton(
              onPressed: () { searchController.clear(); setState(() {}); },
              icon: const Icon(Icons.close),
            ),
            filled: true,
            fillColor: const Color(0xFF111B2E),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      );

  Widget _categorySelector() => SizedBox(
        height: 56,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final selected = category == selectedCategory;
            return ChoiceChip(
              label: Text(category, style: TextStyle(fontSize: 11, color: selected ? const Color(0xFF071A18) : const Color(0xFFC2CDDC), fontWeight: FontWeight.w600)),
              selected: selected,
              onSelected: (_) => setState(() => selectedCategory = category),
              selectedColor: const Color(0xFF54DDB1),
              backgroundColor: const Color(0xFF111B2E),
              side: BorderSide.none,
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 9),
            );
          },
        ),
      );

  Widget _resultsHeader(int count) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: Row(children: [
          const Text('قائمة الواجهات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Spacer(),
          Text('$count نتيجة', style: const TextStyle(color: Color(0xFF8FA0B8), fontSize: 12)),
        ]),
      );

  Widget _apiCard(ApiEntry api) {
    final favorite = favorites.contains(api.name);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 39, height: 39,
              decoration: BoxDecoration(color: const Color(0xFF1B3542), borderRadius: BorderRadius.circular(12)),
              child: Icon(categoryIcons[api.category] ?? Icons.api, color: const Color(0xFF54DDB1), size: 21),
            ),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(api.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              Text(api.category, style: const TextStyle(color: Color(0xFF54DDB1), fontSize: 10)),
            ])),
            IconButton(
              tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
              onPressed: () => _toggleFavorite(api),
              icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: favorite ? const Color(0xFFFF7892) : const Color(0xFF8191A8)),
            ),
          ]),
          const SizedBox(height: 12),
          Text(api.description, style: const TextStyle(color: Color(0xFFB2BED0), height: 1.55, fontSize: 12)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(color: const Color(0xFF0A1220), borderRadius: BorderRadius.circular(9)),
            child: Row(children: [
              const Icon(Icons.link, size: 15, color: Color(0xFF54DDB1)),
              const SizedBox(width: 7),
              Expanded(child: Text(api.url, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF9DB0C7)))),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'نسخ الرابط',
                onPressed: () => _copyUrl(api.url),
                icon: const Icon(Icons.copy, size: 16, color: Color(0xFF9DB0C7)),
              ),
            ]),
          ),
          const SizedBox(height: 11),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openUrl(api.url),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('زيارة الموقع الرسمي'),
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1C806C), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 11)),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _copyUrl(String url) async {
    // Clipboard access uses Flutter's built-in clipboard service.
    await ClipboardService.copy(url);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ الرابط')));
  }

  Future<void> _openUrl(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرابط غير صالح.')));
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر فتح الرابط. تحقق من وجود متصفح على الجهاز.')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدث خطأ أثناء فتح الرابط.')));
    }
  }

  Widget _emptyState() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.search_off, size: 48, color: Color(0xFF71839D)),
            const SizedBox(height: 12),
            const Text('لا توجد نتائج', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('جرّب تغيير كلمة البحث أو التصنيف.', style: TextStyle(color: Color(0xFF8FA0B8), fontSize: 12)),
            const SizedBox(height: 12),
            TextButton(onPressed: () => setState(() { searchController.clear(); selectedCategory = 'الكل'; favoritesOnly = false; }), child: const Text('إعادة ضبط البحث')),
          ]),
        ),
      );
}

class ClipboardService {
  static Future<void> copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
  }
}
