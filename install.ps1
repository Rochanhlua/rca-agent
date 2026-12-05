$ErrorActionPreference = "Stop"

$Repo = "Rochanhlua/rca-agent"
$Bin = "rca-agent"
$Target = "x86_64-pc-windows-msvc"
$Asset = "$Bin-$Target.exe"
$Base = "https://github.com/$Repo/releases/latest/download"

$Dest = Join-Path $env:LOCALAPPDATA "Programs\rca-agent"
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
    Write-Host "Downloading $Asset ..."
    Invoke-WebRequest -Uri "$Base/$Asset" -OutFile (Join-Path $Tmp $Asset) -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/SHA256SUMS.txt" -OutFile (Join-Path $Tmp "SHA256SUMS.txt") -UseBasicParsing

    $line = Get-Content (Join-Path $Tmp "SHA256SUMS.txt") | Where-Object { $_ -match [regex]::Escape($Asset) + "$" } | Select-Object -First 1
    if (-not $line) { throw "No checksum found for $Asset" }
    $expected = ($line -split "\s+")[0].ToLower()

    $actual = (Get-FileHash -Algorithm SHA256 (Join-Path $Tmp $Asset)).Hash.ToLower()
    if ($expected -ne $actual) { throw "Checksum mismatch" }

    New-Item -ItemType Directory -Force -Path $Dest | Out-Null
    Copy-Item (Join-Path $Tmp $Asset) (Join-Path $Dest "$Bin.exe") -Force
    Write-Host "Installed $Bin to $Dest\$Bin.exe"

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (($UserPath -split ";") -notcontains $Dest) {
        [Environment]::SetEnvironmentVariable("Path", "$UserPath;$Dest", "User")
        Write-Host "Added $Dest to your User PATH. Restart your terminal."
    }
}
finally {
    Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
