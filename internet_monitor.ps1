# ============================
#   Мониторинг интернета + Toast
# ============================

chcp 65001 > $null

Write-Host "Создаю рабочую папку..." -ForegroundColor Cyan
$PSDIR = "$env:USERPROFILE\Documents\NetToast"
if (!(Test-Path $PSDIR)) { New-Item -ItemType Directory -Path $PSDIR | Out-Null }

# ============================
#   Создаём toast.ps1
# ============================

$toastScript = @'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]

$xml = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent(
    [Windows.UI.Notifications.ToastTemplateType]::ToastText02
)

$xml.GetElementsByTagName("text").Item(0).AppendChild($xml.CreateTextNode($args[0])) > $null
$xml.GetElementsByTagName("text").Item(1).AppendChild($xml.CreateTextNode($args[1])) > $null

$doc = New-Object Windows.Data.Xml.Dom.XmlDocument
$doc.LoadXml($xml.GetXml())

$toast = [Windows.UI.Notifications.ToastNotification]::new($doc)
$notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("PowerShell")
$notifier.Show($toast)
'@

Set-Content -Path "$PSDIR\toast.ps1" -Value $toastScript -Encoding UTF8

Write-Host "toast.ps1 создан." -ForegroundColor Green
Write-Host ""
Write-Host "==============================="
Write-Host "   МОНИТОРИНГ ИНТЕРНЕТА ЗАПУЩЕН"
Write-Host "==============================="
Write-Host ""
Write-Host "Окно НЕ закроется. Для выхода нажми CTRL+C."
Write-Host ""

# ============================
#   Бесконечный цикл
# ============================

while ($true) {

    $ping = Test-Connection -Count 1 -Quiet 8.8.8.8

    if (-not $ping) {
        Write-Host "[$(Get-Date)] [!] Интернет пропал" -ForegroundColor Red
        powershell -ExecutionPolicy Bypass -File "$PSDIR\toast.ps1" "Интернет пропал" "Связь потеряна"
    }
    else {
        Write-Host "[$(Get-Date)] [+] Интернет есть" -ForegroundColor Green
    }

    Start-Sleep -Seconds 5
}
