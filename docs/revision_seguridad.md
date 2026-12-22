# Revisión de seguridad · JJ Wallet v1.0.0

Revisión de la **sección 7 de la [especificación](especificacion.md)**, punto por punto, hecha al
cerrar la versión 1.0. Cada punto indica cómo se cumple, dónde está el código y qué lo demuestra.

**Evidencia ejecutada en esta revisión:**

```
flutter test test/seguridad test/datos/base_cifrada_test.dart test/datos/respaldo_test.dart \
  test/datos/migracion_test.dart test/datos/registro_tecnico_test.dart \
  test/funciones/flujos_acceso_test.dart test/funciones/respaldo_ui_test.dart
→ 00:14 +91: All tests passed!

dart run tool/verificar_sin_red.dart
→ OK: sin código de red, analítica, publicidad ni nube.

build\medir_kdf\bundle\bin\medir_kdf.exe   (compilado, en una PC de escritorio)
→ Calibración: Argon2id(m=65536KiB, t=7, p=1) → 840 ms
→ 5 derivaciones: [813, 824, 832, 835, 852] ms (mediana 832 ms)
```

Además, la suite completa (`flutter test`) pasa entera.

| # | Requisito | Estado |
|---|---|---|
| 1 | Llaves en dos niveles | ✔ |
| 2 | Argon2id calibrado | ✔ |
| 3 | Contraseña maestra y clave de recuperación | ✔ |
| 4 | Base cifrada con SQLCipher 4 (SQLite3MultipleCiphers) | ✔ |
| 5 | Nada sensible en disco ni en logs; llave a ceros al bloquear | ✔ |
| 6 | Bloqueo automático | ✔ |
| 7 | Archivo de bloqueo `.en_uso` | ✔ |
| 8 | Respaldo automático antes de migrar | ✔ |
| 9 | Respaldo manual `.jjwallet` y restauración | ✔ |
| 10 | Aviso al exportar CSV | ✔ |
| 11 | Sin código de red ni telemetría | ✔ |
| 12 | Errores humanos en español y registro técnico sin datos sensibles | ✔ |

---

### 1. Llaves en dos niveles
- **Cómo:** al configurar se genera una llave de datos aleatoria de 32 bytes que cifra la base. En
  `datos/llaves.json` va envuelta dos veces con AES-256-GCM: con una llave derivada de la
  contraseña y con otra derivada de la clave de recuperación. El uso de cada sobre va como dato
  autenticado. Cambiar la contraseña reescribe solo su sobre.
- **Código:** `lib/seguridad/archivo_llaves.dart`, `lib/seguridad/sesion.dart`.
- **Pruebas:** `archivo_llaves_test.dart` («el secreto correcto recupera la llave de datos», «un
  sobre usado en el lugar del otro no abre», «un sobre alterado no abre», «no guarda la contraseña,
  la clave ni la llave de datos en claro», «cambiar la contraseña conserva el sobre de
  recuperación»). `sesion_test.dart`: «cambiar contraseña no altera la base de datos y la nueva
  contraseña abre».

### 2. Argon2id
- **Cómo:** Argon2id (paquete `cryptography`, verificado con el vector oficial) con sal aleatoria
  de 16 bytes (`longitudSal`). Los parámetros van versionados junto a cada sal. La calibración parte
  de 64 MiB y 3 iteraciones y ajusta las iteraciones para rondar 0,8 s; no baja del mínimo OWASP.
- **Medido en una PC de escritorio:** 64 MiB, 7 iteraciones, paralelismo 1 → mediana de **832 ms** (franja
  pedida: 0,5 a 1,5 s).
- **Código:** `lib/seguridad/kdf.dart`, `tool/medir_kdf.dart`.
- **Pruebas:** `kdf_test.dart` (misma entrada → misma llave; otra sal → otra llave; calibración
  en equipos rápidos y lentos), `archivo_llaves_test.dart` («el archivo está
  versionado y guarda los parámetros de Argon2id»).

