import 'dart:async';

/// Gabungkan dua stream ala `combineLatest` tanpa paket tambahan.
///
/// Emit nilai gabungan setiap kali salah satu stream menghasilkan nilai
/// baru, setelah masing-masing stream pernah menghasilkan minimal satu
/// nilai. Dipakai untuk menggabungkan baris tabel + agregat saldo agar
/// UI reaktif terhadap perubahan transaksi maupun akun.
Stream<R> combineLatest2<A, B, R>(
  Stream<A> first,
  Stream<B> second,
  R Function(A a, B b) combine,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? subA;
  StreamSubscription<B>? subB;
  A? latestA;
  B? latestB;
  var hasA = false;
  var hasB = false;

  void emit() {
    if (hasA && hasB) {
      controller.add(combine(latestA as A, latestB as B));
    }
  }

  controller = StreamController<R>(
    onListen: () {
      subA = first.listen((value) {
        latestA = value;
        hasA = true;
        emit();
      });
      subB = second.listen((value) {
        latestB = value;
        hasB = true;
        emit();
      });
    },
    onCancel: () async {
      await subA?.cancel();
      await subB?.cancel();
    },
  );

  return controller.stream;
}
