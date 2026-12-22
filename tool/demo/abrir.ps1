# Abre la demostración ya empaquetada, entra con su contraseña y guarda una captura de cada paso.
#
# Uso: tool\demo\abrir.ps1 -Carpeta JJ_Wallet_demo -Capturas capturas

param(
    [Parameter(Mandatory)][string]$Carpeta,
    [Parameter(Mandatory)][string]$Capturas
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes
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

# Espera a que la ventana muestre `texto`. La lee como un lector de pantalla.
function Esperar($texto, $segundos = 60) {
    $leido = @()
    for ($i = 0; $i -lt $segundos; $i++) {
        Start-Sleep 1
        $app.Refresh()
        if ($app.HasExited) { throw "La app se cerró sola, con código $($app.ExitCode)." }
        if ($app.MainWindowHandle -eq 0) { continue }
        $ventana = [System.Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)
        $partes = $ventana.FindAll('Descendants', [System.Windows.Automation.Condition]::TrueCondition)
        $leido = @($partes | ForEach-Object { $_.Current.Name })
        if ($leido -like "*$texto*") { return }
    }
    Capturar 'fallo'
    throw "No apareció «$texto». Se leía: $($leido -join ' | ')"
}

$app = Start-Process (Resolve-Path (Join-Path $Carpeta 'jj_wallet.exe')) -PassThru
Esperar 'Contraseña maestra'
Capturar '1-entrada'

$leeme = Get-Content (Join-Path $Carpeta 'LEEME_DEMO.txt') -Raw
if ($leeme -notmatch 'Contraseña:\s*(.+)') { throw 'LEEME_DEMO.txt no trae la contraseña.' }
[System.Windows.Forms.SendKeys]::SendWait($Matches[1].Trim() + '{ENTER}')
Esperar 'Gastaste este mes'
Start-Sleep 3
Capturar '2-inicio'
Stop-Process -Id $app.Id
Write-Host 'La demostración abre y acepta su contraseña.'
