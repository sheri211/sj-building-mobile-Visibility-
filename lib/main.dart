import 'widgets/operations_panels.dart';
import 'pages/notifications_page.dart';
import 'widgets/api_connection_panel.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const SJBuildingApp());

const bg = Color(0xFF0B0C0D);
const panel = Color(0xFF15191C);
const raised = Color(0xFF202529);
const line = Color(0xFF2B3135);
const muted = Color(0xFF9BA3A9);
const white = Color(0xFFE9EAEB);
const silver = Color(0xFFC5CBD0);

class SJBuildingApp extends StatelessWidget {
  const SJBuildingApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SJ Building',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: silver, surface: panel),
    ),
    home: const Directionality(
      textDirection: TextDirection.rtl,
      child: MainShell(),
    ),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  static const pages = [DashboardPage(), ServicesPage(), AdvancedPage(), FinancePage(), AccountPage()];
  static const headings = ['نمای کلی', 'خدمات ساختمان', 'امکانات پیشرفته', 'امور مالی', 'حساب کاربری'];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 20,
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('SJ BUILDING', style: TextStyle(color: white, fontSize: 13, letterSpacing: 2.2, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(headings[index], style: const TextStyle(color: muted, fontSize: 12)),
      ]),
      actions: [
        IconButton(
          tooltip: 'اعلان‌ها',
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsPage())),
          icon: const Icon(Icons.notifications_none_rounded, color: white),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(top: false, child: IndexedStack(index: index, children: pages)),
    bottomNavigationBar: NavigationBar(
      height: 72,
      backgroundColor: const Color(0xFF111416),
      indicatorColor: const Color(0xFF30363A),
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'خانه'),
        NavigationDestination(icon: Icon(Icons.home_repair_service_outlined), selectedIcon: Icon(Icons.home_repair_service), label: 'خدمات'),
        NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'پیشرفته'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'مالی'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حساب من'),
      ],
    ),
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF292F33), Color(0xFF171B1E), Color(0xFF111416)]),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('مدیریت هوشمند ساختمان', style: TextStyle(color: white, fontSize: 18, fontWeight: FontWeight.w700))),
            tag('نسخه آزمایشی'),
          ]),
          const SizedBox(height: 10),
          const Text('همه امور ساختمان، شفاف و یکپارچه', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 24),
          const Row(children: [
            Icon(Icons.apartment, size: 18, color: silver),
            SizedBox(width: 8),
            Text('ساختمان نمونه', style: TextStyle(color: white, fontWeight: FontWeight.w600)),
            Spacer(),
            Icon(Icons.keyboard_arrow_down, color: muted),
          ]),
        ]),
      ),
      const SizedBox(height: 22),
      const Heading(title: 'وضعیت ساختمان', subtitle: 'اطلاعات نمونه برای پیش‌نمایش رابط کاربری'),
      const SizedBox(height: 12),
      const Row(children: [
        Expanded(child: Metric(icon: Icons.meeting_room_outlined, label: 'تعداد واحد', value: '—')),
        SizedBox(width: 10),
        Expanded(child: Metric(icon: Icons.people_outline, label: 'ساکنان', value: '—')),
      ]),
      const SizedBox(height: 10),
      const Row(children: [
        Expanded(child: Metric(icon: Icons.pending_actions, label: 'درخواست باز', value: '—')),
        SizedBox(width: 10),
        Expanded(child: Metric(icon: Icons.payments_outlined, label: 'مانده شارژ', value: '—')),
      ]),
      const SizedBox(height: 24),
      const Heading(title: 'دسترسی سریع', subtitle: 'بخش‌های اصلی سامانه'),
      const SizedBox(height: 12),
      const QuickGrid(),
      const SizedBox(height: 22),
      const Notice(),
    ],
  );
}

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context) {
    const data = [
      ServiceData(Icons.build_outlined, 'درخواست تعمیرات', 'ثبت و پیگیری خرابی‌ها'),
      ServiceData(Icons.cleaning_services_outlined, 'نظافت و خدمات', 'برنامه کارهای روزانه'),
      ServiceData(Icons.meeting_room_outlined, 'رزرو امکانات', 'سالن و فضاهای مشترک'),
      ServiceData(Icons.local_shipping_outlined, 'ورود مهمان', 'مدیریت مراجعه‌کنندگان'),
      ServiceData(Icons.description_outlined, 'اسناد ساختمان', 'قراردادها و صورت‌جلسات'),
      ServiceData(Icons.how_to_vote_outlined, 'رأی‌گیری', 'تصمیم‌های هیئت‌مدیره'),
    ];
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Heading(title: 'خدمات ساختمان', subtitle: 'ابزارهای اجرایی و ارتباطی'),
      const SizedBox(height: 16),
      for (final item in data) ...[ServiceTile(item: item), const SizedBox(height: 10)],
      const BuildingSetupPanel(),
      const MaintenanceRequestPanel(),
      const AssetRegistryPanel(),
    ]);
  }
}

