import 'package:flutter/material.dart';
import 'package:pmobile_harianku/models/category_model.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/history_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

const _primary = Color(0xFF253B80);
const _merah = Color(0xFFE85864);
const _teksGelap = Color(0xFF202432);
const _teksRedup = Color(0xFF8A90A0);
const _border = Color(0xFFECEEF3);

// Tampilkan formulir edit. Hasilnya transaksi yang sudah diubah,
// atau null kalau pengguna membatalkan.
Future<TransactionModel?> tampilkanEditTransaksi(
  BuildContext context, {
  required TransactionModel transaksi,
  required List<CategoryModel> kategori,
}) {
  return showModalBottomSheet<TransactionModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => EditTransaksiSheet(
      transaksi: transaksi,
      kategori: kategori,
    ),
  );
}

class EditTransaksiSheet extends StatefulWidget {
  const EditTransaksiSheet({
    required this.transaksi,
    required this.kategori,
    super.key,
  });

  final TransactionModel transaksi;

  // Kategori yang tipenya sama dengan transaksi (income atau expense)
  final List<CategoryModel> kategori;

  @override
  State<EditTransaksiSheet> createState() => _EditTransaksiSheetState();
}

class _EditTransaksiSheetState extends State<EditTransaksiSheet> {
  late final TextEditingController _judul;
  late final TextEditingController _nominal;
  late final TextEditingController _catatan;
  late String _categoryId;
  late DateTime _tanggal;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    final t = widget.transaksi;
    _judul = TextEditingController(text: t.title);
    _nominal = TextEditingController(
      text: CurrencyFormatter.formatNumber(t.amount.round()),
    );
    _catatan = TextEditingController(text: t.note ?? '');
    _tanggal = DateTime.tryParse(t.date) ?? DateTime.now();

    // Kalau kategori lama sudah tidak ada, pengguna diminta memilih ulang
    final ada = widget.kategori.any((c) => c.id == t.categoryId);
    _categoryId = ada ? t.categoryId : '';
  }

  @override
  void dispose() {
    _judul.dispose();
    _nominal.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (dipilih == null || !mounted) return;

    // Jam dan menit transaksi tetap dipertahankan
    setState(() {
      _tanggal = DateTime(
        dipilih.year,
        dipilih.month,
        dipilih.day,
        _tanggal.hour,
        _tanggal.minute,
      );
    });
  }

  void _simpan() {
    final judul = _judul.text.trim();
    final nominal = CurrencyFormatter.parseRupiah(_nominal.text);

    if (judul.isEmpty) {
      setState(() => _pesanError = 'Judul tidak boleh kosong');
      return;
    }
    if (nominal <= 0) {
      setState(() => _pesanError = 'Nominal harus lebih dari 0');
      return;
    }
    if (_categoryId.isEmpty) {
      setState(() => _pesanError = 'Pilih kategori terlebih dahulu');
      return;
    }

    final t = widget.transaksi;
    final catatan = _catatan.text.trim();

    // Dibuat langsung (bukan copyWith) supaya catatan bisa dikosongkan
    Navigator.pop(
      context,
      TransactionModel(
        id: t.id,
        title: judul,
        amount: nominal,
        type: t.type,
        categoryId: _categoryId,
        date: _tanggal.toIso8601String(),
        note: catatan.isEmpty ? null : catatan,
        source: t.source,
        createdAt: t.createdAt,
      ),
    );
  }

  InputDecoration _dekorasi(String label, {String? awalan}) {
    OutlineInputBorder garis(Color warna) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: warna),
        );

    return InputDecoration(
      labelText: label,
      prefixText: awalan,
      labelStyle: const TextStyle(fontSize: 13, color: _teksRedup),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: garis(_border),
      enabledBorder: garis(_border),
      focusedBorder: garis(_primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pemasukan = widget.transaksi.type == 'income';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                pemasukan ? 'Edit Pemasukan' : 'Edit Pengeluaran',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _teksGelap,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _judul,
                textCapitalization: TextCapitalization.sentences,
                decoration: _dekorasi('Judul'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nominal,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsSeparatorInputFormatter()],
                decoration: _dekorasi('Nominal', awalan: 'Rp '),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pilihTanggal,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: _dekorasi('Tanggal'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_tanggal.day} ${HistoryService.labelBulan(_tanggal.month, _tanggal.year)}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: _teksGelap,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.calendar_month_outlined,
                        size: 18,
                        color: _primary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kategori',
                style: TextStyle(fontSize: 13, color: _teksRedup),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in widget.kategori)
                    GestureDetector(
                      onTap: () => setState(() => _categoryId = c.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _categoryId == c.id
                              ? c.color.withValues(alpha: 0.14)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _categoryId == c.id ? c.color : _border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(c.iconData, size: 16, color: c.color),
                            const SizedBox(width: 6),
                            Text(
                              c.name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _teksGelap,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _catatan,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: _dekorasi('Catatan (opsional)'),
              ),
              if (_pesanError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _pesanError!,
                  style: const TextStyle(fontSize: 12, color: _merah),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _teksGelap,
                        side: const BorderSide(color: _border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _simpan,
                      style: FilledButton.styleFrom(
                        backgroundColor: _primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}