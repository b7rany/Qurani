import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/backup/qurani_backup_service.dart';

class DataTransferScreen extends StatefulWidget {
  const DataTransferScreen({super.key});

  @override
  State<DataTransferScreen> createState() => _DataTransferScreenState();
}

class _DataTransferScreenState extends State<DataTransferScreen> {
  final _backup = const QuraniBackupService();
  bool _busy = false;
  String? _message;

  Future<void> _export() async {
    setState(() { _busy = true; _message = null; });
    try {
      final file = await _backup.exportToFile();
      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        text: 'نسخة احتياطية من بيانات قرآني',
      );
      if (mounted) setState(() => _message = 'تم إنشاء ملف النسخة الاحتياطية.');
    } catch (error) {
      if (mounted) setState(() => _message = 'تعذر إنشاء النسخة الاحتياطية: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('استعادة البيانات'),
        content: const Text('ستُستبدل بيانات قرآني الشخصية الحالية بالبيانات الموجودة في الملف. يُفضّل تصدير نسخة حالية أولاً.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('اختيار ملف')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() { _busy = true; _message = null; });
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: false,
      );
      final path = picked?.files.single.path;
      if (path == null) {
        if (mounted) setState(() => _message = 'لم يتم اختيار ملف.');
        return;
      }
      final count = await _backup.restoreFromFile(path);
      if (mounted) {
        setState(() => _message = 'تمت استعادة $count من عناصر البيانات. أغلق التطبيق وافتحه مجدداً لتحديث البيانات المعروضة.');
      }
    } catch (error) {
      if (mounted) setState(() => _message = 'لم تتم الاستعادة؛ بقيت بياناتك الحالية كما هي. التفاصيل: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نقل البيانات'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'احفظ بياناتك الشخصية في ملف يمكنك نقله إلى جهاز آخر، أو استعدها لاحقاً. لا يشمل الملف نص القرآن أو صفحات المصحف التي يمكن تنزيلها مجدداً.',
            style: TextStyle(height: 1.7),
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: const Text('تصدير نسخة احتياطية'),
              subtitle: const Text('إنشاء ملف JSON ومشاركته أو حفظه في مكان آمن'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: _busy ? null : _export,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: const Text('استعادة نسخة احتياطية'),
              subtitle: const Text('اختيار ملف JSON والتحقق من سلامته قبل الاستعادة'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: _busy ? null : _import,
            ),
          ),
          if (_busy) const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_message!, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            ),
        ],
      ),
    );
  }
}
