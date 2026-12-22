const _sinTilde = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// Texto para comparar: minúsculas, sin tildes ni diéresis, sin espacios sobrantes.
/// `'  Vehículo '` → `'vehiculo'`.
String normalizarBusqueda(String texto) {
  final minusculas = texto.trim().toLowerCase();
  final salida = StringBuffer();
  for (final caracter in minusculas.split('')) {
    salida.write(_sinTilde[caracter] ?? caracter);
  }
  return salida.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// `true` si [consulta] es el comienzo del nombre o de alguna de sus palabras, sin importar
/// mayúsculas ni tildes: «gas» → Gasolina; «fami» → Minivan Familiar; «vehi» → Vehículo.
bool coincidePorPrefijo(String nombre, String consulta) {
  final c = normalizarBusqueda(consulta);
  if (c.isEmpty) {
    return false;
  }
  final n = normalizarBusqueda(nombre);
  return n.startsWith(c) || n.split(RegExp('[ ()/,.-]+')).any((palabra) => palabra.startsWith(c));
}

/// Ordena de modo que primero vayan los nombres que empiezan con la consulta y luego los que la
/// tienen al inicio de otra palabra; dentro de cada grupo se respeta el orden original.
List<T> ordenarPorCoincidencia<T>(List<T> opciones, String Function(T) nombre, String consulta) {
  final c = normalizarBusqueda(consulta);
  final alInicio = <T>[];
  final enPalabra = <T>[];
  for (final opcion in opciones) {
    final n = normalizarBusqueda(nombre(opcion));
    if (n.startsWith(c)) {
      alInicio.add(opcion);
    } else if (coincidePorPrefijo(nombre(opcion), consulta)) {
      enPalabra.add(opcion);
    }
  }
  return [...alInicio, ...enPalabra];
}
