Set-Location $PSScriptRoot
if (Test-Path build) { Remove-Item build -Recurse -Force }
New-Item -ItemType Directory -Path build | Out-Null
$pass = 0; $fail = 0

function Run-Same($name, $rtlDir, $tbFile, $swapRom) {
    $d = "build\$name"
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    Copy-Item "$rtlDir\*.v" $d
    Copy-Item $tbFile $d
    if ($swapRom) { Copy-Item "sc_instr_mem_same.v" "$d\sc_instr_mem.v" -Force }
    Push-Location $d
    iverilog -g2012 -I. -o sim $tbFile *> compile.txt
    if ($LASTEXITCODE -eq 0) { vvp sim *> log.txt }
    Pop-Location
    $ok = (Test-Path "$d\log.txt") -and (Select-String -Path "$d\log.txt" -Pattern "RESULT: PASS" -Quiet)
    if ($ok) {
        $cyc = (Select-String -Path "$d\log.txt" -Pattern "cycles_to_finish").Line
        Write-Host "  PASS  $name  ($cyc)"
        $script:pass++
    } else {
        Write-Host "  FAIL  $name  (see $d\log.txt, $d\compile.txt)"
        $script:fail++
    }
}

Run-Same "single_cycle" "..\single_cycle\rtl" "tb_same_sc.v" $true
Run-Same "multi_cycle"  "..\multi_cycle\rtl"  "tb_same_mc.v" $false
Write-Host "passed: $pass   failed: $fail"
if ($fail -gt 0) { exit 1 }
