# Empaqueta JJ Wallet como carpeta portable .zip (sin instalador).
#
# Uso (desde la raíz del proyecto):
#   powershell -ExecutionPolicy Bypass -File tool\empaquetar_windows.ps1
#   powershell -ExecutionPolicy Bypass -File tool\empaquetar_windows.ps1 -SinCompilar
#
# Resultado: dist\JJ_Wallet_v<versión>.zip con jj_wallet.exe, sus DLL, la carpeta data\,
# las DLL del runtime de Visual C++, LEEME.txt y MANUAL.txt. Nunca incluye una carpeta datos\.

param(
    [switch]$SinCompilar
)

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz

# 1. Versión desde pubspec.yaml (sin el número de compilación).
$lineaVersion = Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)' |
    Select-Object -First 1
if (-not $lineaVersion) { throw 'No se encontró la versión en pubspec.yaml.' }
$version = $lineaVersion.Matches[0].Groups[1].Value
$nombre = "JJ_Wallet_v$version"
Write-Host "Empaquetando $nombre"

# 2. Verificaciones y compilación en modo release.
if (-not $SinCompilar) {
    dart run tool/verificar_sin_red.dart
    if ($LASTEXITCODE -ne 0) { throw 'La verificación sin red falló.' }
    flutter build windows --release
    if ($LASTEXITCODE -ne 0) { throw 'La compilación falló.' }
}
$compilado = Join-Path $raiz 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $compilado 'jj_wallet.exe'))) {
    throw "No existe $compilado\jj_wallet.exe. Compila primero."
}

# 3. Carpeta de trabajo limpia en dist\.
$dist = Join-Path $raiz 'dist'
$destino = Join-Path $dist $nombre
$zip = Join-Path $dist "$nombre.zip"
New-Item -ItemType Directory -Force $dist | Out-Null
if (Test-Path $destino) { Remove-Item -Recurse -Force $destino }
if (Test-Path $zip) { Remove-Item -Force $zip }
New-Item -ItemType Directory $destino | Out-Null

# 4. Copia del compilado, excluyendo cualquier carpeta de datos creada al probar el exe.
Get-ChildItem $compilado | Where-Object { $_.Name -ne 'datos' } |
    Copy-Item -Destination $destino -Recurse

# 5. Runtime de Visual C++ para PCs sin Visual Studio.
$dllsRuntime = 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll'
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$origenRuntime = $null
if (Test-Path $vswhere) {
    $vs = & $vswhere -latest -products * -property installationPath
    $origenRuntime = Get-ChildItem (Join-Path $vs 'VC\Redist\MSVC') -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending |
        ForEach-Object { Get-ChildItem (Join-Path $_.FullName 'x64') -Directory -Filter 'Microsoft.VC*.CRT' -ErrorAction SilentlyContinue } |
        Where-Object { Test-Path (Join-Path $_.FullName 'vcruntime140_1.dll') } |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $origenRuntime) { $origenRuntime = Join-Path $env:SystemRoot 'System32' }
foreach ($dll in $dllsRuntime) {
    Copy-Item (Join-Path $origenRuntime $dll) -Destination $destino
}
Write-Host "Runtime de Visual C++ copiado desde $origenRuntime"

# 6. LEEME.txt
$leeme = @"
JJ Wallet v$version
JJ SOFTWARE CREATIONS - uso personal

CÓMO ABRIR
1. Descomprime este archivo en una carpeta donde puedas escribir (por ejemplo, Documentos o una
   memoria USB). No lo abras desde dentro del .zip.
2. Abre jj_wallet.exe. No necesita instalación ni internet.
3. Si Windows muestra «Windows protegió su PC» (SmartScreen), elige «Más información» y luego
   «Ejecutar de todas formas». Aparece porque la app no está firmada; solo pasa la primera vez.
4. La primera vez crearás tu contraseña maestra y recibirás una clave de recuperación.
   Imprímela y guárdala fuera de la PC: sin la contraseña ni la clave nadie puede abrir tus datos.

TUS DATOS
- Se guardan cifrados en la subcarpeta datos\, junto a jj_wallet.exe.
- No pongas la carpeta datos\ en OneDrive, Google Drive o Dropbox si la abres en dos PCs:
  si ambas la usan a la vez, los datos pueden dañarse. JJ Wallet avisa si detecta que la
  carpeta ya está abierta, pero la sincronización en la nube puede mezclar versiones.
- Solo puedes usar JJ Wallet en un equipo a la vez con la misma carpeta datos\.

RESPALDOS
- En Ajustes > «Crear respaldo» se guarda un archivo .jjwallet cifrado. Hazlo al menos una vez
  por semana y guarda una copia fuera de esta PC (una USB, por ejemplo). El Inicio te lo
  recuerda.
- Para restaurar: en la pantalla de entrada (o la de bienvenida en una carpeta nueva) elige
  «Restaurar un respaldo» y usa la contraseña que tenía el respaldo o su clave de recuperación.
  Lo que hubiera en datos\ no se borra: queda en datos\antes_de_restaurar_<fecha>\.
- «Exportar movimientos a CSV» crea un archivo para Excel que NO está cifrado.

CÓMO ACTUALIZAR A UNA VERSIÓN NUEVA
1. Cierra JJ Wallet y crea antes un respaldo.
2. Descomprime la versión nueva en una carpeta aparte.
3. Copia la carpeta datos\ de la versión anterior dentro de la carpeta nueva (junto al nuevo
   jj_wallet.exe). No reemplaces ni borres nunca la carpeta datos\ con una vacía.
4. Abre el nuevo jj_wallet.exe. Si la base necesita actualizarse, antes se guarda una copia
   automática en datos\respaldos_auto\.
"@
$utf8ConBom = New-Object System.Text.UTF8Encoding($true)
[System.IO.File]::WriteAllText((Join-Path $destino 'LEEME.txt'), ($leeme -replace "`r?`n", "`r`n"), $utf8ConBom)

# 7. Manual de uso (docs\manual_usuario.md) como texto que se abre con el Bloc de notas.
$manual = Get-Content -Raw -Encoding UTF8 (Join-Path $raiz 'docs\manual_usuario.md')
[System.IO.File]::WriteAllText((Join-Path $destino 'MANUAL.txt'), ($manual -replace "`r?`n", "`r`n"), $utf8ConBom)

# 8. Comprimir.
Compress-Archive -Path $destino -DestinationPath $zip
$tamano = [math]::Round((Get-Item $zip).Length / 1MB, 1)
Write-Host "Listo: $zip ($tamano MB)"
