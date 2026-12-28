import 'package:embim_apps/models/pemesanan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('membaca seluruh status pemesanan dari nilai enum database', () {
    expect(
      StatusPemesanan.dariDb('terkonfirmasi'),
      StatusPemesanan.terkonfirmasi,
    );
    expect(
      StatusPemesanan.dariDb('berlangsung'),
      StatusPemesanan.berlangsung,
    );
    expect(StatusPemesanan.dariDb('selesai'), StatusPemesanan.selesai);
    expect(StatusPemesanan.dariDb('dibatalkan'), StatusPemesanan.dibatalkan);
  });
}
