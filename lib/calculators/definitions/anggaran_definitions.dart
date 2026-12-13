import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeAnggaranTugas(CalcInputs inputs) {
  final jumlah = inputs.integer('jumlah');
  final biayaPrint = inputs.money('print');
  final buku = inputs.money('buku');
  final lain = inputs.money('lain');
  final totalTugas = jumlah <= 0 ? 1 : jumlah;
  final totalPrint = biayaPrint * totalTugas;
  final total = totalPrint + buku + lain;
  return CalcResult(
    headlineLabel: 'Anggaran tugas & praktikum',
    headlineValue: formatRupiah(total),
    headlineCaption: 'Untuk $totalTugas tugas / praktikum',
    rows: [
      CalcRow.money(
        label: 'Cetak / fotokopi ($totalTugas tugas)',
        amount: totalPrint,
        color: brandDeep,
      ),
      CalcRow.money(label: 'Buku & referensi', amount: buku, color: infoBlue),
      CalcRow.money(
        label: 'Biaya lain-lain',
        amount: lain,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Total anggaran',
        amount: total,
        color: successGreen,
      ),
      CalcRow.money(
        label: 'Rata-rata per tugas',
        amount: total / totalTugas,
        color: accentPurple,
      ),
    ],
    tips: const [
      'Cetak beberapa tugas sekaligus supaya lebih murah.',
      'Simpan file digital sebagai cadangan sebelum mencetak.',
    ],
  );
}

CalcResult _computeAnggaranTransport(CalcInputs inputs) {
  final transport = inputs.money('transport');
  final hari = inputs.integer('hari');
  final kuota = inputs.money('kuota');
  final pulsa = inputs.money('pulsa');
  final saku = inputs.money('saku');
  final totalHari = hari <= 0 ? 22 : hari;
  final transportBulan = transport * totalHari;
  final internet = kuota + pulsa;
  final total = transportBulan + internet;
  final persen = saku <= 0 ? 0.0 : total / saku * 100;
  return CalcResult(
    headlineLabel: 'Total anggaran transport & kuota',
    headlineValue: formatRupiah(total),
    headlineCaption: saku > 0
        ? '${formatPercent(persen)} dari uang saku ${formatRupiah(saku)}'
        : 'Per bulan dengan $totalHari hari aktif',
    rows: [
      CalcRow.money(
        label: 'Transport ($totalHari hari)',
        amount: transportBulan,
        color: brandDeep,
      ),
      CalcRow.money(label: 'Kuota internet', amount: kuota, color: infoBlue),
      CalcRow.money(label: 'Pulsa', amount: pulsa, color: accentPurple),
      CalcRow.money(
        label: 'Total transport & internet',
        amount: total,
        color: warningOrange,
      ),
      if (saku > 0)
        CalcRow.money(
          label: 'Sisa uang saku',
          amount: saku - total,
          color: saku - total >= 0 ? successGreen : errorRed,
          caption: 'Usahakan tetap positif ya',
        ),
    ],
    slices: saku > 0 && saku > total
        ? [
            CalcSlice(
              label: 'Transport & kuota',
              value: total,
              color: warningOrange,
            ),
            CalcSlice(
              label: 'Sisa uang saku',
              value: saku - total,
              color: successGreen,
            ),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Pakai transportasi pelajar atau patungan agar lebih hemat.',
      'Pilih paket kuota sesuai kebutuhan, bukan yang paling besar.',
    ],
  );
}

const List<CalculatorDefinition> anggaranDefinitions = [
  CalculatorDefinition(
    id: 'anggaran_tugas',
    title: 'Anggaran Tugas & Fotokopi',
    description: 'Siapkan biaya cetak, buku, dan praktikum.',
    category: CalculatorCategory.anggaran,
    icon: Icons.print,
    color: brandDeep,
    fields: [
      CalcField(
        key: 'jumlah',
        label: 'Jumlah tugas / praktikum',
        kind: CalcFieldKind.integer,
        initialValue: 5,
        hint: '5',
      ),
      CalcField(
        key: 'print',
        label: 'Biaya cetak per tugas',
        hint: 'Rp 2.000',
      ),
      CalcField(
        key: 'buku',
        label: 'Biaya buku & referensi',
        hint: 'Rp 0',
        optional: true,
      ),
      CalcField(
        key: 'lain',
        label: 'Biaya lain-lain',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computeAnggaranTugas,
  ),
  CalculatorDefinition(
    id: 'anggaran_transport_kuota',
    title: 'Anggaran Transport & Kuota',
    description: 'Hitung biaya transport harian plus kuota dan pulsa.',
    category: CalculatorCategory.anggaran,
    icon: Icons.directions_bus,
    color: infoBlue,
    fields: [
      CalcField(
        key: 'transport',
        label: 'Transport per hari',
        hint: 'Rp 5.000',
      ),
      CalcField(
        key: 'hari',
        label: 'Hari aktif per bulan',
        kind: CalcFieldKind.integer,
        initialValue: 22,
        hint: '22',
      ),
      CalcField(
        key: 'kuota',
        label: 'Kuota internet per bulan',
        hint: 'Rp 50.000',
      ),
      CalcField(
        key: 'pulsa',
        label: 'Pulsa per bulan',
        hint: 'Rp 0',
        optional: true,
      ),
      CalcField(
        key: 'saku',
        label: 'Uang saku bulanan (opsional)',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computeAnggaranTransport,
  ),
];
