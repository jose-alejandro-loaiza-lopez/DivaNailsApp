param(
  [Parameter(Mandatory = $true)][string]$CertificatePath,
  [Parameter(Mandatory = $true)][string]$Password,
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$Files
)

$signtool = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin" `
  -Recurse -Filter signtool.exe -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -match '\\x64\\' } |
  Sort-Object FullName -Descending |
  Select-Object -First 1

if (-not $signtool) {
  Write-Error "signtool.exe no encontrado"
  exit 1
}

foreach ($file in $Files) {
  if (-not (Test-Path $file)) {
    Write-Error "No existe $file"
    exit 1
  }
  & $signtool.FullName sign `
    /f $CertificatePath `
    /p $Password `
    /tr http://timestamp.digicert.com `
    /td sha256 `
    /fd sha256 `
    $file
  if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
  }
}
