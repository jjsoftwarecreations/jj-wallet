# Abre la demostración ya empaquetada, entra con su contraseña y guarda una captura de cada paso.
#
# Uso: tool\demo\abrir.ps1 -Carpeta JJ_Wallet_demo -Capturas capturas

param(
    [Parameter(Mandatory)][string]$Carpeta,
    [Parameter(Mandatory)][string]$Capturas
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
New-Item -ItemType Directory -Force $Capturas | Out-Null

function Capturar($nombre) {
    $app.Refresh()
    if ($app.HasExited) { throw "La app se cerró sola, con código $($app.ExitCode)." }
    $area = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $imagen = [System.Drawing.Bitmap]::new($area.Width, $area.Height)
    $lienzo = [System.Drawing.Graphics]::FromImage($imagen)
    $lienzo.CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size)
    $lienzo.Dispose()
    $imagen.Save((Join-Path (Resolve-Path $Capturas) "$nombre.png"))
    $imagen
}

# Qué parte de la pantalla cambió entre dos capturas, en porcentaje.
function Comparar($antes, $despues) {
    $total = 0
    $distintos = 0
    for ($x = 0; $x -lt $antes.Width; $x += 8) {
        for ($y = 0; $y -lt $antes.Height; $y += 8) {
            $a = $antes.GetPixel($x, $y)
            $b = $despues.GetPixel($x, $y)
            $total++
            if ([Math]::Abs($a.R - $b.R) + [Math]::Abs($a.G - $b.G) + [Math]::Abs($a.B - $b.B) -gt 60) {
                $distintos++
            }
        }
    }
    [Math]::Round(100 * $distintos / $total, 1)
}

$app = Start-Process (Resolve-Path (Join-Path $Carpeta 'jj_wallet.exe')) -PassThru
for ($i = 0; $i -lt 60 -and $app.MainWindowHandle -eq 0; $i++) {
    Start-Sleep 1
    $app.Refresh()
}
if ($app.MainWindowHandle -eq 0) { throw 'La app no abrió su ventana en un minuto.' }
Start-Sleep 10
$entrada = Capturar '1-entrada'

$leeme = Get-Content (Join-Path $Carpeta 'LEEME_DEMO.txt') -Raw
if ($leeme -notmatch 'Contraseña:\s*(.+)') { throw 'LEEME_DEMO.txt no trae la contraseña.' }
[System.Windows.Forms.SendKeys]::SendWait($Matches[1].Trim() + '{ENTER}')
Start-Sleep 15
$inicio = Capturar '2-inicio'
Stop-Process -Id $app.Id

# Al entrar, el candado y su botón dan paso al Inicio: cambia buena parte de la pantalla.
$cambio = Comparar $entrada $inicio
Write-Host "Cambió el $cambio % de la pantalla."
if ($cambio -lt 3) { throw 'La app sigue en la pantalla de la contraseña.' }
