import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeStudyTour(CalcInputs inputs) {
  final biaya = inputs.money('biaya');
  final bulan = inputs.integer('bulan');
  final awal = inputs.money('awal');
  final totalBulan = bulan <= 0 ? 1 : bulan;
  final kurang = biaya - awal;
  final sisa = kurang < 0 ? 0.0 : kurang;
  final perBulan = sisa / totalBulan;
  return CalcResult(
    headlineLabel: 'Nabung per bulan',
    headlineValue: formatRupiah(perBulan),
    headlineCaption: sisa == 0
        ? 'Dana kamu sudah cukup untuk kegiatan ini.'
        : 'Supaya terkumpul dalam $totalBulan bulan',
    rows: [
      CalcRow.money(
        label: 'Total biaya kegiatan',
        amount: biaya,
        color: brandDeep,
      ),
      CalcRow.money(label: 'Dana awal', amount: awal, color: infoBlue),
      CalcRow.money(
        label: 'Sisa yang perlu disiapkan',
        amount: sisa,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Nabung per bulan',
        amount: perBulan,
        color: successGreen,
      ),
      CalcRow.money(
        label: 'Nabung per minggu',
        amount: perBulan / 4,
        color: accentPurple,
        caption: 'Asumsi 4 minggu per bulan',
      ),
    ],
    tips: const [
      'Kumpulkan dana study tour jauh-jauh hari agar ringan.',
      'Buat amplop atau dompet digital khusus dana kegiatan.',
    ],
  );
}

CalcResult _computeDanaUjian(CalcInputs inputs) {
  final biaya = inputs.money('biaya');
  final jumlah = inputs.integer('jumlah');
  final minggu = inputs.integer('minggu');
  final awal = inputs.money('awal');
  final totalJumlah = jumlah <= 0 ? 1 : jumlah;
  final totalMinggu = minggu <= 0 ? 1 : minggu;
  final totalBiaya = biaya * totalJumlah;
  final kurang = totalBiaya - awal;
  final sisa = kurang < 0 ? 0.0 : kurang;
  final perMinggu = sisa / totalMinggu;
  return CalcResult(
    headlineLabel: 'Nabung per minggu',
    headlineValue: formatRupiah(perMinggu),
    headlineCaption: 'Dikumpulkan dalam $totalMinggu minggu persiapan',
    rows: [
      CalcRow.money(
        label: 'Biaya per ujian / semester',
        amount: biaya,
        color: brandDeep,
      ),
      CalcRow.money(
        label: 'Total biaya ($totalJumlah kegiatan)',
        amount: totalBiaya,
        color: warningOrange,
      ),
      CalcRow.money(label: 'Dana awal', amount: awal, color: infoBlue),
      CalcRow.money(
        label: 'Sisa yang perlu disiapkan',
        amount: sisa,
        color: errorRed,
      ),
      CalcRow.money(
        label: 'Nabung per minggu',
        amount: perMinggu,
        color: successGreen,
      ),
    ],
    tips: const [
      'Catat tanggal ujian agar persiapan dana tidak mepet.',
      'Sisihkan sedikit setiap minggu, jangan menunggu akhir semester.',
    ],
  );
}

CalcResult _computeInvestasi(CalcInputs inputs) {
  final awal = inputs.money('awal');
  final bulanan = inputs.money('bulanan');
  final bungaTahun = inputs.decimal('bunga');
  final tahun = inputs.integer('tahun');
  final totalTahun = tahun <= 0 ? 1 : (tahun > 60 ? 60 : tahun);
  final totalBulan = totalTahun * 12;
  final rate = bungaTahun / 100 / 12;
  final totalSetoran = awal + bulanan * totalBulan;
  double saldo;
  if (rate <= 0) {
    saldo = totalSetoran;
  } else {
    final growth = math.pow(1 + rate, totalBulan).toDouble();
    saldo = awal * growth + bulanan * ((growth - 1) / rate);
  }
  if (!saldo.isFinite) {
    saldo = totalSetoran;
  }
  final bunga = saldo - totalSetoran;
  return CalcResult(
    headlineLabel: 'Estimasi saldo akhir',
    headlineValue: formatRupiah(saldo),
    headlineCaption:
        'Setelah $totalTahun tahun dengan imbal hasil $bungaTahun%/tahun',
    rows: [
      CalcRow.money(label: 'Setoran awal', amount: awal, color: infoBlue),
      CalcRow.money(
        label: 'Total setoran rutin',
        amount: bulanan * totalBulan,
        color: successGreen,
      ),
      CalcRow.money(
        label: 'Total modal disetor',
        amount: totalSetoran,
        color: brandDeep,
      ),
      CalcRow.money(
        label: 'Estimasi bunga / imbal hasil',
        amount: bunga,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Saldo akhir',
        amount: saldo,
        color: accentPurple,
      ),
    ],
    slices: bunga > 0
        ? [
            CalcSlice(
              label: 'Modal disetor',
              value: totalSetoran,
              color: brandDeep,
            ),
            CalcSlice(
              label: 'Imbal hasil',
              value: bunga,
              color: warningOrange,
            ),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Imbal hasil investasi tidak selalu pasti, ini hanya simulasi.',
      'Mulai dari nominal kecil yang konsisten setiap bulan.',
    ],
  );
}

