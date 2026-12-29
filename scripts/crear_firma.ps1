# Crea la firma de publicacion de Android y android/key.properties.
# La contrasena se escribe aqui, oculta. No se muestra ni se pasa como argumento.
# Si la firma ya existe, comprueba su contrasena y solo reconstruye key.properties.
param(
  [Parameter(Mandatory = $true)][string]$Nombre,
  [Parameter(Mandatory = $true)][string]$Carpeta,
  [string]$Android = (Join-Path $PSScriptRoot '..\app_tutor_english\android'),
  # Solo para pruebas automaticas.
  [System.Security.SecureString]$Clave
)
$ErrorActionPreference = 'Stop'
$alias = 'release'

function Stop-Con([string]$mensaje) {
  Write-Host "`n$mensaje" -ForegroundColor Red
  exit 1
}

function ConvertTo-Texto([System.Security.SecureString]$segura) {
  $puntero = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($segura)
  try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($puntero) }
  finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($puntero) }
}

function Find-Keytool {
  $candidatos = @()
  if ($env:JAVA_HOME) { $candidatos += Join-Path $env:JAVA_HOME 'bin\keytool.exe' }
  $candidatos += Join-Path $env:ProgramFiles 'Android\Android Studio\jbr\bin\keytool.exe'
  $local = Join-Path $PSScriptRoot '..\app_tutor_english\.tooling'
  if (Test-Path -LiteralPath $local) {
    $candidatos += Get-ChildItem -LiteralPath $local -Recurse -Filter keytool.exe | ForEach-Object FullName
  }
  $enPath = Get-Command keytool -ErrorAction SilentlyContinue
  if ($enPath) { $candidatos += $enPath.Source }
  foreach ($ruta in $candidatos) { if (Test-Path -LiteralPath $ruta) { return $ruta } }
  Stop-Con 'No se encontro keytool. Instala un JDK 17 o posterior, o define JAVA_HOME.'
}

if ($Nombre -notmatch '^[A-Za-z0-9 .-]{2,60}$') { Stop-Con 'El nombre solo admite letras sin tilde, numeros, espacios, puntos y guiones.' }
$Android = (Resolve-Path -LiteralPath $Android).Path
$propiedades = Join-Path $Android 'key.properties'
if (Test-Path -LiteralPath $propiedades) { Stop-Con "Ya existe $propiedades. No se cambio nada." }
$keytool = Find-Keytool
New-Item -ItemType Directory -Force -Path $Carpeta | Out-Null
$Carpeta = (Resolve-Path -LiteralPath $Carpeta).Path
$almacen = Join-Path $Carpeta 'release.jks'
$existe = Test-Path -LiteralPath $almacen

Write-Host ''
if ($existe) {
  Write-Host "La firma ya existe: $almacen" -ForegroundColor Cyan
  Write-Host 'Escribe su contrasena para volver a conectarla con el proyecto.'
} else {
  Write-Host 'CREAR LA FIRMA DE GEMINI LINGUA' -ForegroundColor Cyan
  Write-Host 'Elige una contrasena nueva, de 12 caracteres o mas, sin tildes ni enies.'
  Write-Host 'Guardala antes en tu gestor de contrasenas: nadie puede recuperarla.'
}
Write-Host ''

$texto = $null
if ($Clave) {
  $texto = ConvertTo-Texto $Clave
} else {
  while (-not $texto) {
    $primera = ConvertTo-Texto (Read-Host 'Contrasena (se ve como asteriscos)' -AsSecureString)
    if ($existe) { $texto = $primera; break }
    if ($primera.Length -lt 12) { Write-Host 'Debe tener 12 caracteres o mas.' -ForegroundColor Yellow; continue }
    if ($primera -cnotmatch '^[\x21-\x7e]+$') { Write-Host 'Usa solo letras sin tilde, numeros y simbolos, sin espacios.' -ForegroundColor Yellow; continue }
    $segunda = ConvertTo-Texto (Read-Host 'Repitela' -AsSecureString)
    if ($primera -cne $segunda) { Write-Host 'No coinciden. Prueba otra vez.' -ForegroundColor Yellow; continue }
    $texto = $primera
  }
}

try {
  # keytool la lee del entorno de este proceso, nunca de la linea de comandos.
  $env:FIRMA_CLAVE = $texto
  if (-not $existe) {
    & $keytool -genkeypair -keystore $almacen -storetype PKCS12 -alias $alias -keyalg RSA -keysize 4096 `
      -validity 10950 -dname "CN=$Nombre" '-storepass:env' FIRMA_CLAVE '-keypass:env' FIRMA_CLAVE
    if ($LASTEXITCODE -ne 0) { Stop-Con 'keytool no pudo crear la firma.' }
  }
  $detalle = & $keytool -list -v -keystore $almacen -alias $alias '-storepass:env' FIRMA_CLAVE
  if ($LASTEXITCODE -ne 0) { Stop-Con 'La contrasena no abre esa firma. No se cambio nada.' }

  $escapada = $texto.Replace('\', '\\')
  $lineas = @(
    "storeFile=$($almacen.Replace('\', '/'))",
    "storePassword=$escapada",
    "keyAlias=$alias",
    "keyPassword=$escapada"
  )
  [IO.File]::WriteAllLines($propiedades, $lineas, (New-Object Text.ASCIIEncoding))
} finally {
  Remove-Item Env:FIRMA_CLAVE -ErrorAction SilentlyContinue
  $texto = $primera = $segunda = $escapada = $lineas = $null
}

Write-Host "`nFIRMA LISTA" -ForegroundColor Green
Write-Host "Archivo de la firma: $almacen"
Write-Host "Configuracion local: $propiedades"
$detalle | Select-String 'SHA256:' | Select-Object -First 1 | ForEach-Object { Write-Host "Huella publica $($_.Line.Trim())" }
Write-Host "`nHaz ahora una copia de release.jks fuera de este computador." -ForegroundColor Yellow
Write-Host 'Sin ese archivo y su contrasena no podras publicar actualizaciones.'
Write-Host 'No subas ninguno de los dos archivos a GitHub ni los envies por chat.'
