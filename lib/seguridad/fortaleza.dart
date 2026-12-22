/// Largo mínimo de la contraseña maestra (sección 7).
const largoMinimoContrasena = 12;

enum NivelFortaleza {
  insuficiente('No sirve'),
  debil('Débil'),
  aceptable('Aceptable'),
  buena('Buena'),
  muyBuena('Muy buena');

  const NivelFortaleza(this.etiqueta);

  final String etiqueta;
}

/// Evaluación de una contraseña para el indicador de fortaleza.
final class Fortaleza {
  const Fortaleza(this.nivel, this.consejo);

  final NivelFortaleza nivel;

  /// Qué hacer para mejorarla, o `null` si ya es muy buena.
  final String? consejo;

  /// Se acepta como contraseña maestra.
  bool get aceptable => nivel.index >= NivelFortaleza.debil.index;
}

/// Palabras y patrones que hacen predecible una contraseña larga.
const _comunes = [
  'contrasena',
  'contraseña',
  'password',
  'qwerty',
  'asdf',
  'zxcv',
  '123456',
  'abcdef',
  'iloveyou',
  'teamo',
  'jjwallet',
  'wallet',
  'admin',
  'ecuador',
];

/// Estima la fortaleza con reglas simples y transparentes. No es un medidor de entropía exacto;
/// solo evita lo evidente y premia el largo, que es lo que más protege con Argon2id.
Fortaleza evaluarFortaleza(String contrasena) {
  final largo = contrasena.runes.length;
  if (largo < largoMinimoContrasena) {
    return Fortaleza(
      NivelFortaleza.insuficiente,
      'Usa al menos $largoMinimoContrasena caracteres (llevas $largo).',
    );
  }
  final distintos = contrasena.runes.toSet().length;
  if (distintos <= 3 || _esSecuencia(contrasena)) {
    return const Fortaleza(
      NivelFortaleza.insuficiente,
      'Es demasiado repetitiva o sigue una secuencia. Prueba con una frase de varias palabras.',
    );
  }

  var puntos = switch (largo) {
    < 16 => 1,
    < 20 => 2,
    _ => 3,
  };
  final clases = [
    RegExp('[a-zñáéíóúü]'),
    RegExp('[A-ZÑÁÉÍÓÚÜ]'),
    RegExp('[0-9]'),
    RegExp(r'[^a-zA-Z0-9ñÑáéíóúüÁÉÍÓÚÜ]'),
  ].where((r) => r.hasMatch(contrasena)).length;
  if (clases >= 3) {
    puntos++;
  }
  final minusculas = contrasena.toLowerCase();
  final tieneComun = _comunes.any(minusculas.contains);
  if (tieneComun) {
    puntos--;
  }
  if (distintos < largo ~/ 3) {
    puntos--;
  }

  final nivel = NivelFortaleza.values[puntos.clamp(1, 4)];
  final consejo = switch (nivel) {
    _ when tieneComun => 'Evita palabras comunes como «password» o «123456».',
    NivelFortaleza.muyBuena => null,
    _ when largo < 20 =>
      'Una frase de 4 o 5 palabras la hace mucho más fuerte y fácil de recordar.',
    _ => 'Mezcla mayúsculas, números o símbolos para hacerla más fuerte.',
  };
  return Fortaleza(nivel, consejo);
}

/// `true` si todos los caracteres forman una secuencia ascendente o descendente
/// (`abcdefghijkl`, `987654321098`).
bool _esSecuencia(String texto) {
  final codigos = texto.toLowerCase().runes.toList();
  final pasos = {for (var i = 1; i < codigos.length; i++) codigos[i] - codigos[i - 1]};
  // Ascendente con vuelta de 9 a 0, o descendente con vuelta de 0 a 9.
  return pasos.every((p) => p == 1 || p == -9) || pasos.every((p) => p == -1 || p == 9);
}
