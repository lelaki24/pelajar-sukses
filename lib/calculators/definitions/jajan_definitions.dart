import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/transaction_repository.dart';
import '../../models/transaction_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeBatasJajan(CalcInputs inputs) {
  final saku = inputs.money('saku');
  final periode = inputs.choice('periode');
  final persen = inputs.decimal('persen');
  final hari = periode == 'Harian'
      ? 1
      : periode == 'Mingguan'
          ? 7
          : 30;
  final porsiJajan = saku * (persen / 100);
  final limit = porsiJajan / hari;
  return CalcResult(
    headlineLabel: 'Batas aman jajan per hari',
    headlineValue: formatRupiah(limit),
    headlineCaption:
        '${formatPercent(persen, decimals: 0)} dari uang saku $periode',
    rows: [
      CalcRow.money(
        label: 'Uang saku',
        amount: saku,
        color: brandDeep,
        caption: 'Periode $periode',
      ),
      CalcRow.money(
        label: 'Porsi untuk jajan',
        amount: porsiJajan,
        color: warningOrange,
        caption: formatPercent(persen, decimals: 0),
      ),
      CalcRow.text(
        label: 'Jumlah hari aktif',
        text: '$hari hari',
        color: accentPurple,
      ),
      CalcRow.money(
        label: 'Batas jajan per hari',
        amount: limit,
        color: successGreen,
      ),
    ],
    savableDailyLimit: limit,
    tips: const [
      'Simpan hasilnya ke Profil supaya Beranda bisa memantau jajanmu.',
      'Batas jajan sebaiknya tidak lebih dari 30% uang saku.',
    ],
  );
}

CalcResult _computeSisaJajan(CalcInputs inputs) {
  final batas = inputs.money('batas');
  final terpakai = inputs.money('terpakai');
  final tambahan = inputs.money('tambahan');
  final totalPakai = terpakai + tambahan;
  final sisa = batas - totalPakai;
  final lewat = sisa < 0;
  final sisaAman = lewat ? 0.0 : sisa;
  return CalcResult(
    headlineLabel:
        lewat ? 'Kamu sudah melewati batas' : 'Sisa jatah jajan hari ini',
    headlineValue: formatRupiah(lewat ? -sisa : sisa),
    headlineCaption: lewat
        ? 'Besok coba lebih hemat ya, semangat!'
        : 'Masih bisa jajan tanpa melewati batas',
    rows: [
      CalcRow.money(label: 'Batas jajan hari ini', amount: batas, color: brandDeep),
      CalcRow.money(label: 'Jajan hari ini', amount: terpakai, color: warningOrange),
      if (tambahan > 0)
        CalcRow.money(
          label: 'Jajan tambahan',
          amount: tambahan,
          color: errorRed,
        ),
      CalcRow.money(
        label: lewat ? 'Kelebihan' : 'Sisa jatah',
        amount: sisa.abs(),
        color: lewat ? errorRed : successGreen,
      ),
    ],
    slices: sisaAman > 0 && totalPakai > 0
        ? [
            CalcSlice(
              label: 'Terpakai',
              value: totalPakai,
              color: warningOrange,
            ),
            CalcSlice(label: 'Sisa', value: sisaAman, color: successGreen),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Kalau sisa jatah menipis, pilih air putih dan bekal dari rumah.',
      'Terlalu sering lewat batas? Turunkan batas jajan harianmu.',
    ],
  );
}

Future<Map<String, dynamic>> _loadSisaJajanValues() async {
  final prefs = await SharedPreferences.getInstance();
  final limit = prefs.getDouble(PrefKeys.dailyJajanLimit) ?? 0;
  final spent = await TransactionRepository.instance.expenseTotalForDay(
    DateTime.now(),
    category: TransactionCategory.jajan,
  );
  return <String, dynamic>{'batas': limit, 'terpakai': spent};
}

