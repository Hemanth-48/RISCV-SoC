Set-Location $PSScriptRoot
if (Test-Path build) { Remove-Item build -Recurse -Force }
New-Item -ItemType Directory -Path build | Out-Null
Copy-Item rtl\*.v build
Copy-Item tb\*.v build
Push-Location build
iverilog -g2012 -I. -o sim sc_computer_tb.v
if ($LASTEXITCODE -eq 0) { vvp sim }
Pop-Location
