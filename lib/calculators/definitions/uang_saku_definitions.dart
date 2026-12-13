import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeRule503020(CalcInputs inputs) {
  final saku = inputs.money('saku');
  final kebutuhan = saku * 0.5;
  final keinginan = saku * 0.3;
  final tabungan = saku * 0.2;
  return CalcResult(
    headlineLabel: 'Tabungan ideal per bulan',
    headlineValue: formatRupiah(tabungan),
    headlineCaption: '20% dari ${formatRupiah(saku)} uang saku',
    rows: [
      CalcRow.money(
        label: 'Kebutuhan (50%)',
        amount: kebutuhan,
        color: brandDeep,
        caption: 'Makan, transport, perlengkapan sekolah',
      ),
      CalcRow.money(
        label: 'Keinginan (30%)',
        amount: keinginan,
        color: warningOrange,
        caption: 'Jajan, hobi, nongkrong',
      ),
      CalcRow.money(
        label: 'Tabungan (20%)',
        amount: tabungan,
        color: successGreen,
        caption: 'Dana impian dan cadangan',
      ),
    ],
    slices: [
      CalcSlice(label: 'Kebutuhan', value: kebutuhan, color: brandDeep),
      CalcSlice(label: 'Keinginan', value: keinginan, color: warningOrange),
      CalcSlice(label: 'Tabungan', value: tabungan, color: successGreen),
    ],
    tips: const [
      'Sisihkan tabungan di awal, bukan dari sisa uang saku.',
      'Kalau keinginan terasa kebesaran, geser 5% ke tabungan.',
    ],
  );
}

CalcResult _computeRule702010(CalcInputs inputs) {
  final saku = inputs.money('saku');
  final kebutuhan = saku * 0.7;
  final tabungan = saku * 0.2;
  final kebaikan = saku * 0.1;
  return CalcResult(
    headlineLabel: 'Tabungan dari aturan 70/20/10',
    headlineValue: formatRupiah(tabungan),
    headlineCaption: 'Cocok untuk pelajar yang ingin lebih banyak nabung',
    rows: [
      CalcRow.money(
        label: 'Kebutuhan (70%)',
        amount: kebutuhan,
        color: brandDeep,
        caption: 'Prioritas harian sekolah',
      ),
      CalcRow.money(
        label: 'Tabungan (20%)',
        amount: tabungan,
        color: successGreen,
        caption: 'Dana impian dan darurat',
      ),
      CalcRow.money(
        label: 'Berbagi / sosial (10%)',
        amount: kebaikan,
        color: infoBlue,
        caption: 'Donasi, hadiah, atau bantu teman',
      ),
    ],
    slices: [
      CalcSlice(label: 'Kebutuhan', value: kebutuhan, color: brandDeep),
      CalcSlice(label: 'Tabungan', value: tabungan, color: successGreen),
      CalcSlice(label: 'Berbagi', value: kebaikan, color: infoBlue),
    ],
    tips: const [
      'Aturan 70/20/10 cocok kalau kebutuhan sekolahmu cukup besar.',
      'Bagian berbagi boleh kecil, yang penting konsisten.',
    ],
  );
}

CalcResult _computeSakuMingguan(CalcInputs inputs) {
  final saku = inputs.money('saku');
  final minggu = inputs.integer('minggu');
  final totalMinggu = minggu <= 0 ? 4 : minggu;
  final perMinggu = saku / totalMinggu;
  final perHari = perMinggu / 7;
  return CalcResult(
    headlineLabel: 'Jatah uang saku per minggu',
    headlineValue: formatRupiah(perMinggu),
    headlineCaption:
        'Dibagi rata untuk $totalMinggu minggu (${formatRupiah(saku)} / bulan)',
    rows: [
      CalcRow.money(
        label: 'Uang saku bulanan',
        amount: saku,
        color: brandDeep,
        caption: 'Total pemasukan bulan ini',
      ),
      CalcRow.money(
        label: 'Per minggu',
        amount: perMinggu,
        color: successGreen,
        caption: 'Batas belanja tiap minggu',
      ),
      CalcRow.money(
        label: 'Per hari',
        amount: perHari,
        color: warningOrange,
        caption: 'Rata-rata bila dibagi 7 hari',
      ),
    ],
    tips: const [
      'Simpan uang mingguan di dompet terpisah agar tidak cepat habis.',
      'Kalau bulannya ada 5 minggu, bagi ulang dengan angka 5.',
    ],
  );
}