CalcResult _computeKebebasanFinansial(CalcInputs inputs) {
  final pengeluaran = inputs.money('pengeluaran');
  final imbal = inputs.decimal('imbal');
  final multiplier = inputs.integer('multiplier');
  final totalMultiplier = multiplier <= 0 ? 25 : multiplier;
  final tahunan = pengeluaran * 12;
  final targetMultiplier = tahunan * totalMultiplier;
  final targetImbal = imbal <= 0 ? 0.0 : tahunan / (imbal / 100);
  return CalcResult(
    headlineLabel: 'Target dana masa depan',
    headlineValue: formatRupiah(targetMultiplier),
    headlineCaption:
        '$totalMultiplier × pengeluaran tahunan ${formatRupiah(tahunan)}',
    rows: [
      CalcRow.money(
        label: 'Pengeluaran bulanan',
        amount: pengeluaran,
        color: brandDeep,
      ),
      CalcRow.money(
        label: 'Pengeluaran tahunan',
        amount: tahunan,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Target dana ($totalMultiplier kali)',
        amount: targetMultiplier,
        color: accentPurple,
        caption: 'Angka ini yang perlu kamu kejar',
      ),
      if (targetImbal > 0)
        CalcRow.money(
          label:
              'Target dengan imbal hasil ${formatPercent(imbal, decimals: 0)}',
          amount: targetImbal,
          color: successGreen,
          caption: 'Asumsi pengeluaran ditanggung imbal hasil',
        ),
    ],
    tips: const [
      'Aturan 4% setara dengan target dana 25 kali pengeluaran tahunan.',
      'Fokus dulu pada dana darurat, baru jangka panjang.',
    ],
  );
}

const List<CalculatorDefinition> danaDefinitions = [
  CalculatorDefinition(
    id: 'dana_study_tour',
    title: 'Dana Study Tour / Liburan',
    description: 'Siapkan dana study tour, liburan, atau wisuda.',
    category: CalculatorCategory.tabungan,
    icon: Icons.beach_access,
    color: infoBlue,
    fields: [
      CalcField(
        key: 'biaya',
        label: 'Total biaya kegiatan',
        hint: 'Rp 1.200.000',
      ),
      CalcField(
        key: 'bulan',
        label: 'Bulan persiapan',
        kind: CalcFieldKind.integer,
        initialValue: 6,
        hint: '6',
      ),
      CalcField(
        key: 'awal',
        label: 'Dana yang sudah ada',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computeStudyTour,
  ),
  CalculatorDefinition(
    id: 'dana_cadangan_ujian',
    title: 'Dana Cadangan Ujian',
    description: 'Antisipasi biaya ujian, praktikum, dan semesteran.',
    category: CalculatorCategory.tabungan,
    icon: Icons.event_note,
    color: warningOrange,
    fields: [
      CalcField(
        key: 'biaya',
        label: 'Biaya per ujian / semester',
        hint: 'Rp 150.000',
      ),
      CalcField(
        key: 'jumlah',
        label: 'Jumlah ujian / kegiatan',
        kind: CalcFieldKind.integer,
        initialValue: 2,
        hint: '2',
      ),
      CalcField(
        key: 'minggu',
        label: 'Minggu persiapan',
        kind: CalcFieldKind.integer,
        initialValue: 8,
        hint: '8',
      ),
      CalcField(
        key: 'awal',
        label: 'Dana yang sudah ada',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computeDanaUjian,
  ),
  CalculatorDefinition(
    id: 'investasi_bertahap',
    title: 'Tabungan Berbunga / Investasi',
    description: 'Simulasi tabungan berbunga dengan setoran bertahap.',
    category: CalculatorCategory.tabungan,
    icon: Icons.account_balance,
    color: accentPurple,
    fields: [
      CalcField(
        key: 'awal',
        label: 'Setoran awal',
        hint: 'Rp 100.000',
        optional: true,
      ),
      CalcField(
        key: 'bulanan',
        label: 'Setoran per bulan',
        hint: 'Rp 50.000',
      ),
      CalcField(
        key: 'bunga',
        label: 'Imbal hasil per tahun (%)',
        kind: CalcFieldKind.decimal,
        initialValue: 6,
        hint: '6',
        helper: 'Hanya simulasi, bukan jaminan',
      ),
      CalcField(
        key: 'tahun',
        label: 'Lama investasi (tahun)',
        kind: CalcFieldKind.integer,
        initialValue: 3,
        hint: '3',
      ),
    ],
    compute: _computeInvestasi,
  ),
  CalculatorDefinition(
    id: 'kebebasan_finansial',
    title: 'Target Kebebasan Finansial',
    description: 'Hitung dana masa depan dari pengeluaran bulananmu.',
    category: CalculatorCategory.tabungan,
    icon: Icons.workspace_premium,
    color: brandDeep,
    fields: [
      CalcField(
        key: 'pengeluaran',
        label: 'Pengeluaran bulanan',
        hint: 'Rp 1.500.000',
      ),
      CalcField(
        key: 'imbal',
        label: 'Asumsi imbal hasil per tahun (%)',
        kind: CalcFieldKind.decimal,
        initialValue: 8,
        hint: '8',
      ),
      CalcField(
        key: 'multiplier',
        label: 'Pengali pengeluaran tahunan',
        kind: CalcFieldKind.integer,
        initialValue: 25,
        hint: '25',
        helper: '25 = aturan 4%',
      ),
    ],
    compute: _computeKebebasanFinansial,
  ),
];

