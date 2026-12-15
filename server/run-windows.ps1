$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$config = Join-Path $PSScriptRoot "server.config.json"
$example = Join-Path $PSScriptRoot "server.config.example.json"

if (-not (Test-Path $config)) {
    Copy-Item $example $config
    Write-Host "Created server.config.json from the example."
    Write-Host "Edit game.advertiseHost before connecting from an Android device/emulator."
    Read-Host "Press Enter after editing the configuration"
}

node .\src\index.js
