<#
.SYNOPSIS
  Sky Dodge 테스트 실행기. 바뀐 파일을 보고 필요한 단계만 돌린다.

.EXAMPLE
  .\tests\run.ps1              # auto: git에서 바뀐 파일 기준으로 선택
  .\tests\run.ps1 -Stage P0    # 깨지면 게임이 안 되는 것만
  .\tests\run.ps1 -Stage P1    # 게임 전반 + 봇
  .\tests\run.ps1 -Stage all   # 전부

  단계 선택 규칙 (auto)
    전투 코드(main, player, enemy*, *_bullet, input_setup)  -> P0 + P1 + 봇
    그 밖의 게임 코드·씬·설정(.gd .tscn .tres project.godot) -> P0 + P1
    tests/ 아래 파일                          -> P0 + P1 (+ 봇 파일이면 봇)
    그림(.png .svg .jpg .webp)               -> P0
    문서·메모·성능·도구(.md, work/, perf/, tools/, .claude/) -> 검사 없음
    바뀐 파일이 없음                           -> P0
#>
param(
  [ValidateSet('auto', 'P0', 'P1', 'all')][string]$Stage = 'auto'
)
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot

$godot = $env:GODOT_PATH
if (-not $godot) { $godot = 'C:\Users\winte\OneDrive\Desktop\Godot_v4.7.2-stable_win64.exe' }
if (-not (Test-Path $godot)) { Write-Host "Godot 실행 파일을 찾을 수 없음: $godot" -ForegroundColor Red; exit 2 }

$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git -and (Test-Path 'C:\Program Files\Git\cmd\git.exe')) { $git = 'C:\Program Files\Git\cmd\git.exe' }

$Suites = [ordered]@{
  P0  = @('res://tests/p0_smoke.gd', 'res://tests/p0_core.gd')
  P1  = @('res://tests/p1_gameplay.gd')
  BOT = @('res://tests/bots/boss_bot.gd')
}
$CombatFiles = @('main.gd', 'main.tscn', 'player.gd', 'enemy.gd', 'enemy_a.tscn', 'enemy_b.tscn', 'enemy_c.tscn',
  'player_bullet.gd', 'player_bullet.tscn', 'enemy_bullet.gd', 'enemy_bullet.tscn', 'input_setup.gd',
  'powerup.gd', 'powerup.tscn', 'boss.gd', 'boss.tscn', 'explosion.gd', 'explosion.tscn', 'shake_camera.gd', 'homing_missile.gd', 'homing_missile.tscn')

$run = @{ P0 = $false; P1 = $false; BOT = $false }

function Get-ChangedFiles {
  if (-not $git) { return $null }
  Push-Location $root
  try {
    $files = @(& $git diff --name-only HEAD) + @(& $git ls-files --others --exclude-standard)
  } finally { Pop-Location }
  return $files | Where-Object { $_ } | Sort-Object -Unique
}

switch ($Stage) {
  'P0'  { $run.P0 = $true }
  'P1'  { $run.P1 = $true; $run.BOT = $true }
  'all' { $run.P0 = $true; $run.P1 = $true; $run.BOT = $true }
  'auto' {
    $changed = Get-ChangedFiles
    if ($null -eq $changed) {
      Write-Host 'git을 찾지 못함 -> 전부 실행'
      $run.P0 = $true; $run.P1 = $true; $run.BOT = $true
    } elseif ($changed.Count -eq 0) {
      Write-Host '바뀐 파일 없음 -> P0만 실행'
      $run.P0 = $true
    } else {
      Write-Host "바뀐 파일 $($changed.Count)개:"
      foreach ($f in $changed) {
        $ext = [IO.Path]::GetExtension($f).ToLower()
        $why = '검사 없음'
        if ($CombatFiles -contains $f) {
          $run.P0 = $true; $run.P1 = $true; $run.BOT = $true; $why = '전투 코드 -> P0+P1+봇'
        } elseif ($f -like 'tests/*' -and $ext -eq '.gd') {
          $run.P0 = $true; $run.P1 = $true; $why = '테스트 코드 -> P0+P1'
          if ($f -like 'tests/bots/*') { $run.BOT = $true; $why += '+봇' }
        } elseif ($f -like 'work/*' -or $f -like 'perf/*' -or $f -like 'tools/*' -or $f -like '.claude/*' -or $f -like 'tests/results/*' -or $ext -eq '.md' -or $ext -eq '.uid') {
          $why = '문서/기록/도구 -> 검사 없음'
        } elseif (@('.gd', '.tscn', '.tres', '.godot', '.cfg') -contains $ext) {
          $run.P0 = $true; $run.P1 = $true; $why = '게임 코드 -> P0+P1'
        } elseif (@('.png', '.svg', '.jpg', '.jpeg', '.webp') -contains $ext) {
          $run.P0 = $true; $why = '그림 -> P0'
        }
        Write-Host ("  {0,-40} {1}" -f $f, $why)
      }
    }
  }
}

