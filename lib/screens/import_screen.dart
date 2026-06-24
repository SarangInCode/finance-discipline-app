import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/app_state.dart';
import '../models/csv_parser.dart';
import '../models/transaction.dart';
import '../theme.dart';
import '../widgets/shared.dart';
import '../services/api_service.dart';

class ImportScreen extends StatefulWidget {
  final Function(int) onNavigate;
  const ImportScreen({super.key, required this.onNavigate});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  bool _loading = false;
  String _loadingMsg = '';
  List<Transaction>? _parsed;
  String _parsedFilename = '';

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final filename = file.name;
    setState(() { _loading = true; _loadingMsg = 'Reading file...'; _parsed = null; });
    await Future.delayed(const Duration(milliseconds: 400));
    String content = '';
    if (file.bytes != null) {
      content = String.fromCharCodes(file.bytes!);
    } else if (file.path != null) {
      content = await File(file.path!).readAsString();
    }
    setState(() { _loadingMsg = 'Parsing transactions...'; });
    await Future.delayed(const Duration(milliseconds: 600));
    final txns = CsvParser.parse(content, filename);


    context.read<AppState>().importTransactions(txns);
    setState(() { _loading = false; _parsed = txns; _parsedFilename = filename; });
  }

  void _loadDemo() {
    setState(() { _loading = true; _loadingMsg = 'Loading Google Pay demo...'; _parsed = null; });
    Future.delayed(const Duration(milliseconds: 1200), () {
      context.read<AppState>().loadDemoData();
      setState(() { _loading = false; });
      widget.onNavigate(2);
    });
  }

  Future<void> _addToReview() async {
  if (_parsed == null || _parsed!.isEmpty) return;

  for (final t in _parsed!) {
    await ApiService.addTransaction(
      t.merchant,
      t.amount,
      t.category,
    );
  }

  context.read<AppState>().importTransactions(_parsed!);

  setState(() {
    _parsed = null;
  });

  widget.onNavigate(2);
}

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Import Transactions', style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Upload your UPI statement', style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 28),

          // How to export
          const Text('HOW TO EXPORT', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
          const SizedBox(height: 12),
          _guideCard(
            emoji: 'G',
            color: AppTheme.gpayBlue,
            title: 'Google Pay',
            steps: 'Open GPay → Profile → Transaction history → ⋮ menu → Download statement → select date range → Download CSV',
          ),
          const SizedBox(height: 12),
          _guideCard(
            emoji: 'P',
            color: AppTheme.ppePurple,
            title: 'PhonePe',
            steps: 'Open PhonePe → Profile → Transaction History → filter by date → top-right ↓ → CSV/PDF',
          ),
          const SizedBox(height: 24),

          // Drop zone
          if (!_loading && _parsed == null)
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.purple.withOpacity(0.4), width: 2),
                  borderRadius: BorderRadius.circular(20),
                  color: AppTheme.purple.withOpacity(0.05),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.upload_file, color: AppTheme.purple, size: 48),
                    const SizedBox(height: 16),
                    const Text('Tap to select statement', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('or drop your CSV file here', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: [
                        _formatTag('Google Pay CSV', AppTheme.gpayBlue),
                        _formatTag('PhonePe CSV', AppTheme.ppePurple),
                        _formatTag('Any CSV', AppTheme.textSecondary),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // Loading
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(children: [
                const CircularProgressIndicator(color: AppTheme.purple),
                const SizedBox(height: 16),
                Text(_loadingMsg, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
              ]),
            ),

          // Parsed result
          if (_parsed != null) ...[
            GlassCard(
              tint: const Color(0x1A22C55E),
              border: Border.all(color: const Color(0x3322C55E)),
              child: Row(children: [
                const Icon(Icons.check_circle, color: AppTheme.necessary, size: 24),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Imported: $_parsedFilename', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                  Text('${_parsed!.length} transactions found', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
            if (_parsed!.isNotEmpty) ...[
              const Text('PREVIEW', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    ..._parsed!.take(8).map((t) => _previewRow(t)),
                    if (_parsed!.length > 8)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text('+${_parsed!.length - 8} more transactions', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(label: 'Add to Review Queue', onTap: _addToReview),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => setState(() => _parsed = null),
                child: const Center(child: Text('Upload a different file', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14))),
              ),
            ] else ...[
              const Text('No transactions found. Check the format or try demo data.', style: TextStyle(color: AppTheme.textSecondary)),
            ],
          ],

          const SizedBox(height: 32),
          const Divider(color: AppTheme.border),
          const SizedBox(height: 20),
          const Center(child: Text('No file? Try with sample data', style: TextStyle(color: AppTheme.textMuted, fontSize: 13))),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _loadDemo,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              alignment: Alignment.center,
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('G', style: TextStyle(color: AppTheme.gpayBlue, fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(width: 8),
                Text('Load Google Pay Demo', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 14)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _guideCard({required String emoji, required Color color, required String title, required String steps}) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            alignment: Alignment.center,
            child: Text(emoji, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
        ]),
        const SizedBox(height: 10),
        Text(steps, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.7)),
      ]),
    );
  }

  Widget _formatTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _previewRow(Transaction t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border, width: 0.5))),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.merchant, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(children: [
              SourceChip(source: t.source),
              const SizedBox(width: 6),
              Text(t.category, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            ]),
          ],
        )),
        Text('₹${t.amount.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
      ]),
    );
  }
}