### 3. Contraseña maestra y clave de recuperación
- **Cómo:** la contraseña exige al menos 12 caracteres, con un indicador de fortaleza que penaliza
  repeticiones, secuencias y palabras comunes. La clave de recuperación tiene 128 bits en 7 grupos
  de 4 caracteres Base32, sin caracteres ambiguos y con verificación. Se muestra una sola vez y no
  se guarda. Se ofrece un `.txt` para imprimir: la especificación pide «PDF o texto» y el PDF exigiría otra
  dependencia. Para confirmar, la persona reescribe dos grupos elegidos al azar.
- **Código:** `lib/seguridad/fortaleza.dart`, `lib/seguridad/clave_recuperacion.dart`,
  `lib/funciones/configuracion_inicial/pantalla_configuracion.dart`.
- **Pruebas:** `fortaleza_test.dart` («menos de 12 caracteres no sirve…»), `clave_recuperacion_test.dart`
  («codifica los 128 bits…», «detecta claves incompletas y errores de copia», «toString no muestra
  la clave»), `sesion_test.dart` («preparar no escribe nada hasta confirmar la clave de
  recuperación»), `flujos_acceso_test.dart` («configuración inicial completa solo con la
  interfaz»).

### 4. Base cifrada
- **Cómo:** SQLite3MultipleCiphers en modo SQLCipher 4 con la llave cruda
  (`PRAGMA cipher = 'sqlcipher'`, `PRAGMA legacy = 4`, `PRAGMA key = "x'…'"`). Sin PBKDF2 interno:
  la única derivación es Argon2id.
- **Código:** `lib/datos/base/base_cifrada.dart`, `lib/datos/base/app_database.dart`.
- **Pruebas:** `base_cifrada_test.dart` («la biblioteca cargada tiene cifrado y usa el esquema
  sqlcipher», «el archivo no tiene cabecera SQLite ni texto en claro», «SQLite normal (sin llave)
  no puede leer la base», «una llave errónea es rechazada», «una base SQLite sin cifrar sí es
  legible (control de la prueba)»).

### 5. Nada sensible en disco ni en logs
- **Cómo:** la contraseña, la clave de recuperación y la llave nunca se escriben: solo viajan
  envueltas. La llave vive en un `Uint8List` que se llena con ceros al bloquear (mejor esfuerzo). El
  registro técnico solo recibe códigos de evento y enmascara todos los dígitos (ningún monto puede
  quedar).
- **Código:** `lib/seguridad/sesion.dart` (`SesionAbierta`, `fillRange(…, 0)`),
  `lib/datos/registro_tecnico.dart`.
- **Pruebas:** `sesion_test.dart` («ningún archivo de la carpeta contiene la contraseña ni la
  clave», «al bloquear, la base queda cerrada, la llave en ceros y la carpeta libre»).
  `flujos_acceso_test.dart`: tras una contraseña errónea, un desbloqueo y un bloqueo, ningún
  archivo de la carpeta de datos (incluidos los logs) contiene ninguna de las dos contraseñas.
  `registro_tecnico_test.dart` («ningún número llega al registro…»).

### 6. Bloqueo automático
- **Cómo:** a los 5 minutos sin teclado ni ratón (configurable de 1 a 30 en Ajustes). Al bloquear
  se cierra la base y se descarta la llave.
- **Código:** `lib/seguridad/inactividad.dart`, `lib/app/controlador_sesion.dart`,
  `lib/repositorios/repositorio_ajustes.dart` (mínimo 1, máximo 30, 5 por defecto).
- **Pruebas:** `inactividad_test.dart`, `flujos_acceso_test.dart` («bloqueo automático tras los
  minutos configurados sin actividad»), `sesion_test.dart` (base cerrada y llave en ceros).

### 7. Archivo de bloqueo `.en_uso`
- **Cómo:** `datos/.en_uso` guarda equipo, proceso, hora y latido, que se renueva cada 30 s. Si otro
  equipo o proceso tiene la carpeta abierta, se avisa y no se abre. Sin latido por más de 2 minutos,
  se ofrece tomar el control.
