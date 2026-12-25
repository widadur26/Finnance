import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/period_resolver.dart';

/// Status filter periode global (dipakai Dashboard & Riwayat).
class PeriodFilterState {
  PeriodFilterState({
    this.mode = PeriodMode.month,
    DateTime? anchor,
  }) : anchor = anchor ?? DateTime.now();

  final PeriodMode mode;
  final DateTime anchor;

  PeriodRange get range => PeriodResolver.resolve(mode, anchor);

  PeriodFilterState copyWith({PeriodMode? mode, DateTime? anchor}) =>
      PeriodFilterState(
        mode: mode ?? this.mode,
        anchor: anchor ?? this.anchor,
      );
}

class PeriodFilterNotifier extends Notifier<PeriodFilterState> {
  @override
  PeriodFilterState build() => PeriodFilterState();

  void setMode(PeriodMode mode) {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode);
  }

  void shift(int delta) {
    state = state.copyWith(
      anchor: PeriodResolver.shift(state.mode, state.anchor, delta).anchor,
    );
  }

  void goToday() {
    final now = DateTime.now();
    if (state.anchor.year == now.year &&
        state.anchor.month == now.month &&
        state.anchor.day == now.day) {
      return;
    }
    state = state.copyWith(anchor: now);
  }
}

final periodFilterProvider =
    NotifierProvider<PeriodFilterNotifier, PeriodFilterState>(
  PeriodFilterNotifier.new,
);

/// Rentang waktu aktif hasil filter.
final periodRangeProvider = Provider<PeriodRange>(
  (ref) => ref.watch(periodFilterProvider).range,
);
