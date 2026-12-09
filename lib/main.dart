import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

const ink = Color(0xFF153C35);
const gold = Color(0xFFC69B48);
const pdfAsset = 'assets/hafizi_quran.pdf';
const totalPages = 625;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HafiziQuranApp());
}

class HafiziQuranApp extends StatelessWidget {
  const HafiziQuranApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'হাফেজি কোরআন শরীফ',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: ink),
      scaffoldBackgroundColor: const Color(0xFFF6F4EE),
      appBarTheme: const AppBarTheme(backgroundColor: ink, foregroundColor: Colors.white, centerTitle: true),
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
  int lastPage = 16;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() { lastPage = p.getInt('last_page') ?? 16; loading = false; });
    });
  }

  Future<void> openReader(int page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderPage(initialPage: page)));
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => lastPage = p.getInt('last_page') ?? 16);
  }

  Future<void> askPage() async {
    final c = TextEditingController();
    final value = await showDialog<int>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('পৃষ্ঠা নম্বরে যান'),
      content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '১ থেকে ৬২৫')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
        FilledButton(onPressed: () { final n = int.tryParse(c.text); if (n != null && n >= 1 && n <= totalPages) Navigator.pop(ctx, n); }, child: const Text('যান')),
      ],
    ));
    if (value != null) openReader(value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: EdgeInsets.zero, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(24, 38, 24, 34),
        decoration: const BoxDecoration(color: ink, borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
        child: const Column(children: [
          Icon(Icons.menu_book_rounded, color: Color(0xFFE8D2A2), size: 66),
          SizedBox(height: 16),
          Text('হাফেজি কোরআন শরীফ', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('ইন্দো-পাক নকশা  •  অফলাইনে পড়ুন', style: TextStyle(color: Color(0xFFD9E5DF))),
        ]),
      ),
      Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('আপনার কোরআন পাঠ', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: ink)),
        const SizedBox(height: 14),
        actionCard(Icons.play_circle_fill, 'পড়া চালিয়ে যান', loading ? 'পৃষ্ঠা লোড হচ্ছে...' : 'শেষবার পড়েছিলেন: পৃষ্ঠা $lastPage', true, loading ? null : () => openReader(lastPage)),
        const SizedBox(height: 12),
        actionCard(Icons.menu_book, 'কোরআন খুলুন', 'প্রথম পৃষ্ঠা থেকে পড়া শুরু করুন', false, () => openReader(1)),
        const SizedBox(height: 12),
        actionCard(Icons.numbers, 'নির্দিষ্ট পৃষ্ঠায় যান', 'পৃষ্ঠা নম্বর লিখে সরাসরি খুলুন', false, askPage),
        const SizedBox(height: 22),
        const Text('মূল PDF-এর লেখা ও পৃষ্ঠার নকশা অপরিবর্তিত রাখা হয়েছে। PDF-এর ভেতরের পারা ও সূরার লিংকে চাপ দিয়ে সংশ্লিষ্ট স্থানে যেতে পারবেন।', style: TextStyle(color: Color(0xFF5D625E), height: 1.6)),
        const SizedBox(height: 16),
        const Center(child: Text('সম্পূর্ণ বই: ৬২৫ পৃষ্ঠা', style: TextStyle(color: Colors.grey))),
      ])),
    ])),
  );

  Widget actionCard(IconData icon, String title, String subtitle, bool primary, VoidCallback? tap) => Material(
    color: primary ? ink : Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(18), child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(children: [
        Icon(icon, color: primary ? gold : ink, size: 32),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: primary ? Colors.white : ink, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: primary ? Colors.white70 : Colors.black54, fontSize: 12)),
        ])),
        Icon(Icons.chevron_right, color: primary ? Colors.white70 : Colors.black45),
      ]),
    )),
  );
}

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.initialPage});
  final int initialPage;
  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final controller = PdfViewerController();
  int page = 1;
  int pages = totalPages;
  bool ready = false;

  @override
  void initState() { super.initState(); page = widget.initialPage.clamp(1, totalPages); }

  Future<void> savePage(int n) async => (await SharedPreferences.getInstance()).setInt('last_page', n);

  Future<void> bookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getInt('bookmark_page') == page) {
      await prefs.remove('bookmark_page');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('বুকমার্ক সরানো হয়েছে')));
    } else {
      await prefs.setInt('bookmark_page', page);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('পৃষ্ঠা $page বুকমার্ক করা হয়েছে')));
    }
  }

  Future<void> goBookmark() async {
    final n = (await SharedPreferences.getInstance()).getInt('bookmark_page');
    if (n == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('এখনো কোনো বুকমার্ক রাখা হয়নি')));
    } else { controller.jumpToPage(n); }
  }

  Future<void> askPage() async {
    final c = TextEditingController(text: page.toString());
    final n = await showDialog<int>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('পৃষ্ঠা নম্বরে যান'),
      content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '১ থেকে ৬২৫')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
        FilledButton(onPressed: () { final v = int.tryParse(c.text); if (v != null && v >= 1 && v <= totalPages) Navigator.pop(ctx, v); }, child: const Text('যান')),
      ],
    ));
    if (n != null) controller.jumpToPage(n);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('কোরআন শরীফ'), actions: [
      IconButton(tooltip: 'বুকমার্ক', onPressed: bookmark, icon: const Icon(Icons.bookmark_add_outlined)),
      IconButton(tooltip: 'বুকমার্কে যান', onPressed: goBookmark, icon: const Icon(Icons.bookmarks_outlined)),
      IconButton(tooltip: 'পৃষ্ঠা নির্বাচন', onPressed: askPage, icon: const Icon(Icons.find_in_page_outlined)),
    ]),
    body: Stack(children: [
      SfPdfViewer.asset(pdfAsset, controller: controller, pageLayoutMode: PdfPageLayoutMode.single, scrollDirection: PdfScrollDirection.horizontal, enableDocumentLinkAnnotation: true, enableHyperlinkNavigation: false,
        onDocumentLoaded: (d) { setState(() { pages = d.document.pages.count; ready = true; }); controller.jumpToPage(page); },
        onPageChanged: (d) { page = d.newPageNumber; savePage(page); if (mounted) setState(() {}); },
      ),
      if (!ready) const Center(child: CircularProgressIndicator(color: ink)),
      Positioned(left: 0, right: 0, bottom: 14, child: Center(child: DecoratedBox(
        decoration: BoxDecoration(color: ink.withValues(alpha: .94), borderRadius: BorderRadius.circular(30)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9), child: Text('পৃষ্ঠা $page / $pages', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
      ))),
    ]),
  );
}
