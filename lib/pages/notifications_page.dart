import 'package:material_ui/material_ui.dart';
import '../services/sj_api_client.dart';

const _panel = Color(0xFF15191C);
const _line = Color(0xFF2B3135);
const _muted = Color(0xFF9BA3A9);
const _white = Color(0xFFE9EAEB);
const _silver = Color(0xFFC5CBD0);

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await SjApiClient.instance.getJson('/api/v1/notifications');
      final raw = result is Map ? result['items'] : result;
      items = raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];
    } on SjApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'دریافت اعلان‌ها ناموفق بود.';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _markRead(String id) async {
    try {
      await SjApiClient.instance.postJson('/api/v1/notifications/$id/read', {});
      await _load();
    } on SjApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B0C0D),
    appBar: AppBar(
      backgroundColor: const Color(0xFF0B0C0D),
      title: const Text('مرکز اعلان‌ها', style: TextStyle(color: _white, fontSize: 15)),
      actions: [IconButton(onPressed: loading ? null : _load, icon: const Icon(Icons.refresh, color: _silver))],
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (loading) const LinearProgressIndicator(),
          if (error != null) Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: _line)),
            child: Text(error!, style: const TextStyle(color: _muted, fontSize: 12)),
          ),
          if (!loading && error == null && items.isEmpty)
            const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: Text('اعلان ثبت‌شده‌ای وجود ندارد.', style: TextStyle(color: _muted)))),
          for (final item in items) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: _line)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.notifications_none, color: _silver, size: 20),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item['title']?.toString() ?? 'اعلان', style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text(item['body']?.toString() ?? '', style: const TextStyle(color: _muted, fontSize: 11, height: 1.7)),
                  const SizedBox(height: 8),
                  if (item['readAt'] == null)
                    Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => _markRead(item['id'].toString()), child: const Text('علامت‌گذاری به‌عنوان خوانده‌شده'))),
                ])),
              ]),
            ),
          ],
        ],
      ),
    ),
  );
}
