<#
.SYNOPSIS
  성능 측정: 회귀 비교 -> 함수별 프레임 시간 -> FPS(평균, 1% 저점) -> perf/PERF_LOG.md에 날짜와 함께 기록.

.EXAMPLE
  .\perf\run_bench.ps1                         # 측정하고 기록
  .\perf\run_bench.ps1 -Note "블록 풀링 적용"   # 기록에 메모 추가
  .\perf\run_bench.ps1 -UpdateBaseline         # 게임 결과가 일부러 바뀌었을 때만: 회귀 기준 갱신
  .\perf\run_bench.ps1 -SkipFps                # 창 띄우는 FPS 측정 생략
#>
param(
  [string]$Note = '',
  [switch]$UpdateBaseline,
  [switch]$SkipFps
)
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$godot = $env:GODOT_PATH
if (-not $godot) { $godot = 'C:\Users\winte\OneDrive\Desktop\Godot_v4.7.2-stable_win64.exe' }
$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git -and (Test-Path 'C:\Program Files\Git\cmd\git.exe')) { $git = 'C:\Program Files\Git\cmd\git.exe' }

function Invoke-Godot([string[]]$GodotArgs) {
  # tests/run.ps1과 같은 규칙: 헤드리스는 --verbose로 한 번만 돌리고, 종료 시 남은 자원이 전부 res://audio/일 때만 무시한다.
  $headless = $GodotArgs -contains '--headless'
  $runArgs = $GodotArgs
  if ($headless) { $runArgs = @('--verbose') + $GodotArgs }
  $out = & $godot @runArgs 2>&1 | ForEach-Object { "$_" }
  $code = $LASTEXITCODE
  $errors = @($out | Where-Object { $_ -match 'SCRIPT ERROR|Parse Error|^ERROR:' })
  $exitLeak = @($errors | Where-Object { $_ -match 'resources still in use at exit' })
  if ($headless -and $exitLeak.Count -gt 0 -and $exitLeak.Count -eq $errors.Count) {
    $leaked = @($out | Where-Object { $_ -match '^Resource still in use: ' })
    if ($leaked.Count -gt 0 -and @($leaked | Where-Object { $_ -notmatch 'res://audio/' }).Count -eq 0) { $errors = @() }
  }
  # 소리 재생 객체(AudioStream*)가 아닌 것이 "Leaked instance"로 남으면 실패(tests/run.ps1과 같은 규칙)
  if ($headless) {
    $errors += @($out | Where-Object { $_ -match '^Leaked instance: ' -and $_ -notmatch '^Leaked instance: AudioStream' })
  }
  return @{ Code = $code; Out = $out; Errors = $errors }
}

# 1) 회귀
Write-Host '== 회귀 비교' -ForegroundColor Cyan
$regArgs = @('--headless', '--path', $root, '--fixed-fps', '60', '--script', 'res://perf/regression.gd')
if ($UpdateBaseline) { $regArgs += @('--', '--update-baseline') }
$reg = Invoke-Godot $regArgs
$reg.Out | Where-Object { $_ -match '^(PASS|FAIL|BASELINE|  기준|  지금)' } | ForEach-Object { Write-Host "  $_" }
$regStatus = '통과'
if ($reg.Out -match '^BASELINE') { $regStatus = '기준 새로 저장' }
if ($reg.Code -ne 0 -or $reg.Errors.Count -gt 0) { $regStatus = '실패' }

# 2) 함수별 프레임 시간
Write-Host '== 함수별 프레임 시간 (헤드리스)' -ForegroundColor Cyan
$bench = Invoke-Godot @('--headless', '--path', $root, '--fixed-fps', '60', '--script', 'res://perf/bench.gd')
$bench.Out | Where-Object { $_ -match '^(함수별|  )' -and $_ -notmatch 'at: ' } | ForEach-Object { Write-Host $_ }
$benchLine = $bench.Out | Where-Object { $_ -like 'BENCH_JSON *' } | Select-Object -First 1
if (-not $benchLine) { Write-Host '함수별 측정 실패' -ForegroundColor Red; $bench.Errors | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }; exit 1 }
$b = $benchLine.Substring(11) | ConvertFrom-Json

# 3) FPS
$f = $null
if (-not $SkipFps) {
  Write-Host '== FPS (창을 띄워 약 12초 측정)' -ForegroundColor Cyan
  $fps = Invoke-Godot @('--path', $root, '--script', 'res://perf/fps.gd')
  $fpsLine = $fps.Out | Where-Object { $_ -like 'FPS_JSON *' } | Select-Object -First 1
  if ($fpsLine) { $f = $fpsLine.Substring(9) | ConvertFrom-Json; Write-Host ("  평균 {0:N1} / 1% 저점 {1:N1}" -f $f.avg_fps, $f.low1_fps) }
  else { Write-Host '  FPS 측정 실패' -ForegroundColor Red }
}

# 4) 기록
$commit = '(git 없음)'
if ($git) {
  Push-Location $root
  $commit = (& $git rev-parse --short HEAD 2>$null)
  if (& $git status --porcelain -- '*.gd' '*.tscn' 'project.godot') { $commit += ' + 커밋 안 된 변경' }
  Pop-Location
}
$now = Get-Date -Format 'yyyy-MM-dd HH:mm'
$lines = @()
$lines += ''
$lines += "## $now · $commit"
$lines += ''
$lines += "- 조건: 시드 $($b.seed), 보스 5 3단계 탄막(적 총알 최다 장면), 플레이어 무적·발사 안 함, 1152x648, vsync 끔"
if ($f) { $lines += ("- **FPS 평균 {0:N1} / 1% 저점 {1:N1}** ({2}프레임, {3}초, {4})" -f $f.avg_fps, $f.low1_fps, $f.frames, $f.measure_sec, $f.renderer) }
else { $lines += '- FPS: 측정 안 함' }
$lines += "- 회귀 비교: $regStatus"
$lines += ("- 적 수 평균 {0:N1} / 최대 {1}, 적 총알 수 평균 {2:N1} / 최대 {3}" -f $b.enemies_avg, $b.enemies_max, $b.enemy_bullets_avg, $b.enemy_bullets_max)
$lines += "- 병목(스크립트 중 가장 큼): ``$($b.bottleneck)``"
if ($Note) { $lines += "- 메모: $Note" }
$lines += ''
$lines += '| 함수 | 평균 µs | 최대 µs | 비중 |'
$lines += '|---|---:|---:|---:|'
foreach ($r in $b.functions) { $lines += ("| {0} | {1:N1} | {2} | {3:N1}% |" -f $r.name, $r.avg_us, $r.max_us, $r.share) }
$lines += ("| **스크립트 합계** | {0:N1} | | |" -f $b.script_total_avg_us)

$log = Join-Path $PSScriptRoot 'PERF_LOG.md'
if (-not (Test-Path $log)) {
  [IO.File]::WriteAllText($log, "# 성능 기록`n`n같은 조건으로 측정한 결과를 날짜순으로 쌓는다. 만드는 명령: ``.\perf\run_bench.ps1```n", (New-Object Text.UTF8Encoding $false))
}
[IO.File]::AppendAllText($log, ($lines -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
Write-Host "기록함: $log" -ForegroundColor Green
if ($regStatus -eq '실패') { Write-Host '회귀 비교 실패: 바꾸기 전과 게임 결과가 다름' -ForegroundColor Red; exit 1 }
exit 0