class AdvancedPage extends StatelessWidget {
  const AdvancedPage({super.key});

  static const groups = <({String title, IconData icon, List<({String title, String detail, IconData icon})> items})>[
    (title: 'هوشمندسازی و انرژی', icon: Icons.sensors_outlined, items: [
      (title: 'مرکز تجهیزات IoT', detail: 'اتصال کنترل‌شده به سنسورهای نشت آب، دود، گاز، دما، رطوبت و تجهیزات هوشمند؛ همراه با وضعیت اتصال و تاریخچه هشدارها.', icon: Icons.hub_outlined),
      (title: 'پایش مصرف انرژی', detail: 'تحلیل مصرف برق، آب و گاز، مقایسه دوره‌ای، تشخیص الگوی غیرعادی و گزارش هزینه انرژی.', icon: Icons.bolt_outlined),
      (title: 'هشدارهای بحرانی', detail: 'قواعد هشدار برای نشت آب، دود، گاز و قطعی تجهیزات؛ با مسیر اطلاع‌رسانی و ثبت تأیید دریافت.', icon: Icons.warning_amber_outlined),
    ]),
    (title: 'مدیریت حرفه‌ای', icon: Icons.business_center_outlined, items: [
      (title: 'مدیریت چند ساختمان', detail: 'نمای یکپارچه شرکت مدیریت برای چند ساختمان، مقایسه عملکرد، بدهی، هزینه و وضعیت درخواست‌ها.', icon: Icons.apartment_outlined),
      (title: 'گردش‌کار و تأیید چندمرحله‌ای', detail: 'تعریف مراحل تأیید برای پرداخت‌ها، خریدها، قراردادها و عملیات حساس با ثبت کامل سوابق.', icon: Icons.rule_folder_outlined),
      (title: 'قرارداد و پیمانکاران', detail: 'پرونده پیمانکار، قرارداد، بیمه، ضمانت، زمان‌بندی و ارزیابی کیفیت خدمات.', icon: Icons.handshake_outlined),
      (title: 'مدیریت دارایی و تجهیزات', detail: 'شناسنامه آسانسور، پمپ، موتورخانه، ژنراتور، سیستم اعلام حریق و سایر دارایی‌ها؛ شامل عمر مفید و گارانتی.', icon: Icons.precision_manufacturing_outlined),
    ]),
    (title: 'امنیت و ارتباطات', icon: Icons.shield_outlined, items: [
      (title: 'کنترل تردد QR', detail: 'مجوز مهمان با QR زمان‌دار و یک‌بارمصرف، ثبت ورود و خروج و امکان لغو دسترسی.', icon: Icons.qr_code_2_outlined),
      (title: 'مدیریت بسته‌ها', detail: 'ثبت مرسوله، تصویر رسید، اطلاع به واحد و ثبت تحویل با تأیید گیرنده.', icon: Icons.inventory_2_outlined),
      (title: 'مرکز ارتباطات', detail: 'اطلاعیه هدفمند، پیام به واحد یا گروه، تیکت پشتیبانی و پیگیری پاسخ‌ها.', icon: Icons.forum_outlined),
      (title: 'اسناد و امضای دیجیتال', detail: 'بایگانی نسخه‌بندی‌شده قراردادها و صورت‌جلسات، سطح دسترسی و گردش تأیید اسناد.', icon: Icons.folder_shared_outlined),
    ]),
    (title: 'تحلیل و هوش مصنوعی', icon: Icons.insights_outlined, items: [
      (title: 'دستیار هوشمند مدیر', detail: 'پرسش و پاسخ روی داده‌های مجاز ساختمان، تهیه خلاصه مدیریتی و پیشنهاد اقدام؛ تصمیم مالی یا امنیتی بدون تأیید انسان انجام نمی‌شود.', icon: Icons.assistant_outlined),
      (title: 'تحلیل هزینه و بودجه', detail: 'تحلیل روند هزینه‌ها، هشدار انحراف از بودجه و برآورد سناریوهای مالی با نمایش مبنای محاسبه.', icon: Icons.query_stats_outlined),
      (title: 'استخراج فاکتور', detail: 'خواندن اطلاعات فاکتور و پیشنهاد دسته‌بندی هزینه؛ ثبت نهایی فقط پس از بازبینی کاربر.', icon: Icons.document_scanner_outlined),
      (title: 'نگهداری پیش‌بینانه', detail: 'تحلیل سوابق خرابی و ساعات کارکرد برای پیشنهاد زمان سرویس؛ پیش‌بینی قطعی بدون داده کافی نمایش داده نمی‌شود.', icon: Icons.build_circle_outlined),
    ]),
    (title: 'مدیریت محصول SJ', icon: Icons.admin_panel_settings_outlined, items: [
      (title: 'پنل مدیر ارشد SJ', detail: 'مدیریت مشتریان سازمانی، ساختمان‌ها، پلن‌ها، تمدید، صورتحساب اشتراک، تیکت‌ها و رخدادهای عملیاتی با دسترسی تفکیک‌شده.', icon: Icons.dashboard_customize_outlined),
      (title: 'گزارش و خروجی حرفه‌ای', detail: 'گزارش‌های مالی و عملیاتی با فیلتر، خروجی Excel و PDF و ثبت تاریخچه دریافت.', icon: Icons.file_download_outlined),
      (title: 'حالت آفلاین و همگام‌سازی', detail: 'مشاهده داده‌های مجاز و ثبت پیش‌نویس آفلاین؛ همگام‌سازی امن با شناسه یکتا و حل تعارض. پرداخت آفلاین نهایی نمی‌شود.', icon: Icons.sync_outlined),
    ]),
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
    children: [
      const Heading(title: 'امکانات پیشرفته SJ', subtitle: 'قابلیت‌های حرفه‌ای برای ساختمان‌ها و شرکت‌های مدیریت'),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, color: silver, size: 20),
          SizedBox(width: 10),
          Expanded(child: Text('این صفحه کاتالوگ امکانات محصول است. گزینه‌های نمایش‌داده‌شده تا زمان اتصال سرویس، سخت‌افزار و آزمون مربوطه فعال عملیاتی محسوب نمی‌شوند.', style: TextStyle(color: muted, fontSize: 11, height: 1.8))),
        ]),
      ),
      const SizedBox(height: 18),
      const SmartDevicePanel(),
      const CompanyPortfolioPanel(),
      const SizedBox(height: 18),
      for (final group in groups) ...[
        Row(children: [
          Icon(group.icon, color: silver, size: 19),
          const SizedBox(width: 8),
          Text(group.title, style: const TextStyle(color: white, fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        for (final item in group.items) ...[
          Material(
            color: panel,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () => info(context, item.title, '${item.detail}\n\nوضعیت: در نقشه توسعه؛ هنوز به سرویس عملیاتی متصل نیست.'),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: line)),
                child: Row(children: [
                  Container(width: 38, height: 38, decoration: BoxDecoration(color: raised, borderRadius: BorderRadius.circular(11)), child: Icon(item.icon, color: silver, size: 19)),
                  const SizedBox(width: 11),
                  Expanded(child: Text(item.title, style: const TextStyle(color: white, fontSize: 12, fontWeight: FontWeight.w600))),
                  tag('در نقشه توسعه'),
                  const SizedBox(width: 5),
                  const Icon(Icons.chevron_left, color: muted, size: 18),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
      ],
    ],
  );
}

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: const [
    Heading(title: 'امور مالی', subtitle: 'مدیریت شفاف هزینه‌ها و درآمدها'),
    SizedBox(height: 18),
    EmptyCard(icon: Icons.account_balance_wallet_outlined, title: 'دفتر مالی ساختمان', body: 'شارژهای صادرشده و مانده واحدها از دفتر مالی سرور خوانده می‌شوند. در این نسخه درگاه پرداخت آنلاین هنوز متصل نیست.'),
    SizedBox(height: 12),
    FinanceOperationsPanel(),
  ]);
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: const [
    Heading(title: 'حساب کاربری', subtitle: 'هویت، دسترسی و اتصال به سامانه'),
    SizedBox(height: 18),
    ApiConnectionPanel(),
    SizedBox(height: 14),
    EmptyCard(icon: Icons.language, title: 'زبان و تنظیمات', body: 'زبان فارسی، انگلیسی و آلمانی در نقشه توسعه محصول قرار دارند.'),
    SizedBox(height: 12),
    EmptyCard(icon: Icons.support_agent, title: 'پشتیبانی SJ', body: 'مرکز پشتیبانی و ثبت تیکت پس از اتصال سرویس پشتیبانی فعال می‌شود.'),
  ]);
}

