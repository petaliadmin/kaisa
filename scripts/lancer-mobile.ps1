<#
.SYNOPSIS
  Lance l'app mobile Kaïsa en local (Windows).

.DESCRIPTION
  Vérifie Git et Flutter, prépare apps/mobile (dossiers android/ et web/),
  installe les paquets, lance les tests puis démarre l'app sur le premier
  appareil disponible : téléphone Android branché, émulateur, sinon Chrome.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\lancer-mobile.ps1
  powershell -ExecutionPolicy Bypass -File .\scripts\lancer-mobile.ps1 -Emulateur
  powershell -ExecutionPolicy Bypass -File .\scripts\lancer-mobile.ps1 -Appareil chrome
  powershell -ExecutionPolicy Bypass -File .\scripts\lancer-mobile.ps1 -SansTests
#>
param(
  [string]$Appareil = "",
  [switch]$Emulateur,
  [switch]$SansTests
)

# "Continue" : sous Windows PowerShell 5.1, "Stop" transforme les messages
# de Flutter sur stderr en erreurs bloquantes. On vérifie $LASTEXITCODE à la place.
$ErrorActionPreference = "Continue"
function Etape([string]$Message) { Write-Host "`n==> $Message" -ForegroundColor Green }
function Erreur([string]$Message) { Write-Host "`n$Message" -ForegroundColor Red; exit 1 }

$Racine = Split-Path -Parent $PSScriptRoot
$Mobile = Join-Path $Racine "apps\mobile"
if (-not (Test-Path (Join-Path $Mobile "pubspec.yaml"))) {
  Erreur "apps\mobile\pubspec.yaml introuvable. Lancez ce script depuis le dépôt kaisa (branche feat/app-mobile-lot-1)."
}

Etape "Vérification de Git et de Flutter"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Erreur "Git est introuvable. Installez-le : https://git-scm.com/download/win"
}
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Erreur ("Flutter est introuvable dans le PATH.`n" +
          "Installation : https://docs.flutter.dev/get-started/install/windows`n" +
          "Puis rouvrez PowerShell et relancez ce script.")
}
flutter --version
if ($LASTEXITCODE -ne 0) { Erreur "Flutter ne répond pas." }

Set-Location $Mobile

Etape "Préparation du projet (android/ et web/, une seule fois)"
if (-not (Test-Path "android") -or -not (Test-Path "web")) {
  # Ne remplace aucun fichier existant : lib/ et test/ restent intacts.
  flutter create . --org sn.kaisa --project-name kaisa_mobile --platforms android,web
  if ($LASTEXITCODE -ne 0) { Erreur "flutter create a échoué." }
  $Manifeste = "android\app\src\main\AndroidManifest.xml"
  if (Test-Path $Manifeste) {
    $Texte = [System.IO.File]::ReadAllText((Resolve-Path $Manifeste))
    $Texte = $Texte.Replace('android:label="kaisa_mobile"', 'android:label="Kaïsa"')
    [System.IO.File]::WriteAllText((Resolve-Path $Manifeste), $Texte, (New-Object System.Text.UTF8Encoding($false)))
  }
} else {
  Write-Host "Déjà prêt."
}

Etape "Installation des paquets"
flutter pub get
if ($LASTEXITCODE -ne 0) { Erreur "flutter pub get a échoué." }

if (-not $SansTests) {
  Etape "Tests"
  flutter test
  if ($LASTEXITCODE -ne 0) {
    Erreur "Des tests échouent. Copiez la sortie ci-dessus pour correction, ou relancez avec -SansTests."
  }
}

Etape "Choix de l'appareil"
function Get-AndroidDevice([bool]$EmulateurSeulement) {
  $Liste = flutter devices --machine 2>$null | Out-String
  try {
    $Tous = @($Liste | ConvertFrom-Json) | Where-Object { $_.targetPlatform -like "android*" }
    if ($EmulateurSeulement) { $Tous = $Tous | Where-Object { $_.id -like "emulator-*" } }
    return $Tous | Select-Object -First 1
  } catch { return $null }
}

# « flutter emulators » n'a pas de sortie JSON : on lit les lignes
# « id • nom • fabricant • android » et on garde le premier identifiant.
function Get-EmulatorId {
  $Sortie = flutter emulators 2>$null | Out-String
  foreach ($Ligne in ($Sortie -split "`r?`n")) {
    if ($Ligne -match '^\s*([A-Za-z0-9_.\-]+)\s.*\bandroid\s*$') { return $Matches[1] }
  }
  return $null
}

if ($Appareil -eq "") {
  $Android = Get-AndroidDevice $Emulateur.IsPresent
  if ($Android) {
    $Appareil = $Android.id
    Write-Host "Android trouvé : $($Android.name)"
  } else {
    $EmuId = Get-EmulatorId
    if (-not $EmuId) {
      Write-Host "Aucun émulateur Android : création de « kaisa_pixel »…"
      flutter emulators --create --name kaisa_pixel
      $EmuId = Get-EmulatorId
    }
    if ($EmuId) {
      Write-Host "Démarrage de l'émulateur $EmuId… (30 à 120 s au premier lancement)"
      flutter emulators --launch $EmuId
      for ($i = 0; $i -lt 36 -and $Appareil -eq ""; $i++) {
        Start-Sleep -Seconds 5
        $Pret = Get-AndroidDevice $true
        if ($Pret) { $Appareil = $Pret.id }
      }
    }
    if ($Appareil -eq "") {
      if ($Emulateur) {
        Erreur ("Impossible de démarrer un émulateur.`n" +
                "Ouvrez Android Studio > Device Manager > Create Virtual Device (Pixel, image Android récente),`n" +
                "démarrez-le, puis relancez ce script. Diagnostic : flutter doctor")
      }
      Write-Host "Aucun Android disponible : lancement dans Chrome (aperçu)." -ForegroundColor Yellow
      $Appareil = "chrome"
    }
  }
}

Etape "Lancement de Kaïsa sur $Appareil"
Write-Host "Compte de démo : « J'ai déjà un compte », code 1234. Touche r = recharger, q = quitter."
flutter run -d $Appareil