const List<CalculatorDefinition> uangSakuDefinitions = [
  CalculatorDefinition(
    id: 'rule_50_30_20',
    title: 'Aturan 50/30/20 Uang Saku',
    description: 'Bagi uang saku jadi kebutuhan, keinginan, dan tabungan.',
    category: CalculatorCategory.uangSaku,
    icon: Icons.pie_chart,
    color: brandDeep,
    fields: [
      CalcField(key: 'saku', label: 'Uang saku bulanan', hint: 'Rp 500.000'),
    ],
    compute: _computeRule503020,
  ),
  CalculatorDefinition(
    id: 'rule_70_20_10',
    title: 'Aturan 70/20/10 Pelajar',
    description: '70% kebutuhan, 20% tabungan, 10% berbagi.',
    category: CalculatorCategory.uangSaku,
    icon: Icons.donut_small,
    color: infoBlue,
    fields: [
      CalcField(key: 'saku', label: 'Uang saku bulanan', hint: 'Rp 500.000'),
    ],
    compute: _computeRule702010,
  ),
  CalculatorDefinition(
    id: 'saku_mingguan',
    title: 'Uang Saku ke Mingguan',
    description: 'Pecah uang saku bulanan menjadi jatah per minggu dan hari.',
    category: CalculatorCategory.uangSaku,
    icon: Icons.calendar_view_week,
    color: accentPurple,
    fields: [
      CalcField(key: 'saku', label: 'Uang saku bulanan', hint: 'Rp 600.000'),
      CalcField(
        key: 'minggu',
        label: 'Jumlah minggu dalam bulan',
        kind: CalcFieldKind.integer,
        initialValue: 4,
        hint: '4',
        helper: 'Biasanya 4, kadang 5',
      ),
    ],
    compute: _computeSakuMingguan,
  ),
  CalculatorDefinition(
    id: 'patungan_barang',
    title: 'Patungan / Cicilan Barang',
    description: 'Hitung pembagian biaya barang bareng teman.',
    category: CalculatorCategory.uangSaku,
    icon: Icons.groups,
    color: warningOrange,
    fields: [
      CalcField(key: 'harga', label: 'Harga barang', hint: 'Rp 300.000'),
      CalcField(
        key: 'orang',
        label: 'Jumlah orang',
        kind: CalcFieldKind.integer,
        initialValue: 3,
        hint: '3',
      ),
      CalcField(
        key: 'ongkir',
        label: 'Ongkir / biaya tambahan',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computePatungan,
  ),
  CalculatorDefinition(
    id: 'rasio_jajan_tabungan',
    title: 'Rasio Jajan vs Tabungan',
    description: 'Lihat persentase jajan dan tabunganmu bulan ini.',
    category: CalculatorCategory.uangSaku,
    icon: Icons.percent,
    color: successGreen,
    fields: [
      CalcField(
        key: 'jajan',
        label: 'Total jajan bulan ini',
        hint: 'Rp 150.000',
      ),
      CalcField(
        key: 'tabungan',
        label: 'Total tabungan bulan ini',
        hint: 'Rp 100.000',
      ),
    ],
    compute: _computeRasioJajan,
  ),
];

CalcResult _computePatungan(CalcInputs inputs) {
  final harga = inputs.money('harga');
  final orang = inputs.integer('orang');
  final ongkir = inputs.money('ongkir');
  final totalOrang = orang <= 0 ? 1 : orang;
  final totalBiaya = harga + ongkir;
  final perOrang = totalBiaya / totalOrang;
  final dibulatkan = (perOrang / 500).ceil() * 500;
  return CalcResult(
    headlineLabel: 'Patungan per orang',
    headlineValue: formatRupiah(perOrang),
    headlineCaption: totalOrang > 1
        ? 'Dibagi $totalOrang orang termasuk ongkir'
        : 'Tambahkan jumlah teman agar bisa dibagi',
    rows: [
      CalcRow.money(label: 'Harga barang', amount: harga, color: brandDeep),
      CalcRow.money(
        label: 'Ongkir / biaya tambahan',
        amount: ongkir,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Total biaya',
        amount: totalBiaya,
        color: inkGreen,
      ),
      CalcRow.money(
        label: 'Patungan per orang',
        amount: perOrang,
        color: successGreen,
        caption: 'Bulatkan jadi ${formatRupiah(dibulatkan)} agar gampang',
      ),
    ],
    tips: const [
      'Catat siapa saja yang sudah bayar supaya tidak ada yang lupa.',
      'Bulatkan ke atas untuk dana cadangan ongkir atau packing.',
    ],
  );
}

CalcResult _computeRasioJajan(CalcInputs inputs) {
  final jajan = inputs.money('jajan');
  final tabungan = inputs.money('tabungan');
  final total = jajan + tabungan;
  final rasioJajan = total <= 0 ? 0.0 : jajan / total * 100;
  final rasioTabungan = total <= 0 ? 0.0 : tabungan / total * 100;
  final sehat = rasioTabungan >= 20;
  return CalcResult(
    headlineLabel: 'Rasio jajan bulan ini',
    headlineValue: formatPercent(rasioJajan),
    headlineCaption: sehat
        ? 'Mantap! Porsi tabunganmu sudah sehat.'
        : 'Ayo naikkan porsi tabungan minimal 20%.',
    rows: [
      CalcRow.money(
        label: 'Total jajan bulan ini',
        amount: jajan,
        color: warningOrange,
        caption: formatPercent(rasioJajan),
      ),
      CalcRow.money(
        label: 'Total tabungan bulan ini',
        amount: tabungan,
        color: successGreen,
        caption: formatPercent(rasioTabungan),
      ),
      CalcRow.money(
        label: 'Total uang yang diatur',
        amount: total,
        color: brandDeep,
      ),
    ],
    slices: total <= 0
        ? const <CalcSlice>[]
        : [
            CalcSlice(label: 'Jajan', value: jajan, color: warningOrange),
            CalcSlice(label: 'Tabungan', value: tabungan, color: successGreen),
          ],
    tips: const [
      'Rasio jajan di bawah 30% biasanya lebih aman untuk pelajar.',
      'Kalau jajan lebih besar dari tabungan, kurangi satu jajan mingguan.',
    ],
  );
}