class QuickGrid extends StatelessWidget {
  const QuickGrid({super.key});
  @override
  Widget build(BuildContext context) {
    const items = [
      ServiceData(Icons.build_circle_outlined, 'تعمیرات', 'درخواست جدید'),
      ServiceData(Icons.receipt_long_outlined, 'صورتحساب', 'امور مالی'),
      ServiceData(Icons.calendar_month_outlined, 'رزرو', 'امکانات مشترک'),
      ServiceData(Icons.description_outlined, 'اسناد', 'مدارک ساختمان'),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.9),
      itemBuilder: (context, i) => ServiceTile(item: items[i], compact: true),
    );
  }
}

class Metric extends StatelessWidget {
  const Metric({super.key, required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: muted, size: 19),
      const SizedBox(height: 13),
      Text(value, style: const TextStyle(color: white, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(color: muted, fontSize: 11)),
    ]),
  );
}

class Heading extends StatelessWidget {
  const Heading({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: white, fontSize: 16, fontWeight: FontWeight.w700)),
    const SizedBox(height: 5),
    Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
  ]);
}

class ServiceData {
  const ServiceData(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title;
  final String subtitle;
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({super.key, required this.item, this.compact = false});
  final ServiceData item;
  final bool compact;
  @override
  Widget build(BuildContext context) => Material(
    color: panel,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => info(context, item.title, 'این بخش در نسخه آزمایشی هنوز به سرویس عملیاتی متصل نیست.'),
      child: Container(
        padding: EdgeInsets.all(compact ? 12 : 15),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
        child: Row(children: [
          Container(
            width: compact ? 34 : 42,
            height: compact ? 34 : 42,
            decoration: BoxDecoration(color: raised, borderRadius: BorderRadius.circular(12)),
            child: Icon(item.icon, color: silver, size: compact ? 18 : 21),
          ),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: white, fontSize: compact ? 11 : 13, fontWeight: FontWeight.w600)),
            if (!compact) ...[
              const SizedBox(height: 4),
              Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 10)),
            ],
          ])),
          if (!compact) const Icon(Icons.chevron_left, color: muted, size: 19),
        ]),
      ),
    ),
  );
}