$selected = @($run.Keys | Where-Object { $run[$_] } | Sort-Object { @('P0', 'P1', 'BOT').IndexOf($_) })
if ($selected.Count -eq 0) { Write-Host '돌릴 검사 없음.' -ForegroundColor Yellow; exit 0 }
Write-Host ("실행 단계: " + ($selected -join ', ')) -ForegroundColor Cyan

$failed = @()
foreach ($stageName in $selected) {
  foreach ($script in $Suites[$stageName]) {
    Write-Host "`n== [$stageName] $script" -ForegroundColor Cyan
    # --verbose로 한 번만 돌린다. 종료 시 남은 자원 목록이 같은 출력에 나오므로 다시 돌릴 필요가 없다.
    # (예전에는 경고가 나오면 다시 돌렸는데, 남는 자원이 실행마다 달라 판정이 흔들렸고 봇 기록도 두 번 쌓였다.)
    $out = & $godot --headless --verbose --path $root --fixed-fps 60 --script $script 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE
    $errors = @($out | Where-Object { $_ -match 'SCRIPT ERROR|Parse Error|^ERROR:' })
    # 헤드리스(더미 오디오)에서는 재생했던 소리가 종료 시 "still in use"로 남는다(창 모드에서는 안 남음).
    # 남은 자원이 전부 res://audio/ 일 때만 경고로 낮춘다. 다른 자원이 하나라도 남으면 실패로 보고 목록을 보여 준다.
    $exitLeak = @($errors | Where-Object { $_ -match 'resources still in use at exit' })
    if ($exitLeak.Count -gt 0 -and $exitLeak.Count -eq $errors.Count) {
      $leaked = @($out | Where-Object { $_ -match '^Resource still in use: ' })
      $nonAudio = @($leaked | Where-Object { $_ -notmatch '^Resource still in use: res://audio/' })
      if ($leaked.Count -gt 0 -and $nonAudio.Count -eq 0) {
        Write-Host "  WARN 헤드리스 오디오 종료 경고 무시: $($leaked.Count)개, 모두 res://audio/" -ForegroundColor Yellow
        $errors = @()
      } else {
        $nonAudio | Select-Object -First 10 | ForEach-Object { Write-Host "    남은 자원: $_" -ForegroundColor Red }
      }
    }
    # 같은 이유로 소리 재생 객체(AudioStream*)가 "Leaked instance"로 남을 수 있다(경고만 나오고 종료 코드는 0).
    # 소리 객체가 아닌 것(지우지 않은 노드 등)이 하나라도 남으면 실패로 본다.
    $leakedObj = @($out | Where-Object { $_ -match '^Leaked instance: ' })
    if ($leakedObj.Count -gt 0) {
      $nonAudioObj = @($leakedObj | Where-Object { $_ -notmatch '^Leaked instance: AudioStream' })
      if ($nonAudioObj.Count -eq 0) {
        Write-Host "  WARN 헤드리스 오디오 객체 종료 경고 무시: $($leakedObj.Count)개, 모두 AudioStream*" -ForegroundColor Yellow
      } else {
        $errors += $nonAudioObj
      }
    }
    $out | Where-Object { $_ -match '^(PASS|FAIL|BOT|WARN|RESULT)' } | ForEach-Object {
      $color = 'Gray'
      if ($_ -like 'FAIL*') { $color = 'Red' } elseif ($_ -like 'WARN*') { $color = 'Yellow' } elseif ($_ -like 'PASS*') { $color = 'Green' }
      Write-Host "  $_" -ForegroundColor $color
    }
    if ($errors.Count -gt 0) {
      Write-Host '  Godot 오류 출력:' -ForegroundColor Red
      $errors | Select-Object -First 10 | ForEach-Object { Write-Host "    $_" -ForegroundColor Red }
    }
    if ($code -ne 0 -or $errors.Count -gt 0) { $failed += "$stageName $script" }
  }
}

Write-Host ''
if ($failed.Count -gt 0) {
  Write-Host "실패: $($failed -join '; ')" -ForegroundColor Red
  exit 1
}
Write-Host "모두 통과 ($($selected -join ', ')). 자동 검사 통과는 재미·미술 승인이 아님." -ForegroundColor Green
exit 0
