# Decisiones técnicas

Lo que se eligió, por qué y qué se midió. Las secciones citadas son de la
[especificación](especificacion.md).

## Cifrado y llaves

**SQLite3MultipleCiphers en modo SQLCipher 4.** Es el camino que recomienda Drift y conserva el
formato de archivo de SQLCipher. Se usa una llave cruda de 32 bytes, sin la derivación interna: abrir
la base tarda 7 ms en vez de 117, y la única derivación es la de la app.

**Argon2id en Dart puro.** Con 64 MiB y 3 iteraciones tarda unos 0,47 s compilado, así que no hizo
falta una biblioteca nativa. Al configurar se mide el equipo y se ajustan las iteraciones; una sola
medición daba saltos de hasta 2,5 s y con la mediana de tres quedó estable. La implementación
coincide con el vector oficial.

**Cada sobre lleva su uso como dato autenticado.** El sobre de la contraseña no se puede poner en el
lugar del de recuperación.

**La clave de recuperación tiene verificación.** Usa Base32 de Crockford, sin letras ambiguas, y dos
caracteres de control: un error de copia se detecta antes de gastar tiempo en Argon2id. No hay botón
para copiarla, porque el historial del portapapeles la guardaría.

**Nada se escribe hasta confirmar la clave.** Primero se crea la base y al final el archivo de
llaves. Si algo falla antes, la carpeta sigue sin configurar.

## Dinero y fechas

**Centavos enteros en todas partes.** Los productos intermedios van en `BigInt`, para que un saldo
grande por una tasa y por días no se desborde. Una prueba falla si aparece `double` en `core`.

**Fechas en UTC.** Un cambio de hora no suma ni resta un día.

**UUID v7 con contador.** El orden de los identificadores es el de creación, aunque caigan en el
mismo milisegundo o el reloj retroceda.

## Datos

**Restricciones en la base, no solo en la app.** Los tipos, formatos de fecha y montos se validan con
`CHECK`. Los índices únicos ignoran lo borrado, así que se puede volver a crear lo que se borró.

**Semillas con id fijo.** Se insertan con `INSERT OR IGNORE`: ejecutarlas otra vez no duplica, no
deshace cambios ni revive lo borrado.

**El saldo se calcula, no se guarda.** Toda cuenta sigue la misma regla: la de origen pierde el monto
y la de destino lo gana. Con eso funcionan igual gastos, tarjetas, aportes y pagos de capital.

**Un fallo que enseñó algo.** Drift reutiliza las consultas en vivo que tienen el mismo SQL sin mirar
qué tablas observan, y los saldos dejaron de actualizarse. Ahora el SQL incluye el nombre de las
tablas y una prueba lo vigila.

## Préstamo

**La tabla del banco manda.** Los bancos dan cuotas de gracia, mueven los vencimientos que caen en
fin de semana y cobran por días reales. La app compara cuota por cuota, marca las diferencias y usa
la del banco.

**Importar perdona el formato, no los errores.** Se limpian símbolos, separadores de miles, filas de
título y totales. En cambio, una fecha fuera de orden, un saldo que no baja con el capital o una
cuota mal sumada se muestran con su número de fila antes de guardar.

**Excel sin bibliotecas pesadas.** Un `.xlsx` es un zip con XML: se lee y se escribe con `archive` y
`xml`, sin red.

**La cuota que se debita de una cuenta personal son tres movimientos.** Un aporte al negocio, un
gasto por interés y seguros, y el pago de capital. La cuenta personal baja lo exacto, el negocio
muestra su costo real y «Deshacer» quita los tres.

## Tarjeta y presupuesto

**El gasto cuenta al comprar, no al pagar.** Diferir solo mueve los pagos. Los intereses se registran
cuando corta cada ciclo, no por adelantado.

**El semáforo usa aritmética entera.** 79,99 % es verde y 80 % es amarillo, sin errores de redondeo
en el borde.

## Análisis

**Se comparan tramos iguales.** Un mes en curso se compara con los mismos días del mes anterior, no
con el mes completo. Sin datos anteriores no se inventa una variación.

**Color estable por categoría.** Las seis con más gasto histórico tienen color propio. Al filtrar o
cambiar de fechas, una categoría no cambia de color.

**Las cifras se revisan con SQL escrito aparte.** `tool/demo/recorrido_test.dart` usa la app como una
persona y compara cada cifra en pantalla con una consulta independiente.

## Interfaz

**Un campo propio para los atajos.** En el del monto, «1» sería ambiguo: un dólar o el atajo 1.

**Sin fuentes empaquetadas.** El aspecto de terminal usa Cascadia Mono, que trae Windows, con
Consolas de respaldo.

**Los efectos se apagan.** Hay un interruptor en Ajustes, y se respeta «reducir movimiento» de
Windows.

## Rendimiento

El resumen carga en menos de 300 ms con 10.000 movimientos. La prueba se corre aparte:
`flutter test --tags rendimiento --run-skipped`.
