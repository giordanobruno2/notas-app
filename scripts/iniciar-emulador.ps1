#Requires -Version 5.1
<#
.SYNOPSIS
  Liga o emulador Android (se ainda nao estiver ligado) e abre o notas-app nele.

.DESCRIPTION
  Um comando so, igual nos dois computadores:
    1. encontra o Android SDK (mesma logica do setup-ambiente.ps1)
    2. sobe o emulador e espera o Android terminar de ligar
    3. roda "npx expo start --android" (Metro + Fast Refresh)

  Deixe esta janela aberta: e o servidor de desenvolvimento.
  Pare com Ctrl+C.

.PARAMETER NomeAvd
  Nome do emulador a usar (ex.: Pixel_9a). Sem isso, usa o Pixel_9a se existir,
  senao o primeiro emulador da lista.

.PARAMETER SemExpo
  Apenas liga o emulador, sem iniciar o Expo.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\iniciar-emulador.ps1
  powershell -ExecutionPolicy Bypass -File scripts\iniciar-emulador.ps1 -NomeAvd Medium_Phone_API_36.1
#>
[CmdletBinding()]
param(
  [string]$NomeAvd,
  [switch]$SemExpo
)

$ErrorActionPreference = 'Stop'
$RaizProjeto = Split-Path -Parent $PSScriptRoot

function Ok     { param([string]$Texto) Write-Host "  [ok]  $Texto" -ForegroundColor Green }
function Info   { param([string]$Texto) Write-Host "  [..]  $Texto" }
function Alerta { param([string]$Texto) Write-Host "  [!]   $Texto" -ForegroundColor Yellow }
function Erro   { param([string]$Texto) Write-Host "  [x]   $Texto" -ForegroundColor Red }

function Liberar-PortaMetro {
  $conn = Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $conn) { return $true }

  $proc = Get-CimInstance Win32_Process -Filter "ProcessId=$($conn.OwningProcess)" -ErrorAction SilentlyContinue
  if (-not ($proc -and $proc.Name -eq 'node.exe')) {
    Erro "A porta 8081 esta em uso pelo processo '$($proc.Name)' (PID $($conn.OwningProcess))."
    Info 'Feche esse programa e rode de novo (ou: npx expo start --port 8083).'
    return $false
  }

  Alerta "Porta 8081 ocupada por um Expo/Metro antigo (PID $($conn.OwningProcess)). Encerrando..."
  Stop-Process -Id $conn.OwningProcess -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 2

  if (Get-NetTCPConnection -LocalPort 8081 -State Listen -ErrorAction SilentlyContinue) {
    Erro 'Nao consegui liberar a porta 8081. Feche a outra janela do Expo e tente de novo.'
    return $false
  }
  Ok 'Porta 8081 liberada.'
  return $true
}

function Localizar-SdkAndroid {
  foreach ($c in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA 'Android\Sdk'))) {
    if ($c -and (Test-Path (Join-Path $c 'platform-tools\adb.exe'))) { return (Resolve-Path $c).Path }
  }
  return $null
}

$sdk = Localizar-SdkAndroid
if (-not $sdk) {
  Erro 'Android SDK nao encontrado. Rode primeiro: npm run setup'
  exit 1
}

$adb = Join-Path $sdk 'platform-tools\adb.exe'
$emulator = Join-Path $sdk 'emulator\emulator.exe'
if (-not (Test-Path $emulator)) {
  Erro "Emulador nao encontrado em $emulator. Instale o 'Android Emulator' no SDK Manager."
  exit 1
}

# O Expo CLI usa essas variaveis para achar o emulador.
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk

function Get-EmuladorLigado {
  try {
    $linhas = @(& $adb devices 2>$null)
    return [bool]($linhas | Where-Object { $_ -match '^emulator-\d+\s+device' })
  }
  catch { return $false }
}

if (Get-EmuladorLigado) {
  Ok 'Emulador ja esta ligado.'
}
else {
  $disponiveis = @(& $emulator -list-avds 2>$null | Where-Object { $_ })
  if ($disponiveis.Count -eq 0) {
    Erro 'Nenhum emulador (AVD) criado ainda.'
    Info 'Abra o Android Studio > More Actions > Virtual Device Manager > "+"'
    Info 'e crie um com a imagem "Android 36" (Google Play / x86_64).'
    exit 1
  }

  $escolhido = $NomeAvd
  if (-not $escolhido) {
    if ($disponiveis -contains 'Pixel_9a') { $escolhido = 'Pixel_9a' }
    else { $escolhido = $disponiveis[0] }
  }
  if ($disponiveis -notcontains $escolhido) {
    Erro "Emulador '$escolhido' nao existe. Disponiveis: $($disponiveis -join ', ')"
    exit 1
  }

  Info "Ligando o emulador '$escolhido'..."
  Start-Process -FilePath $emulator -ArgumentList @('-avd', $escolhido)

  Info 'Aguardando o Android terminar de ligar (ate 4 minutos)...'
  $limite = (Get-Date).AddSeconds(240)
  do {
    Start-Sleep -Seconds 3
    $boot = ''
    try { $boot = (@(& $adb shell getprop sys.boot_completed 2>$null) -join '').Trim() } catch { }
  } while ($boot -ne '1' -and (Get-Date) -lt $limite)

  if ($boot -eq '1') { Ok 'Emulador pronto.' }
  else { Alerta 'Demorou mais que o normal. Vou seguir assim mesmo.' }
}

if ($SemExpo) {
  Ok 'Emulador ligado. (Expo nao iniciado por causa de -SemExpo)'
  exit 0
}

# Antes de subir: se sobrou um Metro antigo na 8081, o CLI pergunta "usar 8082?".
# Como o tunel adb aponta para a 8081, aceitar a 8082 quebraria tudo. Entao
# liberamos a porta primeiro.
if (-not (Liberar-PortaMetro)) { exit 1 }

# O emulador muitas vezes NAO alcanca o IP da rede local do PC (firewall/roteamento),
# o que deixa o app preso em "Bundling ...%". O tunel do adb resolve isso de forma
# confiavel: o "localhost:8081" do emulador passa a apontar para o PC.
Info 'Criando tunel adb (emulador -> PC na porta 8081)...'
& $adb reverse tcp:8081 tcp:8081 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) { Ok 'Tunel pronto (adb reverse tcp:8081).' }
else { Alerta 'Nao consegui criar o tunel adb; vou tentar pela rede local mesmo.' }

# Fecha o Expo Go para ele reabrir com conexao NOVA. Sem isso, um app que ficou
# aberto de uma sessao anterior pode seguir "falando" com o servidor antigo, e
# entao voce salva o arquivo e nada muda (parece que o Fast Refresh quebrou).
& $adb shell am force-stop host.exp.exponent 2>&1 | Out-Null
Info 'App fechado, para reabrir ja conectado a este servidor.'

Push-Location $RaizProjeto
try {
  Write-Host ''
  Info 'Iniciando o Expo (deixe esta janela aberta; Ctrl+C para parar)...'
  Write-Host ''
  & npx expo start --localhost --android
}
finally { Pop-Location }
