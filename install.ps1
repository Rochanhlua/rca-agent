$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = "Rochanhlua/rca-agent"
$Bin = "rca-agent"
$Target = "x86_64-pc-windows-msvc"

$Release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ "User-Agent" = "rca-agent-installer" }
$Tag = $Release.tag_name
if (-not $Tag) { throw "Could not determine the latest release" }

$Asset = "$Bin-$Tag-$Target.zip"
$Base = "https://github.com/$Repo/releases/download/$Tag"

$Dest = Join-Path $env:LOCALAPPDATA "Programs\rca-agent"
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
    Write-Host "Downloading $Asset ..."
    $Zip = Join-Path $Tmp $Asset
    Invoke-WebRequest -Uri "$Base/$Asset" -OutFile $Zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/SHA256SUMS.txt" -OutFile (Join-Path $Tmp "SHA256SUMS.txt") -UseBasicParsing

    $line = Get-Content (Join-Path $Tmp "SHA256SUMS.txt") | Where-Object { $_ -match ([regex]::Escape($Asset) + "$") } | Select-Object -First 1
    if (-not $line) { throw "No checksum found for $Asset" }
    $expected = ($line -split "\s+")[0].ToLower()

    $actual = (Get-FileHash -Algorithm SHA256 $Zip).Hash.ToLower()
    if ($expected -ne $actual) { throw "Checksum mismatch" }

    $Extract = Join-Path $Tmp "x"
    Expand-Archive -Path $Zip -DestinationPath $Extract -Force
    $Exe = Get-ChildItem -Path $Extract -Recurse -Filter "$Bin.exe" | Select-Object -First 1
    if (-not $Exe) { throw "Binary not found in archive" }

    New-Item -ItemType Directory -Force -Path $Dest | Out-Null
    Copy-Item $Exe.FullName (Join-Path $Dest "$Bin.exe") -Force
    Write-Host "Installed $Bin $Tag to $Dest\$Bin.exe"

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (($UserPath -split ";") -notcontains $Dest) {
        [Environment]::SetEnvironmentVariable("Path", "$UserPath;$Dest", "User")
        Write-Host "Added $Dest to your User PATH. Restart your terminal."
    }
}
finally {
    Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
