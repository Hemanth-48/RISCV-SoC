# Runs the whole regression with Icarus Verilog (iverilog + vvp must be on PATH).
#   powershell -ExecutionPolicy Bypass -File .\run_all.ps1
# Each test is built in its own folder under build\<name>\ (log.txt inside).
Set-Location $PSScriptRoot
if (Test-Path build) { Remove-Item build -Recurse -Force }
New-Item -ItemType Directory -Path build | Out-Null
$script:pass = 0; $script:fail = 0

function Run-Test($name, $tb, $old, [string[]]$defs = @()) {
    $d = "build\$name"
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    Copy-Item rtl\*.v $d
    Copy-Item "tb\$tb" $d
    Copy-Item tb\*.hex $d
    if ($old) { Copy-Item rtl_test_variants\pl_instr_mem_oldprog.v "$d\pl_instr_mem.v" -Force }
    Push-Location $d
    $args = @('-g2012', '-I.') + $defs + @('-o', 'sim', $tb)
    & iverilog @args *> compile.txt
    if ($LASTEXITCODE -eq 0) { & vvp sim *> log.txt }
    Pop-Location
    $ok = (Test-Path "$d\log.txt") -and (Select-String -Path "$d\log.txt" -Pattern "RESULT: PASS" -Quiet)
    if ($ok) { Write-Host "  PASS  $name"; $script:pass++ }
    else     { Write-Host "  FAIL  $name   (see $d\log.txt, $d\compile.txt)"; $script:fail++ }
}

Write-Host "== old array-sum program (72 checks) =="
Run-Test oldprog_default     tb_oldprog.v $true
Run-Test oldprog_orig_sizes  tb_oldprog.v $true  @('-DIIDX=5','-DILAT=2','-DDIDX=5','-DIMA=5','-DDMA=5')
Run-Test oldprog_tiny_caches tb_oldprog.v $true  @('-DIIDX=2','-DILAT=3','-DDIDX=2','-DIMA=10','-DDMA=10')
Run-Test oldprog_16KB        tb_oldprog.v $true  @('-DIIDX=6','-DILAT=3','-DDIDX=6','-DIMA=12','-DDMA=12')
Write-Host "== big memories =="
Run-Test bigmem_default      tb_bigmem.v  $false
Run-Test bigmem_tiny_caches  tb_bigmem.v  $false @('-DIIDX=2','-DILAT=3','-DDIDX=2')
Run-Test bigmem_16KB         tb_bigmem.v  $false @('-DIIDX=7','-DILAT=2','-DDIDX=7','-DIMA=12','-DDMA=12')
Write-Host "== demo program: UART ABCDEFGH + LED + GPIO (about 1-2 min) =="
Run-Test demo_uart           tb_demo_uart.v $false

Write-Host ""
Write-Host "passed: $script:pass   failed: $script:fail"
if ($script:fail -gt 0) { exit 1 }
