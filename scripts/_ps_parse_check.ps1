param(
  [Parameter(Mandatory=$true)][string]$Path
)
if (-not (Test-Path $Path)) { Write-Error "File not found: $Path"; exit 2 }
$s = Get-Content -Raw $Path
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseInput($s, [ref]$null, [ref]$errors)
if ($errors -and $errors.Count -gt 0) {
  foreach ($e in $errors) { Write-Error $e.ToString() }
  exit 2
} else {
  Write-Output "OK: Parsed $Path"
}