const List<CalculatorDefinition> jajanDefinitions = [
  CalculatorDefinition(
    id: 'batas_jajan_harian',
    title: 'Batas Aman Jajan Harian',
    description: 'Hitung batas jajan per hari dan simpan ke profil.',
    category: CalculatorCategory.jajan,
    icon: Icons.restaurant,
    color: warningOrange,
    fields: [
      CalcField(key: 'saku', label: 'Uang saku', hint: 'Rp 600.000'),
      CalcField(
        key: 'periode',
        label: 'Periode uang saku',
        kind: CalcFieldKind.choice,
        initialChoice: 'Bulanan',
        choices: [
          CalcChoice('Harian', 'Harian'),
          CalcChoice('Mingguan', 'Mingguan'),
          CalcChoice('Bulanan', 'Bulanan'),
        ],
      ),
      CalcField(
        key: 'persen',
        label: 'Porsi uang saku untuk jajan (%)',
        kind: CalcFieldKind.decimal,
        initialValue: 20,
        hint: '20',
        helper: 'Disarankan maksimal 30%',
      ),
    ],
    compute: _computeBatasJajan,
  ),
  CalculatorDefinition(
    id: 'sisa_jatah_jajan',
    title: 'Sisa Jatah Jajan Hari Ini',
    description: 'Batas harian dikurangi jajan yang sudah kamu keluarkan.',
    category: CalculatorCategory.jajan,
    icon: Icons.local_cafe,
    color: errorRed,
    fields: [
      CalcField(
        key: 'batas',
        label: 'Batas jajan harian',
        hint: 'Rp 20.000',
      ),
      CalcField(
        key: 'terpakai',
        label: 'Jajan hari ini',
        hint: 'Rp 0',
        optional: true,
      ),
      CalcField(
        key: 'tambahan',
        label: 'Jajan tambahan (opsional)',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computeSisaJajan,
    initialValues: _loadSisaJajanValues,
  ),
];

CalcResult _computeDiskon(CalcInputs inputs) {
  final harga = inputs.money('harga');
  final diskon = inputs.decimal('diskon');
  final budget = inputs.money('budget');
  final hargaAkhir = harga * (1 - diskon / 100);
  final hemat = harga - hargaAkhir;
  final selisih = budget - hargaAkhir;
  final aman = selisih >= 0;
  return CalcResult(
    headlineLabel: 'Harga setelah diskon',
    headlineValue: formatRupiah(hargaAkhir),
    headlineCaption: aman
        ? 'Aman! Masih sisa ${formatRupiah(selisih)} dari budget.'
        : 'Melebihi budget ${formatRupiah(-selisih)}. Tahan dulu ya!',
    rows: [
      CalcRow.money(label: 'Harga awal', amount: harga, color: brandDeep),
      CalcRow.money(
        label: 'Diskon ${formatPercent(diskon, decimals: 0)}',
        amount: hemat,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Harga setelah diskon',
        amount: hargaAkhir,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Budget belanja',
        amount: budget,
        color: accentPurple,
      ),
      CalcRow.money(
        label: aman ? 'Sisa budget' : 'Kelebihan budget',
        amount: selisih.abs(),
        color: aman ? successGreen : errorRed,
      ),
    ],
    tips: const [
      'Diskon bukan alasan belanja kalau barangnya tidak dibutuhkan.',
      'Bandingkan harga setelah diskon dengan budget, bukan harga awalnya.',
    ],
  );
}

const List<CalculatorDefinition> diskonDefinitions = [
  CalculatorDefinition(
    id: 'batas_belanja_impulsif',
    title: 'Batas Belanja Impulsif / Diskon',
    description: 'Cek harga setelah diskon masih aman atau melewati budget.',
    category: CalculatorCategory.jajan,
    icon: Icons.local_offer,
    color: infoBlue,
    fields: [
      CalcField(key: 'harga', label: 'Harga awal barang', hint: 'Rp 250.000'),
      CalcField(
        key: 'diskon',
        label: 'Diskon (%)',
        kind: CalcFieldKind.decimal,
        initialValue: 20,
        hint: '20',
        helper: 'Isi 0 kalau tidak ada diskon',
      ),
      CalcField(
        key: 'budget',
        label: 'Budget maksimal kamu',
        hint: 'Rp 200.000',
      ),
    ],
    compute: _computeDiskon,
  ),
];

