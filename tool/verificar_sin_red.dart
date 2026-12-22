// Falla si la app declara o arrastra paquetes de red, analítica, publicidad o nube.
//
// Uso: dart run tool/verificar_sin_red.dart
//
// Revisa que el código propio (lib/) no use clases de red de dart:io (HttpClient, Socket…), las
// dependencias directas de pubspec.yaml (incluidas las de desarrollo) y todo el árbol de
// dependencias de ejecución (lo que termina dentro del .exe). Las dependencias transitivas de
// herramientas de desarrollo (por ejemplo, build_runner usa http) no se empaquetan y se permiten.
//
// Si un paquete prohibido llega de forma transitiva, se revisa el código fuente (lib/) de las
// dependencias de ejecución: falla solo si alguna lo importa de verdad. Un paquete declarado pero
// nunca importado no llega al .exe (el compilador descarta el código sin uso) y se informa como
// aviso. Caso conocido: file_selector_platform_interface declara http sin usarlo.
import 'dart:convert';
import 'dart:io';

/// Paquetes prohibidos por nombre exacto.
const paquetesProhibidos = {
  'http',
  'http2',
  'dio',
  'web_socket',
  'web_socket_channel',
  'grpc',
  'socket_io_client',
  'connectivity_plus',
  'google_mobile_ads',
  'supabase',
  'supabase_flutter',
  'appwrite',
  'amplify_flutter',
};

/// Paquetes prohibidos por prefijo (familias de SDKs de nube, analítica o reporte de errores).
const prefijosProhibidos = [
  'firebase_',
  'cloud_',
  'sentry',
  'amplitude',
  'mixpanel',
  'posthog',
  'segment_',
  'datadog',
  'bugsnag',
  'google_analytics',
  'facebook_',
];

bool esProhibido(String paquete) =>
    paquetesProhibidos.contains(paquete) || prefijosProhibidos.any(paquete.startsWith);

/// Resultado de la revisión: los problemas hacen fallar el script; los avisos, no.
class Revision {
  const Revision(this.problemas, this.avisos);

  final List<String> problemas;
  final List<String> avisos;
}

/// Indica si el código de [paquete] importa [prohibido].
typedef Importa = bool Function(String paquete, String prohibido);

/// Recibe la salida de `dart pub deps --json` y revisa el árbol de dependencias.
Revision revisarDependencias(Map<String, Object?> deps, Importa importa) {
  final paquetes = <String, Map<String, Object?>>{
    for (final p in (deps['packages']! as List<Object?>).cast<Map<String, Object?>>())
      p['name']! as String: p,
  };
  final raiz = paquetes[deps['root']! as String]!;
  List<String> lista(Map<String, Object?> p, String clave) =>
      ((p[clave] as List<Object?>?) ?? const []).cast<String>();

  final problemas = <String>[];
  for (final directo in [...lista(raiz, 'directDependencies'), ...lista(raiz, 'devDependencies')]) {
    if (esProhibido(directo)) {
      problemas.add('pubspec.yaml declara «$directo».');
    }
  }

  // Cierre de dependencias de ejecución.
  final visitados = <String>{};
  final pendientes = [...lista(raiz, 'directDependencies')];
  while (pendientes.isNotEmpty) {
    final actual = pendientes.removeLast();
    if (!visitados.add(actual)) {
      continue;
    }
    final paquete = paquetes[actual];
    if (paquete == null) {
      continue;
    }
    pendientes.addAll(lista(paquete, 'dependencies'));
  }
  final avisos = <String>[];
  final directas = lista(raiz, 'directDependencies');
  final limpios = visitados.where((p) => !esProhibido(p)).toList();
  for (final p in visitados.where(esProhibido)) {
    if (directas.contains(p)) {
      continue;
    }
    final usuarios = limpios.where((u) => importa(u, p)).toList()..sort();
    if (usuarios.isEmpty) {
      avisos.add('«$p» está declarado por otra dependencia, pero ningún código lo importa.');
    } else {
      problemas.add('La app usa «$p» a través de: ${usuarios.join(', ')}.');
    }
  }
  return Revision(problemas..sort(), avisos..sort());
}

/// Lee `.dart_tool/package_config.json` y busca `package:<prohibido>/` en el lib/ de cada paquete.
Importa importaSegunCodigoFuente(String raizProyecto) {
  final config = jsonDecode(
    File('$raizProyecto/.dart_tool/package_config.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final base = Uri.directory('$raizProyecto/.dart_tool/');
  final carpetas = <String, Directory>{
    for (final p in (config['packages']! as List<Object?>).cast<Map<String, Object?>>())
      p['name']! as String: Directory.fromUri(
        base.resolve(p['rootUri']! as String).resolve(p['packageUri'] as String? ?? 'lib/'),
      ),
  };
  return (paquete, prohibido) {
    final carpeta = carpetas[paquete];
    if (carpeta == null || !carpeta.existsSync()) {
      return false;
    }
    final patron = RegExp('[\'"]package:${RegExp.escape(prohibido)}/');
    return carpeta
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .any((f) => patron.hasMatch(f.readAsStringSync()));
  };
}

/// Clases de `dart:io` que abren conexiones. El código propio (`lib/`) no puede usarlas.
final clasesDeRed = RegExp(
  r'\b(HttpClient|HttpServer|HttpOverrides|Socket|SecureSocket|RawSocket|ServerSocket|'
  r'RawDatagramSocket|WebSocket)\b',
);

/// Usos de red directos (sin paquetes) en el código de la app: `archivo:línea: texto`.
List<String> redEnCodigoPropio(Directory lib) => [
  for (final archivo in lib.listSync(recursive: true).whereType<File>())
    if (archivo.path.endsWith('.dart'))
      for (final (i, linea) in archivo.readAsLinesSync().indexed)
        if (!linea.trimLeft().startsWith('//') && clasesDeRed.hasMatch(linea))
          '${archivo.path}:${i + 1}: ${linea.trim()}',
];

Future<void> main() async {
  final directos = redEnCodigoPropio(Directory('lib'));
  if (directos.isNotEmpty) {
    stderr.writeln('FALLA: el código de la app usa red de dart:io.');
    directos.forEach(stderr.writeln);
    exit(1);
  }
  final proceso = await Process.run('dart', ['pub', 'deps', '--json'], runInShell: true);
  if (proceso.exitCode != 0) {
    stderr.writeln('No se pudo leer el árbol de dependencias:\n${proceso.stderr}');
    exit(2);
  }
  final salida = proceso.stdout as String;
  final json = jsonDecode(salida.substring(salida.indexOf('{'))) as Map<String, Object?>;
  final revision = revisarDependencias(json, importaSegunCodigoFuente(Directory.current.path));
  for (final aviso in revision.avisos) {
    stdout.writeln('Aviso: $aviso');
  }
  if (revision.problemas.isEmpty) {
    stdout.writeln('OK: sin código de red, analítica, publicidad ni nube.');
    return;
  }
  stderr.writeln('FALLA: JJ Wallet v1 no puede contener código de red.');
  revision.problemas.forEach(stderr.writeln);
  exit(1);
}
