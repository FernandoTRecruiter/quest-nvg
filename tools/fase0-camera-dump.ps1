# Fase 0.3: le as capacidades das cameras do Quest 3 por adb, sem instalar app.
#
# Antes: modo desenvolvedor ligado, headset no cabo USB, "Permitir depuracao USB" aceito no headset.
# Uso:
#   powershell -ExecutionPolicy Bypass -File tools\fase0-camera-dump.ps1
#   powershell -ExecutionPolicy Bypass -File tools\fase0-camera-dump.ps1 -Adb "C:\caminho\platform-tools\adb.exe"
#
# Saida em testes\camera-dump\: o dump completo e um resumo com as chaves que importam.

param([string]$Adb = "adb")

$ErrorActionPreference = "Stop"

$pasta = Join-Path $PSScriptRoot "..\testes\camera-dump"
New-Item -ItemType Directory -Force $pasta | Out-Null
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$bruto = Join-Path $pasta "dumpsys_media_camera_$stamp.txt"
$resumo = Join-Path $pasta "resumo_$stamp.txt"

$lista = & $Adb devices
if (-not ($lista | Select-String -Pattern "\tdevice$")) {
    throw "Nenhum headset autorizado no adb. Confira o cabo, o modo desenvolvedor e o aviso de depuracao USB no headset."
}

& $Adb shell dumpsys media.camera | Out-File -Encoding utf8 $bruto

$chaves = @(
    "Number of camera devices",
    "Camera ID",
    "static information",
    "com.meta.extra_metadata",
    "android.request.availableCapabilities",
    "android.sensor.info.sensitivityRange",
    "android.sensor.info.exposureTimeRange",
    "android.sensor.maxAnalogSensitivity",
    "android.sensor.info.timestampSource",
    "android.control.aeAvailableModes",
    "android.control.aeAvailableTargetFpsRanges",
    "android.control.aeCompensationRange",
    "android.control.aeLockAvailable",
    "android.noiseReduction.availableNoiseReductionModes",
    "android.tonemap.availableToneMapModes",
    "android.lens.poseReference",
    "android.scaler.availableStreamConfigurations"
)
$padrao = ($chaves | ForEach-Object { [regex]::Escape($_) }) -join "|"

$achados = Select-String -Path $bruto -Pattern $padrao -Context 0, 2
& {
    foreach ($m in $achados) {
        "> " + $m.Line.Trim()
        foreach ($c in $m.Context.PostContext) { "      " + $c.Trim() }
    }
} | Out-File -Encoding utf8 $resumo

Write-Host "Dump completo: $bruto"
Write-Host "Resumo:        $resumo ($($achados.Count) chaves encontradas)"
if ($achados.Count -eq 0) {
    Write-Host "Nenhuma chave encontrada. Abra o dump completo: o formato pode ser diferente neste Horizon OS."
}
