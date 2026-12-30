import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../format/months.dart';

final _log = Logger('SelectedMonth');

/// Luna afișată în tab-urile cu date pe lună (Cheltuieli, Venituri). E **comună**: schimbată
/// într-un tab, se vede și în celălalt. Se păstrează cât timp aplicația e deschisă.
class SelectedMonth extends Notifier<YearMonth> {
  @override
  YearMonth build() => YearMonth.current();

  void previous() => select(state.shift(-1));

  void next() => select(state.shift(1));

  void select(YearMonth month) {
    if (month == state) return;
    _log.fine('Luna aleasă: $month');
    state = month;
  }
}

final selectedMonthProvider = NotifierProvider<SelectedMonth, YearMonth>(
  SelectedMonth.new,
);
