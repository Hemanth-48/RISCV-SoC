Set-Location $PSScriptRoot
if (Test-Path build) { Remove-Item build -Recurse -Force }
New-Item -ItemType Directory -Path build | Out-Null
$pass = 0; $fail = 0

function Run-Same($name, $rtlDir) {
    $d = "build\$name"
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    Copy-Item "$rtlDir\*.v" $d
    Copy-Item "tb_same_cache.v" $d
    Copy-Item "same_prog.hex" $d
    Push-Location $d
    iverilog -g2012 -I. -o sim tb_same_cache.v *> compile.txt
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

Run-Same "riscv_32b_cache_128b_mem" "..\riscv_32b_cache_128b_mem\rtl"
Run-Same "riscv_256b_cache_8kb_mem" "..\riscv_256b_cache_8kb_mem\rtl"
Run-Same "riscv_512b_cache_8kb_mem" "..\riscv_512b_cache_8kb_mem\rtl"
Write-Host "passed: $pass   failed: $fail"
if ($fail -gt 0) { exit 1 }
