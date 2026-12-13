import 'calc_engine.dart';
import 'definitions/anggaran_definitions.dart';
import 'definitions/dana_definitions.dart';
import 'definitions/jajan_definitions.dart';
import 'definitions/makan_definitions.dart';
import 'definitions/tabungan_definitions.dart';
import 'definitions/uang_saku_definitions.dart';
import 'definitions/usaha_definitions.dart';

/// Katalog lengkap 22 rumus keuangan pelajar.
const List<CalculatorDefinition> calculatorCatalog = [
  ...uangSakuDefinitions,
  ...tabunganDefinitions,
  ...danaDefinitions,
  ...jajanDefinitions,
  ...diskonDefinitions,
  ...makanDefinitions,
  ...anggaranDefinitions,
  ...usahaDefinitions,
];