class EmptyCard extends StatelessWidget {
  const EmptyCard({super.key, required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: silver, size: 23),
      const SizedBox(height: 13),
      Text(title, style: const TextStyle(color: white, fontWeight: FontWeight.w700, fontSize: 14)),
      const SizedBox(height: 7),
      Text(body, style: const TextStyle(color: muted, height: 1.9, fontSize: 11)),
    ]),
  );
}

class Notice extends StatelessWidget {
  const Notice({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: line)),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline, color: silver, size: 20),
      SizedBox(width: 12),
      Expanded(child: Text('این نسخه پوسته اولیه اپلیکیشن است. اطلاعات واقعی ساختمان، پرداخت‌ها و درخواست‌ها پس از راه‌اندازی امن سرویس و اتصال حساب کاربری نمایش داده می‌شوند.', style: TextStyle(color: muted, fontSize: 11, height: 1.9))),
    ]),
  );
}

Widget tag(String text) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
  decoration: BoxDecoration(color: const Color(0xFF353C41), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFF596168))),
  child: Text(text, style: const TextStyle(color: white, fontSize: 9, fontWeight: FontWeight.w600)),
);

void info(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: raised,
      title: Text(title, style: const TextStyle(color: white, fontSize: 16)),
      content: Text(message, style: const TextStyle(color: muted, height: 1.8, fontSize: 12)),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('متوجه شدم', style: TextStyle(color: white)))],
    ),
  );
}
