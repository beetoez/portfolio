# Builds photos.json from the images in the `photos` folder (sorted by file name).
# Usage:  .\add-photos.ps1            -> rebuild the list
#         .\add-photos.ps1 -Publish   -> rebuild, then commit and push to GitHub
param([switch]$Publish)
Set-Location $PSScriptRoot

$files = Get-ChildItem photos -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Extension -match '^\.(jpe?g|png|webp|avif)$' } | Sort-Object Name
if (-not $files) { Write-Error "No images found. Put .jpg/.png/.webp files in the photos folder."; exit 1 }

$list = @($files | ForEach-Object {
  # A leading number sets the order only ("01-"). Caption = the rest of the file name, dashes/underscores as spaces ("morning-light.jpg" -> "morning light")
  [pscustomobject]@{ src = "photos/" + [uri]::EscapeDataString($_.Name); caption = ($_.BaseName -replace '^\d+-', '' -replace '[-_]+', ' ') }
})
[IO.File]::WriteAllText("$PSScriptRoot\photos.json", (ConvertTo-Json -InputObject $list), (New-Object Text.UTF8Encoding $false))
Write-Host "photos.json: $($list.Count) photos"

$big = $files | Where-Object { $_.Length -gt 1.5MB }
if ($big) { Write-Warning ("Large files slow the site. Export at ~2000px / ~80% quality: " + ($big.Name -join ', ')) }

if ($Publish) {
  git add -A
  git commit -m "Update photos"
  git push
  Write-Host "Pushed. The site updates in about a minute: https://beetoez.github.io/portfolio/"
}
