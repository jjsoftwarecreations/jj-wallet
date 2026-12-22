import 'package:jj_wallet/core/fechas.dart';
import 'package:test/test.dart';

void main() {
  group('Fecha', () {
    test('valida el día al construir', () {
      expect(Fecha(2028, 2, 29).dia, 29); // bisiesto
      expect(() => Fecha(2026, 2, 29), throwsArgumentError);
      expect(() => Fecha(2026, 4, 31), throwsArgumentError);
      expect(() => Fecha(2026, 13, 1), throwsArgumentError);
      expect(() => Fecha(2026, 1, 0), throwsArgumentError);
    });

    test('ajustada usa el último día si el mes es corto (corte 31)', () {
      expect(Fecha.ajustada(2026, 2, 31), Fecha(2026, 2, 28));
      expect(Fecha.ajustada(2028, 2, 31), Fecha(2028, 2, 29));
      expect(Fecha.ajustada(2026, 4, 31), Fecha(2026, 4, 30));
      expect(Fecha.ajustada(2026, 1, 31), Fecha(2026, 1, 31));
    });

    test('parsear y formato ISO de ida y vuelta', () {
      final fecha = Fecha.parsear('2026-09-28').valorOLanzar;
      expect(fecha, Fecha(2026, 9, 28));
      expect(fecha.iso, '2026-09-28');
      expect(fecha.toString(), '2026-09-28');
      for (final malo in [
        '2026-02-30',
        '2026-9-28',
        '28/09/2026',
        '',
        '2026-13-01',
        '0000-01-01',
      ]) {
        expect(Fecha.parsear(malo).errorONulo?.codigo, 'fecha_invalida', reason: malo);
      }
    });

    test('formatos para mostrar en español', () {
      expect(Fecha(2026, 9, 28).corta, '28/09/2026');
      expect(Fecha(2026, 9, 28).larga, 'lunes 28 de septiembre de 2026');
      expect(Fecha(2026, 10, 4).larga, 'domingo 4 de octubre de 2026');
    });

    test('sumar días cruza meses y años; ↑/↓ y semanas del registro', () {
      final base = Fecha(2026, 12, 31);
      expect(base.sumarDias(1), Fecha(2027, 1, 1));
      expect(base.sumarDias(-7), Fecha(2026, 12, 24));
      expect(Fecha(2026, 3, 1).sumarDias(-1), Fecha(2026, 2, 28));
    });

    test('sumar días no se desfasa con el cambio de hora', () {
      // Se calcula en UTC: 400 días seguidos siempre avanzan de uno en uno.
      var fecha = Fecha(2026, 1, 1);
      for (var i = 0; i < 400; i++) {
        final siguiente = fecha.sumarDias(1);
        expect(fecha.diasHasta(siguiente), 1);
        fecha = siguiente;
      }
      expect(fecha, Fecha(2027, 2, 5));
    });

    test('sumar meses conserva el día o usa el último del mes', () {
      expect(Fecha(2026, 1, 31).sumarMeses(1), Fecha(2026, 2, 28));
      expect(Fecha(2026, 1, 15).sumarMeses(12), Fecha(2027, 1, 15));
      expect(Fecha(2026, 3, 31).sumarMeses(-1), Fecha(2026, 2, 28));
    });

    test('días entre fechas (convención días reales)', () {
      expect(Fecha(2026, 1, 15).diasHasta(Fecha(2026, 2, 15)), 31);
      expect(Fecha(2026, 2, 15).diasHasta(Fecha(2026, 3, 15)), 28);
      expect(Fecha(2026, 3, 15).diasHasta(Fecha(2026, 2, 15)), -28);
    });

    test('comparaciones, periodo, día de la semana y fin de mes', () {
      final a = Fecha(2026, 9, 20);
      final b = Fecha(2026, 9, 21);
      expect(a.esAntesDe(b), isTrue);
      expect(b.esDespuesDe(a), isTrue);
      expect([b, a]..sort(), [a, b]);
      expect(Fecha(2025, 12, 31).compareTo(Fecha(2026, 1, 1)), lessThan(0));
      expect(a.periodo, Periodo(2026, 9));
      expect(Fecha(2026, 9, 28).diaDeSemana, DateTime.monday);
      expect(Fecha(2026, 9, 30).esUltimoDelMes, isTrue);
      expect(a.esUltimoDelMes, isFalse);
      expect(a.hashCode, Fecha(2026, 9, 20).hashCode);
    });

    test('hoy coincide con el reloj local', () {
      final ahora = DateTime.now();
      final hoy = Fecha.hoy();
      expect(hoy, Fecha(ahora.year, ahora.month, ahora.day));
    });
  });

  group('Periodo', () {
    test('valida, parsea y formatea', () {
      expect(() => Periodo(2026, 0), throwsArgumentError);
      expect(Periodo.parsear('2026-09').valorOLanzar, Periodo(2026, 9));
      expect(Periodo.parsear('2026-9').errorONulo?.codigo, 'periodo_invalido');
      expect(Periodo.parsear('2026-13').errorONulo?.codigo, 'periodo_invalido');
      expect(Periodo(2026, 9).iso, '2026-09');
      expect(Periodo(2026, 9).toString(), '2026-09');
      expect(Periodo(2026, 9).nombre, 'septiembre 2026');
    });

    test('siguiente, anterior y suma de meses cruzando años', () {
      expect(Periodo(2026, 12).siguiente, Periodo(2027, 1));
      expect(Periodo(2026, 1).anterior, Periodo(2025, 12));
      expect(Periodo(2026, 9).sumarMeses(-21), Periodo(2024, 12));
      expect(Periodo(2026, 9).sumarMeses(15), Periodo(2027, 12));
    });

    test('días, primer y último día, y día ajustado', () {
      expect(Periodo(2026, 2).diasEnMes, 28);
      expect(Periodo(2028, 2).diasEnMes, 29);
      expect(Periodo(2026, 9).primerDia, Fecha(2026, 9, 1));
      expect(Periodo(2026, 9).ultimoDia, Fecha(2026, 9, 30));
      expect(Periodo(2026, 2).dia(31), Fecha(2026, 2, 28));
    });

    test('meses entre periodos, contiene y orden', () {
      expect(Periodo(2026, 9).mesesHasta(Periodo(2027, 2)), 5);
      expect(Periodo(2027, 2).mesesHasta(Periodo(2026, 9)), -5);
      expect(Periodo(2026, 9).contiene(Fecha(2026, 9, 30)), isTrue);
      expect(Periodo(2026, 9).contiene(Fecha(2026, 10, 1)), isFalse);
      expect(Periodo(2025, 12).compareTo(Periodo(2026, 1)), lessThan(0));
      expect(Periodo(2026, 9).hashCode, Periodo(2026, 9).hashCode);
      expect(Periodo.actual(), Fecha.hoy().periodo);
    });
  });
}
