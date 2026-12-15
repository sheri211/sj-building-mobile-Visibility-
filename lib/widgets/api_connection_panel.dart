import 'package:material_ui/material_ui.dart';
import '../services/sj_api_client.dart';

const bg = Color(0xFF0B0C0D);
const panel = Color(0xFF15191C);
const raised = Color(0xFF202529);
const line = Color(0xFF2B3135);
const muted = Color(0xFF9BA3A9);
const white = Color(0xFFE9EAEB);
const silver = Color(0xFFC5CBD0);

class ApiConnectionPanel extends StatefulWidget {
  const ApiConnectionPanel({super.key});
  @override
  State<ApiConnectionPanel> createState() => _ApiConnectionPanelState();
}

class _ApiConnectionPanelState extends State<ApiConnectionPanel> {
  final base = TextEditingController();
  final user = TextEditingController();
  final password = TextEditingController();
  final organization = TextEditingController();
  bool busy = false;
  bool connected = false;
  String status = 'برای اتصال، نشانی HTTPS سرور و اطلاعات حساب را وارد کنید.';
  String role = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final saved = await SjApiClient.instance.savedBaseUrl();
      final session = await SjApiClient.instance.session();
      if (!mounted) return;
      setState(() {
        if (saved != null) base.text = saved;
        if (session != null) {
          connected = true;
          organization.text = session.organizationId;
          role = session.role;
          status = 'اتصال قبلی ذخیره شده است؛ اعتبار توکن هنگام درخواست بعدی بررسی می‌شود.';
        }
      });
    } catch (_) {
      if (mounted) setState(() => status = 'ذخیره‌ساز امن دستگاه در دسترس نیست.');
    }
  }

  Future<void> _login() async {
    if (busy) return;
    setState(() { busy = true; status = 'در حال برقراری ارتباط امن...'; });
    try {
      await SjApiClient.instance.login(
        baseUrl: base.text,
        userName: user.text,
        password: password.text,
        organizationId: organization.text,
      );
      final session = await SjApiClient.instance.session();
      if (!mounted) return;
      setState(() {
        connected = true;
        role = session?.role ?? '';
        status = 'ورود موفق بود. توکن دسترسی به‌صورت امن روی دستگاه ذخیره شد.';
        password.clear();
      });
    } on SjApiException catch (e) {
      if (mounted) setState(() { connected = false; status = e.message; });
    } catch (_) {
      if (mounted) setState(() { connected = false; status = 'خطای غیرمنتظره در اتصال رخ داد.'; });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _logout() async {
    await SjApiClient.instance.logout();
    if (!mounted) return;
    setState(() {
      connected = false;
      role = '';
      status = 'از حساب کاربری خارج شدید.';
    });
  }

  @override
  void dispose() {
    base.dispose();
    user.dispose();
    password.dispose();
    organization.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.cloud_done_outlined, color: silver, size: 21),
        const SizedBox(width: 9),
        const Expanded(child: Text('اتصال امن به سرور SJ', style: TextStyle(color: white, fontSize: 14, fontWeight: FontWeight.w700))),
        if (connected) const Text('متصل', style: TextStyle(color: silver, fontSize: 10, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 8),
      const Text('آدرس سرور باید HTTPS باشد. اطلاعات ورود و توکن در حافظه امن اندروید نگهداری می‌شوند.', style: TextStyle(color: muted, fontSize: 10, height: 1.8)),
      const SizedBox(height: 14),
      _field(base, 'نشانی سرور', hint: 'https://api.example.com', keyboard: TextInputType.url),
      const SizedBox(height: 9),
      _field(organization, 'شناسه سازمان (Organization ID)', hint: 'UUID سازمان'),
      const SizedBox(height: 9),
      _field(user, 'نام کاربری یا ایمیل', hint: 'نام کاربری'),
      const SizedBox(height: 9),
      if (!connected) _field(password, 'رمز عبور', hint: 'رمز عبور حساب', obscure: true),
      const SizedBox(height: 12),
      if (connected)
        Row(children: [
          Expanded(child: Text('نقش فعال: $role', style: const TextStyle(color: silver, fontSize: 11))),
          OutlinedButton(onPressed: busy ? null : _logout, child: const Text('خروج امن')),
        ])
      else
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: busy ? null : _login,
          child: Text(busy ? 'در حال اتصال...' : 'ورود امن'),
        )),
      const SizedBox(height: 10),
      Text(status, style: const TextStyle(color: muted, fontSize: 10, height: 1.8)),
    ]),
  );

  Widget _field(TextEditingController controller, String label, {String? hint, bool obscure = false, TextInputType? keyboard}) => TextField(
    controller: controller,
    obscureText: obscure,
    keyboardType: keyboard,
    autocorrect: false,
    enableSuggestions: !obscure,
    style: const TextStyle(color: white, fontSize: 12),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: muted, fontSize: 11),
      hintStyle: const TextStyle(color: muted, fontSize: 10),
      filled: true,
      fillColor: raised,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: line)),
      enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: line)),
      focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: silver)),
    ),
  );
}
