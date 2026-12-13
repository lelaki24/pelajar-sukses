import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeTargetImpian(CalcInputs inputs) {
  final target = inputs.money('target');
  final awal = inputs.money('awal');
  final nabung = inputs.money('nabung');
  final frekuensi = inputs.choice('frekuensi');
  final perHari = frekuensi == 'Harian' ? nabung : nabung / 7;
  final kurang = target - awal;
  final sisaTarget = kurang < 0 ? 0.0 : kurang;
  final hari = perHari <= 0 ? 0 : (sisaTarget / perHari).ceil();
  final sekarang = DateTime.now();
  final selesai = hari > 36500
      ? DateTime(sekarang.year + 100, sekarang.month, sekarang.day)
      : sekarang.add(Duration(days: hari));
  return CalcResult(
    headlineLabel: hari == 0 ? 'Target sudah tercapai!' : 'Perkiraan waktu',
    headlineValue: hari == 0 ? formatRupiah(target) : '$hari hari lagi',
    headlineCaption: hari == 0
        ? 'Dana impianmu sudah cukup. Selamat!'
        : 'Perkiraan tercapai ${dateFull.format(selesai)}',
    rows: [
      CalcRow.money(label: 'Harga target', amount: target, color: brandDeep),
      CalcRow.money(
        label: 'Dana yang sudah ada',
        amount: awal,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Sisa yang perlu dikumpulkan',
        amount: sisaTarget,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Nabung per hari',
        amount: perHari,
        color: successGreen,
      ),
      CalcRow.money(
        label: 'Nabung per minggu',
        amount: perHari * 7,
        color: accentPurple,
      ),
      CalcRow.text(
        label: 'Perkiraan tanggal selesai',
        text: hari == 0 ? 'Sudah siap dibeli' : dateShort.format(selesai),
        color: inkGreen,
      ),
    ],
    slices: sisaTarget > 0
        ? [
            if (awal > 0)
              CalcSlice(label: 'Dana awal', value: awal, color: infoBlue),
            CalcSlice(
              label: 'Perlu dikumpulkan',
              value: sisaTarget,
              color: warningOrange,
            ),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Sisihkan nabung harian tepat setelah dapat uang saku.',
      'Kalau target terlalu jauh, tambah nominal nabung per hari.',
    ],
  );
}

CalcResult _computeDanaDarurat(CalcInputs inputs) {
  final wajib = inputs.money('wajib');
  final bulan = inputs.integer('bulan');
  final target = wajib * bulan;
  return CalcResult(
    headlineLabel: 'Target dana darurat $bulan bulan',
    headlineValue: formatRupiah(target),
    headlineCaption: '$bulan × pengeluaran wajib ${formatRupiah(wajib)}',
    rows: [
      CalcRow.money(
        label: 'Pengeluaran wajib per bulan',
        amount: wajib,
        color: brandDeep,
      ),
      CalcRow.money(
        label: 'Dana darurat 3 bulan',
        amount: wajib * 3,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Dana darurat 6 bulan',
        amount: wajib * 6,
        color: successGreen,
      ),
      CalcRow.money(
        label: 'Dana darurat 12 bulan',
        amount: wajib * 12,
        color: accentPurple,
      ),
      CalcRow.money(
        label: 'Target pilihanmu ($bulan bulan)',
        amount: target,
        color: warningOrange,
      ),
    ],
    tips: const [
      'Dana darurat disimpan terpisah dari uang jajan harian.',
      'Mulai dari 3 bulan dulu, lalu naikkan ke 6 bulan.',
    ],
  );
}

CalcResult _computeTargetBarang(CalcInputs inputs) {
  final harga = inputs.money('harga');
  final awal = inputs.money('awal');
  final perBulan = inputs.money('nabung');
  final kurang = harga - awal;
  final sisaTarget = kurang < 0 ? 0.0 : kurang;
  final bulan = perBulan <= 0 ? 0 : (sisaTarget / perBulan).ceil();
  final sekarang = DateTime.now();
  final selesai = bulan > 1200
      ? DateTime(sekarang.year + 100, sekarang.month)
      : DateTime(sekarang.year, sekarang.month + bulan);
  return CalcResult(
    headlineLabel: bulan == 0 ? 'Sudah bisa dibeli!' : 'Waktu menabung',
    headlineValue: bulan == 0 ? formatRupiah(harga) : '$bulan bulan lagi',
    headlineCaption: bulan == 0
        ? 'Dana kamu sudah cukup untuk barang ini.'
        : 'Perkiraan siap sekitar ${monthLabel(selesai)}',
    rows: [
      CalcRow.money(
        label: 'Harga barang impian',
        amount: harga,
        color: brandDeep,
      ),
      CalcRow.money(label: 'Dana sekarang', amount: awal, color: infoBlue),
      CalcRow.money(
        label: 'Sisa target',
        amount: sisaTarget,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Nabung per bulan',
        amount: perBulan,
        color: successGreen,
      ),
      CalcRow.text(
        label: 'Perkiraan selesai',
        text: bulan == 0 ? 'Bisa dibeli sekarang' : monthLabel(selesai),
        color: inkGreen,
      ),
    ],
    tips: const [
      'Bandingkan harga di beberapa tempat sebelum membeli.',
      'Jangan pakai uang makan untuk mengejar barang impian.',
    ],
  );
}

