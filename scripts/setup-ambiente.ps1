#Requires -Version 5.1
<#
.SYNOPSIS
  Prepara uma maquina Windows (PC de casa ou laptop) para rodar o notas-app.

.DESCRIPTION
  Confere Node.js, Git e Android SDK; configura as variaveis de ambiente do
  Android (ANDROID_HOME, ANDROID_SDK_ROOT e o PATH com adb + emulator);
  instala as dependencias e roda o diagnostico do Expo.

  E seguro rodar quantas vezes quiser: nada e duplicado nem sobrescrito.

.PARAMETER SemInstalar
  Apenas confere/configura o ambiente, sem rodar "npm install".

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\setup-ambiente.ps1
#>
[CmdletBinding()]
param(
  [switch]$SemInstalar
)

$ErrorActionPreference = 'Stop'
$RaizProjeto = Split-Path -Parent $PSScriptRoot
$script:Falhas = 0

function Titulo { param([string]$Texto) Write-Host "`n=== $Texto ===" -ForegroundColor Cyan }
function Ok     { param([string]$Texto) Write-Host "  [ok]  $Texto" -ForegroundColor Green }
function Info   { param([string]$Texto) Write-Host "  [..]  $Texto" }
function Alerta { param([string]$Texto) Write-Host "  [!]   $Texto" -ForegroundColor Yellow }
function Erro   { param([string]$Texto) Write-Host "  [x]   $Texto" -ForegroundColor Red; $script:Falhas++ }

function Definir-VariavelUsuario {
  param([string]$Nome, [string]$Valor)
  $atual = [Environment]::GetEnvironmentVariable($Nome, 'User')
  if ($atual -eq $Valor) {
    Ok "$Nome ja esta correto"
    return
  }
  [Environment]::SetEnvironmentVariable($Nome, $Valor, 'User')
  Set-Item -Path "Env:$Nome" -Value $Valor
  Ok "$Nome definido como $Valor"
}

function Adicionar-AoPath {
  param([string]$Pasta)
  # Abre HKCU\Environment com acesso de escrita e le o PATH sem expandir
  # variaveis como %USERPROFILE% (senao elas seriam "congeladas" no valor).
  $chave = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
  try {
    $pathAtual = [string]$chave.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    $partes = @($pathAtual -split ';' | Where-Object { $_ -ne '' })

    if ($partes -contains $Pasta) {
      Ok "PATH ja contem $Pasta"
    }
    else {
      $novo = (@($partes) + $Pasta) -join ';'
      $chave.SetValue('Path', $novo, [Microsoft.Win32.RegistryValueKind]::ExpandString)
      Ok "PATH atualizado com $Pasta"
    }
  }
  finally { $chave.Close() }

  if (($env:PATH -split ';') -notcontains $Pasta) {
    $env:PATH = "$env:PATH;$Pasta"
  }
}

function Localizar-SdkAndroid {
  $candidatos = @()
  foreach ($c in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA 'Android\Sdk'))) {
    if ($c -and (Test-Path $c)) { $candidatos += (Resolve-Path $c).Path }
  }
  foreach ($c in $candidatos) {
    if (Test-Path (Join-Path $c 'platform-tools\adb.exe')) { return $c }
  }
  return $null
}

Write-Host 'notas-app - preparacao do ambiente de desenvolvimento' -ForegroundColor White
Write-Host "Projeto: $RaizProjeto"

# ---------------------------------------------------------------- 1. Node.js
Titulo '1/5  Node.js e npm'
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) {
  Erro 'Node.js nao encontrado. Instale a versao LTS em https://nodejs.org (reinicie o terminal depois).'
}
else {
  $versaoNode = (& node --version).Trim().TrimStart('v')
  $maior = [int](($versaoNode -split '\.')[0])
  if ($maior -ge 20) { Ok "Node v$versaoNode" }
  else { Erro "Node v$versaoNode e antigo. O projeto espera v20 ou superior (https://nodejs.org)." }
}

