import 'package:flutter/material.dart';

import '../../utils/formatters.dart';
import '../../utils/theme.dart';
import '../calc_engine.dart';

CalcResult _computeUntungJualan(CalcInputs inputs) {
  final omzet = inputs.money('omzet');
  final modal = inputs.money('modal');
  final biaya = inputs.money('biaya');
  final laba = omzet - modal - biaya;
  final margin = omzet <= 0 ? 0.0 : laba / omzet * 100;
  return CalcResult(
    headlineLabel: 'Untung bersih',
    headlineValue: formatRupiah(laba),
    headlineCaption:
        'Margin ${formatPercent(margin)} dari omzet ${formatRupiah(omzet)}',
    rows: [
      CalcRow.money(label: 'Omzet penjualan', amount: omzet, color: brandDeep),
      CalcRow.money(label: 'Modal bahan', amount: modal, color: warningOrange),
      CalcRow.money(
        label: 'Biaya operasional',
        amount: biaya,
        color: errorRed,
      ),
      CalcRow.money(
        label: 'Untung bersih',
        amount: laba,
        color: laba >= 0 ? successGreen : errorRed,
      ),
    ],
    slices: laba > 0
        ? [
            CalcSlice(label: 'Modal', value: modal, color: warningOrange),
            if (biaya > 0)
              CalcSlice(label: 'Biaya', value: biaya, color: errorRed),
            CalcSlice(label: 'Untung', value: laba, color: successGreen),
          ]
        : const <CalcSlice>[],
    tips: const [
      'Pisahkan uang kas usaha dari uang jajan pribadi.',
      'Kalau untung negatif, evaluasi harga jual dan biaya bahan.',
    ],
  );
}

CalcResult _computeBep(CalcInputs inputs) {
  final tetap = inputs.money('tetap');
  final harga = inputs.money('harga');
  final variabel = inputs.money('variabel');
  final kontribusi = harga - variabel;
  final unit = kontribusi <= 0 ? 0 : (tetap / kontribusi).ceil();
  final omzetBep = unit * harga;
  return CalcResult(
    headlineLabel: 'Break-even point',
    headlineValue: kontribusi <= 0 ? 'Belum bisa BEP' : '$unit porsi',
    headlineCaption: kontribusi <= 0
        ? 'Harga jual harus lebih besar dari biaya variabel per porsi.'
        : 'Omzet minimal ${formatRupiah(omzetBep)} agar tidak rugi',
    rows: [
      CalcRow.money(
        label: 'Biaya tetap',
        amount: tetap,
        color: brandDeep,
      ),
      CalcRow.money(
        label: 'Harga jual per porsi',
        amount: harga,
        color: infoBlue,
      ),
      CalcRow.money(
        label: 'Biaya variabel per porsi',
        amount: variabel,
        color: warningOrange,
      ),
      CalcRow.money(
        label: 'Margin kontribusi per porsi',
        amount: kontribusi,
        color: kontribusi > 0 ? successGreen : errorRed,
      ),
      CalcRow.money(
        label: 'Omzet saat BEP',
        amount: omzetBep,
        color: accentPurple,
      ),
    ],
    tips: const [
      'BEP adalah jumlah jualan minimum supaya modal kembali.',
      'Naikkan harga atau tekan biaya bahan untuk BEP lebih cepat.',
    ],
  );
}

const List<CalculatorDefinition> usahaDefinitions = [
  CalculatorDefinition(
    id: 'untung_jualan',
    title: 'Untung Bersih Jualan Kecil',
    description: 'Hitung laba dari omzet dikurangi modal dan biaya.',
    category: CalculatorCategory.usaha,
    icon: Icons.storefront,
    color: successGreen,
    fields: [
      CalcField(key: 'omzet', label: 'Omzet penjualan', hint: 'Rp 500.000'),
      CalcField(key: 'modal', label: 'Modal bahan', hint: 'Rp 250.000'),
      CalcField(
        key: 'biaya',
        label: 'Biaya operasional',
        hint: 'Rp 50.000',
        optional: true,
      ),
    ],
    compute: _computeUntungJualan,
  ),
  CalculatorDefinition(
    id: 'bep_jualan',
    title: 'Break-Even Point (BEP)',
    description: 'Hitung jumlah porsi agar jualan snack / jasa tidak rugi.',
    category: CalculatorCategory.usaha,
    icon: Icons.calculate,
    color: warningOrange,
    fields: [
      CalcField(
        key: 'tetap',
        label: 'Biaya tetap (sewa, alat)',
        hint: 'Rp 100.000',
      ),
      CalcField(key: 'harga', label: 'Harga jual per porsi', hint: 'Rp 10.000'),
      CalcField(
        key: 'variabel',
        label: 'Biaya variabel per porsi',
        hint: 'Rp 4.000',
      ),
    ],
    compute: _computeBep,
  ),
];
