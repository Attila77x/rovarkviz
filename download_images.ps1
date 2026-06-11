$ErrorActionPreference = 'Stop'
$root = 'D:\project\rovarokpokok'
$imgDir = Join-Path $root 'images'
if (-not (Test-Path $imgDir)) { New-Item -ItemType Directory -Path $imgDir | Out-Null }
$manifest = Get-Content (Join-Path $root 'image_manifest.json') -Raw | ConvertFrom-Json
$ua = 'RovarKvizBot/1.0 (https://example.org/rovarkviz; rovarkviz@example.org) PowerShell-IWR'
$ok = 0; $fail = @()
foreach ($item in $manifest) {
  $target = Join-Path $root $item.local
  if ((Test-Path $target) -and (Get-Item $target).Length -gt 2000) { $ok++; continue }
  $done = $false
  for ($attempt = 1; $attempt -le 4 -and -not $done; $attempt++) {
    try {
      Invoke-WebRequest -Uri $item.download -OutFile $target -UserAgent $ua -MaximumRedirection 5 -TimeoutSec 60
      $sz = (Get-Item $target).Length
      if ($sz -lt 2000) { throw "too small ($sz)" }
      Write-Host ("OK   {0,-32} {1} KB" -f $item.latin, [math]::Round($sz/1024))
      $ok++; $done = $true
    } catch {
      if ($attempt -eq 4) {
        Write-Host ("FAIL {0,-32} {1}" -f $item.latin, $_.Exception.Message) -ForegroundColor Red
        $fail += $item.latin
      } else {
        Start-Sleep -Seconds (8 * $attempt)
      }
    }
  }
  Start-Sleep -Seconds 3
}
Write-Host ""
Write-Host "Done: $ok ok, $($fail.Count) failed."
if ($fail.Count) { Write-Host ("Failed: " + ($fail -join ', ')) }
