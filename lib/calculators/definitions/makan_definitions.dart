import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeMakanSiang(CalcInputs inputs) {
  final harga = inputs.money('harga');
  final minuman = inputs.money('minuman');
  final hari = inputs.integer('hari');
  final totalHari = hari <= 0 ? 22 : hari;
  final perHari = harga + minuman;
  final totalBulan = perHari * totalHari;
  return CalcResult(
    headlineLabel: 'Anggaran makan siang per bulan',
    headlineValue: formatRupiah(totalBulan),
    headlineCaption: '$totalHari hari sekolah × ${formatRupiah(perHari)}',
    rows: [
      CalcRow.money(
        label: 'Makanan per hari',
        amount: harga,
        color: brandDeep,
      ),
      CalcRow.money(
        label: 'Minuman per hari',
        amount: minuman,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Total per hari',
        amount: perHari,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Total per minggu',
        amount: totalBulan / 4,
        color: accentPurple,
        caption: 'Asumsi 4 minggu',
      ),
      CalcRow.money(
        label: 'Total per bulan',
        amount: totalBulan,
        color: successGreen,
        caption: '$totalHari hari aktif',
      ),
    ],
    tips: const [
      'Bawa bekal 2 hari sekali bisa menghemat puluhan ribu per bulan.',
      'Air putih dari botol sendiri jauh lebih hemat daripada minuman manis.',
    ],
  );
}

CalcResult _computeHematNongkrong(CalcInputs inputs) {
  final frekuensi = inputs.integer('frekuensi');
  final harga = inputs.money('harga');
  final alternatif = inputs.money('alternatif');
  final minggu = inputs.integer('minggu');
  final totalFrekuensi = frekuensi <= 0 ? 1 : frekuensi;
  final totalMinggu = minggu <= 0 ? 4 : minggu;
  final biayaSekarang = harga * totalFrekuensi * totalMinggu;
  final biayaAlternatif = alternatif * totalFrekuensi * totalMinggu;
  final hemat = biayaSekarang - biayaAlternatif;
  final hematTahun = hemat * 12;
  return CalcResult(
    headlineLabel: 'Hemat per bulan',
    headlineValue: formatRupiah(hemat < 0 ? 0 : hemat),
    headlineCaption: 'Kalau pilih minuman alternatif lebih sering',
    rows: [
      CalcRow.money(
        label: 'Biaya nongkrong sekarang',
        amount: biayaSekarang,
        color: warningOrange,
        caption: '$totalFrekuensi kali/minggu selama $totalMinggu minggu',
      ),
      CalcRow.money(
        label: 'Biaya dengan alternatif',
        amount: biayaAlternatif,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Hemat per bulan',
        amount: hemat,
        color: hemat >= 0 ? successGreen : errorRed,
      ),
      CalcRow.money(
        label: 'Hemat per tahun',
        amount: hematTahun,
        color: brandDeep,
        caption: 'Bisa buat dana impian!',
      ),
    ],
    slices: biayaSekarang > 0 && hemat > 0 && biayaAlternatif >= 0
        ? [
            CalcSlice(
              label: 'Alternatif',
              value: biayaAlternatif,
              color: infoBlue,
            ),
            CalcSlice(
              label: 'Hemat',
              value: hemat,
              color: successGreen,
            ),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Bawa tumbler dan pilih menu sederhana saat nongkrong.',
      'Tetapkan jumlah nongkrong per minggu supaya tidak boros.',
    ],
  );
}

const List<CalculatorDefinition> makanDefinitions = [
  CalculatorDefinition(
    id: 'anggaran_makan_siang',
    title: 'Anggaran Makan Siang',
    description: 'Hitung uang makan siang sekolah atau kampus per bulan.',
    category: CalculatorCategory.jajan,
    icon: Icons.lunch_dining,
    color: successGreen,
    fields: [
      CalcField(
        key: 'harga',
        label: 'Harga makanan per hari',
        hint: 'Rp 12.000',
      ),
      CalcField(
        key: 'minuman',
        label: 'Harga minuman per hari',
        hint: 'Rp 5.000',
        optional: true,
      ),
      CalcField(
        key: 'hari',
        label: 'Jumlah hari aktif',
        kind: CalcFieldKind.integer,
        initialValue: 22,
        hint: '22',
      ),
    ],
    compute: _computeMakanSiang,
  ),
  CalculatorDefinition(
    id: 'hemat_nongkrong',
    title: 'Hemat Jajan Nongkrong',
    description: 'Simulasi hemat dari mengurangi minuman kekinian.',
    category: CalculatorCategory.jajan,
    icon: Icons.local_drink,
    color: accentPurple,
    fields: [
      CalcField(
        key: 'frekuensi',
        label: 'Nongkrong per minggu',
        kind: CalcFieldKind.integer,
        initialValue: 2,
        hint: '2',
      ),
      CalcField(
        key: 'harga',
        label: 'Harga minuman kekinian',
        hint: 'Rp 18.000',
      ),
      CalcField(
        key: 'alternatif',
        label: 'Harga minuman alternatif',
        hint: 'Rp 5.000',
        optional: true,
      ),
      CalcField(
        key: 'minggu',
        label: 'Jumlah minggu',
        kind: CalcFieldKind.integer,
        initialValue: 4,
        hint: '4',
      ),
    ],
    compute: _computeHematNongkrong,
  ),
];
