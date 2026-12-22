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
    $area = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $imagen = [System.Drawing.Bitmap]::new($area.Width, $area.Height)
    $lienzo = [System.Drawing.Graphics]::FromImage($imagen)
    $lienzo.CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size)
    $imagen.Save((Join-Path (Resolve-Path $Capturas) "$nombre.png"))
    $lienzo.Dispose()
    $imagen.Dispose()
}

function Comprobar {
    $app.Refresh()
    if ($app.HasExited) { throw "La app se cerró sola, con código $($app.ExitCode)." }
}

$app = Start-Process (Resolve-Path (Join-Path $Carpeta 'jj_wallet.exe')) -PassThru
for ($i = 0; $i -lt 60 -and $app.MainWindowHandle -eq 0; $i++) {
    Start-Sleep 1
    Comprobar
}
if ($app.MainWindowHandle -eq 0) { throw 'La app no abrió su ventana en un minuto.' }
Start-Sleep 8
Capturar '1-entrada'

$leeme = Get-Content (Join-Path $Carpeta 'LEEME_DEMO.txt') -Raw
if ($leeme -notmatch 'Contraseña:\s*(.+)') { throw 'LEEME_DEMO.txt no trae la contraseña.' }
[void](New-Object -ComObject WScript.Shell).AppActivate($app.Id)
Start-Sleep 1
[System.Windows.Forms.SendKeys]::SendWait($Matches[1].Trim() + '{ENTER}')
Start-Sleep 15
Comprobar
Capturar '2-inicio'
Stop-Process -Id $app.Id
Write-Host 'La demostración abre y acepta su contraseña.'