CalcResult _computeProyeksiTabungan(CalcInputs inputs) {
  final perBulan = inputs.money('nabung');
  final bulan = inputs.integer('bulan');
  final awal = inputs.money('awal');
  final totalBulan = bulan <= 0 ? 1 : bulan;
  final totalSetoran = perBulan * totalBulan;
  final saldo = awal + totalSetoran;
  return CalcResult(
    headlineLabel: 'Saldo setelah $totalBulan bulan',
    headlineValue: formatRupiah(saldo),
    headlineCaption: 'Dengan menabung ${formatRupiah(perBulan)} per bulan',
    rows: [
      CalcRow.money(label: 'Dana awal', amount: awal, color: infoBlue),
      CalcRow.money(
        label: 'Total setoran',
        amount: totalSetoran,
        color: successGreen,
      ),
      CalcRow.money(label: 'Saldo akhir', amount: saldo, color: brandDeep),
    ],
    slices: saldo > 0
        ? [
            if (awal > 0)
              CalcSlice(label: 'Dana awal', value: awal, color: infoBlue),
            CalcSlice(
              label: 'Setoran rutin',
              value: totalSetoran,
              color: successGreen,
            ),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Konsisten menabung lebih penting daripada nominal besar sekali.',
      'Naikkan setoran 10% setiap kali uang saku bertambah.',
    ],
  );
}

const List<CalculatorDefinition> tabunganDefinitions = [
  CalculatorDefinition(
    id: 'target_tabungan_impian',
    title: 'Target Tabungan Impian',
    description: 'Hitung lama menabung harian/mingguan dan tanggal selesai.',
    category: CalculatorCategory.tabungan,
    icon: Icons.flag,
    color: successGreen,
    fields: [
      CalcField(
        key: 'target',
        label: 'Harga target impian',
        hint: 'Rp 1.500.000',
      ),
      CalcField(
        key: 'awal',
        label: 'Dana yang sudah ada',
        hint: 'Rp 0',
        optional: true,
      ),
      CalcField(
        key: 'nabung',
        label: 'Nabung per periode',
        hint: 'Rp 10.000',
      ),
      CalcField(
        key: 'frekuensi',
        label: 'Frekuensi menabung',
        kind: CalcFieldKind.choice,
        initialChoice: 'Harian',
        choices: [
          CalcChoice('Harian', 'Harian'),
          CalcChoice('Mingguan', 'Mingguan'),
        ],
      ),
    ],
    compute: _computeTargetImpian,
  ),
  CalculatorDefinition(
    id: 'dana_darurat',
    title: 'Dana Darurat Pelajar',
    description: 'Siapkan dana aman 3 bulan atau 6 bulan pengeluaran wajib.',
    category: CalculatorCategory.tabungan,
    icon: Icons.shield,
    color: infoBlue,
    fields: [
      CalcField(
        key: 'wajib',
        label: 'Pengeluaran wajib per bulan',
        hint: 'Rp 300.000',
      ),
      CalcField(
        key: 'bulan',
        label: 'Lama dana darurat',
        kind: CalcFieldKind.choice,
        initialChoice: '3',
        choices: [
          CalcChoice('3', '3 bulan'),
          CalcChoice('6', '6 bulan'),
          CalcChoice('12', '12 bulan'),
        ],
      ),
    ],
    compute: _computeDanaDarurat,
  ),
  CalculatorDefinition(
    id: 'target_beli_barang',
    title: 'Target Gadget / Buku / Sepatu',
    description: 'Rencanakan pembelian barang impian dengan nabung bulanan.',
    category: CalculatorCategory.tabungan,
    icon: Icons.shopping_bag,
    color: accentPurple,
    fields: [
      CalcField(
        key: 'harga',
        label: 'Harga barang impian',
        hint: 'Rp 800.000',
      ),
      CalcField(
        key: 'awal',
        label: 'Dana yang sudah ada',
        hint: 'Rp 0',
        optional: true,
      ),
      CalcField(
        key: 'nabung',
        label: 'Nabung per bulan',
        hint: 'Rp 100.000',
      ),
    ],
    compute: _computeTargetBarang,
  ),
  CalculatorDefinition(
    id: 'proyeksi_tabungan',
    title: 'Proyeksi Tabungan Rutin',
    description: 'Lihat saldo tabungan setelah beberapa bulan rutin nabung.',
    category: CalculatorCategory.tabungan,
    icon: Icons.trending_up,
    color: brandDeep,
    fields: [
      CalcField(
        key: 'nabung',
        label: 'Nabung per bulan',
        hint: 'Rp 100.000',
      ),
      CalcField(
        key: 'bulan',
        label: 'Lama menabung (bulan)',
        kind: CalcFieldKind.integer,
        initialValue: 6,
        hint: '6',
      ),
      CalcField(
        key: 'awal',
        label: 'Dana awal',
        hint: 'Rp 0',
        optional: true,
      ),
    ],
    compute: _computeProyeksiTabungan,
  ),
];