- **Código:** `lib/seguridad/archivo_en_uso.dart` (`intervaloLatido`, `bloqueoAbandonadoTras`).
- **Pruebas:** `archivo_en_uso_test.dart` (7 pruebas, incluidas «otro equipo con la carpeta abierta
  también bloquea» y «sin latido por más de 2 minutos queda abandonado»), `flujos_acceso_test.dart`
  («abrir la misma carpeta dos veces muestra el aviso»).

### 8. Respaldo automático antes de migrar
- **Cómo:** si la base es de una versión de esquema anterior, antes de migrar se copia a
  `datos/respaldos_auto/`; se conservan las 5 copias más recientes.
- **Código:** `lib/datos/respaldo.dart` (`respaldoAntesDeMigrar`, `respaldosAutomaticosConservados`).
- **Pruebas:** `respaldo_test.dart` («se crea al migrar y se conservan los 5 más recientes», «solo
  copia si la base es más vieja que la app»), `migracion_test.dart`.

### 9. Respaldo manual `.jjwallet`
- **Cómo:** un zip con una copia consistente de la base **aún cifrada** (`VACUUM INTO`; se verifica
  que la copia siga cifrada), `llaves.json` y un manifiesto (versión de la app, versión del esquema
  y fecha). Se restaura con la contraseña o con la clave de recuperación; lo que había se aparta, no
  se borra.
- **Código:** `lib/datos/respaldo.dart`, `lib/seguridad/sesion.dart` (`restaurar`).
- **Pruebas:** `respaldo_test.dart` (contenido del `.jjwallet`, restaurar con contraseña, con
  clave, sin ninguna de las dos, sobre datos existentes, respaldo dañado o de versión más nueva).

### 10. Exportación CSV con aviso
- **Cómo:** antes de exportar se muestra «Este archivo NO está cifrado. Cualquiera que lo abra verá
  tus finanzas».
- **Código:** `lib/datos/exportar_csv.dart` (`avisoCsvSinCifrar`),
  `lib/funciones/respaldo/acciones_respaldo.dart`.
- **Pruebas:** `respaldo_ui_test.dart` («exportar a CSV avisa que el archivo no está cifrado»).

### 11. Sin código de red
- **Cómo:** ninguna dependencia ni archivo del proyecto usa red, analítica, publicidad ni nube.
  `tool/verificar_sin_red.dart` falla en tres casos:
  - si una dependencia es `http`, `dio`, `web_socket_channel`, `grpc` o un SDK de analítica, nube o
    publicidad;
  - si una dependencia de ejecución importa uno de esos paquetes;
  - si el código de la app usa clases de red de `dart:io` (`HttpClient`, `Socket`, `WebSocket`…).

- **Evidencia:** «OK: sin código de red, analítica, publicidad ni nube». Queda un único aviso:
  `http` está declarado por `file_selector_platform_interface`, pero ningún código lo importa, así
  que no llega al `.exe`.

### 12. Errores humanos y registro técnico
- **Cómo:** los repositorios y motores devuelven errores de dominio con un mensaje en español; la
  interfaz los muestra tal cual y cualquier otro error como «Ocurrió un problema inesperado y no se
  completó la acción. No se modificó nada.», sin trazas.
  - **Registro técnico:** `datos/logs/jj_wallet.log` con el inicio
    (versión), los desbloqueos y sus fallos (solo el tipo de error), los bloqueos (manual o por
    inactividad), los respaldos, el cambio de contraseña y los errores no controlados (tipo,
    mensaje sin dígitos y pila).
  - **Rotación:** a los 256 KB, conservando 3 archivos anteriores. Si no se puede escribir, la app
    sigue igual.
- **Código:** `lib/compartido/seguridad_ui.dart` (`mensajeDeError`), `lib/core/resultado.dart`,
  `lib/datos/registro_tecnico.dart`, `lib/main.dart` (errores no controlados),
  `lib/app/controlador_sesion.dart` (eventos).
- **Pruebas:** `registro_tecnico_test.dart` (eventos, dígitos enmascarados, rotación, carpeta sin
  permiso de escritura) y `flujos_acceso_test.dart` (el registro anota el desbloqueo fallido, el
  desbloqueo y el bloqueo sin guardar lo que se escribió).