if (Get-Command npm -ErrorAction SilentlyContinue) {
  Ok "npm $((& npm --version).Trim())"
}
else {
  Erro 'npm nao encontrado (vem junto com o Node.js).'
}

# -------------------------------------------------------------------- 2. Git
Titulo '2/5  Git'
if (Get-Command git -ErrorAction SilentlyContinue) {
  Ok "git $((& git --version) -replace 'git version ','')"
}
else {
  Erro 'Git nao encontrado. Instale em https://git-scm.com/download/win'
}

# ------------------------------------------------------------ 3. Android SDK
Titulo '3/5  Android SDK e emulador'
$sdk = Localizar-SdkAndroid

if (-not $sdk) {
  Erro 'Android SDK nao encontrado.'
  Info 'Instale o Android Studio (https://developer.android.com/studio) e, no assistente,'
  Info 'marque "Android Virtual Device". Depois rode este script de novo.'
}
else {
  Ok "SDK em $sdk"
  Definir-VariavelUsuario -Nome 'ANDROID_HOME' -Valor $sdk
  Definir-VariavelUsuario -Nome 'ANDROID_SDK_ROOT' -Valor $sdk
  Adicionar-AoPath -Pasta (Join-Path $sdk 'platform-tools')
  Adicionar-AoPath -Pasta (Join-Path $sdk 'emulator')

  $emulator = Join-Path $sdk 'emulator\emulator.exe'
  if (Test-Path $emulator) {
    $avds = @(& $emulator -list-avds 2>$null | Where-Object { $_ })
    if ($avds.Count -eq 0) {
      Alerta 'Nenhum emulador (AVD) criado ainda.'
      Info 'Abra o Android Studio > More Actions > Virtual Device Manager > "+"'
      Info 'Escolha um "Pixel" recente e a imagem "Android 36" (Google Play / x86_64).'
      Info 'Detalhes em ESTUDO.md > "Trabalhar nos dois computadores".'
    }
    else {
      Ok "Emuladores disponiveis: $($avds -join ', ')"
    }
  }
  else {
    Alerta 'Android Emulator nao instalado.'
    Info 'Android Studio > Settings > Languages & Frameworks > Android SDK > SDK Tools'
    Info 'e marque "Android Emulator" + "Android SDK Platform-Tools".'
  }
}

# -------------------------------------------------------- 4. Dependencias npm
Titulo '4/5  Dependencias do projeto'
if ($SemInstalar) {
  Alerta 'Pulado por causa do parametro -SemInstalar.'
}
else {
  Push-Location $RaizProjeto
  try {
    Info 'npm install (pode levar um minuto)...'
    & npm install --no-audit --no-fund
    if ($LASTEXITCODE -eq 0) { Ok 'Dependencias instaladas.' }
    else { Erro "npm install terminou com codigo $LASTEXITCODE." }
  }
  finally { Pop-Location }
}

# ---------------------------------------------------------- 5. Expo doctor
Titulo '5/5  Diagnostico do Expo'
Push-Location $RaizProjeto
try {
  & npx expo-doctor
  if ($LASTEXITCODE -eq 0) {
    Ok 'Nenhum problema encontrado.'
  }
  else {
    Alerta 'O Expo apontou pendencias acima.'
    Info 'Para alinhar as versoes: npx expo install --fix'
  }
}
finally { Pop-Location }

# ------------------------------------------------------------------ Resumo
Titulo 'Resumo'
if ($script:Falhas -eq 0) {
  Write-Host '  Ambiente pronto!' -ForegroundColor Green
}
else {
  Write-Host "  $script:Falhas item(ns) precisam de atencao (veja os [x] acima)." -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'Como trabalhar daqui pra frente:' -ForegroundColor White
Write-Host '  1) git pull                      # baixar o que mudou na outra maquina'
Write-Host '  2) npm run emulador              # liga o emulador + abre o app'
Write-Host '  3) editar -> Ctrl+S -> ver a mudanca na hora (Fast Refresh)'
Write-Host '  4) git add . ; git commit -m "..." ; git push    # enviar pra outra maquina'
Write-Host ''

if ($script:Falhas -gt 0) { exit 1 }
