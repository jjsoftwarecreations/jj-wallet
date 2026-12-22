import 'package:jj_wallet/seguridad/inactividad.dart';
import 'package:test/test.dart';

void main() {
  test('vence al cumplir el límite sin actividad y la actividad lo reinicia', () {
    var ahora = DateTime(2026, 9, 28, 12);
    final vigilante = VigilanteInactividad(limite: const Duration(minutes: 5), reloj: () => ahora);

    ahora = ahora.add(const Duration(minutes: 4, seconds: 59));
    expect(vigilante.vencido, isFalse);

    vigilante.registrarActividad();
    ahora = ahora.add(const Duration(minutes: 4));
    expect(vigilante.vencido, isFalse);

    ahora = ahora.add(const Duration(minutes: 1));
    expect(vigilante.vencido, isTrue);
  });

  test('cambiar el límite aplica de inmediato', () {
    var ahora = DateTime(2026, 9, 28, 12);
    final vigilante = VigilanteInactividad(limite: const Duration(minutes: 30), reloj: () => ahora);
    ahora = ahora.add(const Duration(minutes: 2));
    expect(vigilante.vencido, isFalse);
    vigilante.limite = const Duration(minutes: 1);
    expect(vigilante.vencido, isTrue);
  });
}
