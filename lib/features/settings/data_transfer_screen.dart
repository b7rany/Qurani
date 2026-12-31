import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/qurani_data_transfer.dart';

class DataTransferScreen extends StatefulWidget {
  const DataTransferScreen({super.key});

  @override
  State<DataTransferScreen> createState() => _DataTransferScreenState();
}

class _DataTransferScreenState extends State<DataTransferScreen> {
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final json = await QuraniDataTransfer.exportJson();
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
      final file = File('${directory.path}/qurani-backup-$timestamp.json');
      await file.writeAsString(json, flush: true);
      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        text: 'نسخة احتياطية من بياناتي الشخصية في تطبيق قرآني.',
      );
    } catch (error) {
      _message('تعذر إنشاء النسخة الاحتياطية: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('استعادة نسخة احتياطية'),
        content: const Text(
          'ستُستبدل بياناتك الشخصية الحالية بمحتويات النسخة المختارة. '
          'أنشئ نسخة من بياناتك الحالية أولاً إذا أردت الاحتفاظ بها.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final bytes = picked.files.single.bytes;
      if (bytes == null) throw const FormatException('تعذرت قراءة الملف المحدد.');
      final count = await QuraniDataTransfer.importJson(
        utf8.decode(bytes),
      );
      _message('تمت استعادة البيانات بنجاح. عدد السجلات: $count');
    } catch (error) {
      _message('تعذرت استعادة النسخة الاحتياطية: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تصدير واستعادة البيانات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.backup_outlined, size: 34),
                  const SizedBox(height: 12),
                  Text('إنشاء نسخة احتياطية',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text(
                    'يُنشئ التطبيق ملف JSON يمكنك حفظه أو إرساله إلى جهاز آخر. '
                    'يشمل موضع القراءة والعلامات والمفضلة وقوائمها ومجموعات الآيات '
                    'وتقدم الحفظ والإحصاءات الشخصية.',
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _busy ? null : _export,
                    icon: const Icon(Icons.ios_share_rounded),
                    label: const Text('تصدير بياناتي'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.restore_rounded, size: 34),
                  const SizedBox(height: 12),
                  Text('استعادة نسخة احتياطية',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text(
                    'اختر ملف JSON سبق تصديره من قرآني. تُفحص صيغته ومحتوياته '
                    'قبل الاستعادة، وتتم العملية كوحدة واحدة حتى لا تُترك البيانات '
                    'في حالة جزئية عند حدوث خطأ.',
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _import,
                    icon: const Icon(Icons.file_open_outlined),
                    label: const Text('اختيار ملف للاستعادة'),
                  ),
                ],
              ),
            ),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 16),
          const Text(
            'لا تتضمن النسخة نص القرآن أو ملفات المصحف أو ملفات التلاوات '
            'أو مكتبات التفسير التي يمكن تنزيلها مجدداً.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
