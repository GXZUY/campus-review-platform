# 校园避雷针 · 环境自检脚本（在项目根目录或任意目录运行）
$ErrorActionPreference = "Continue"
Write-Host "==== 校园避雷针 环境自检 ====" -ForegroundColor Cyan

Write-Host "`n[1] Java"
try { $j = & java -version 2>&1 | Select-Object -First 3; $j | ForEach-Object { Write-Host "  $_" } } catch { Write-Host "  [X] 未找到 java，请安装 JDK 8 或 JDK 17" -ForegroundColor Red }

Write-Host "`n[2] Maven"
try { $m = & mvn -v 2>&1 | Select-Object -First 2; $m | ForEach-Object { Write-Host "  $_" } } catch { Write-Host "  [X] 未找到 mvn，请安装 Maven 并配置 PATH" -ForegroundColor Red }

Write-Host "`n[3] MySQL 3306"
$r = Test-NetConnection -ComputerName 127.0.0.1 -Port 3306 -WarningAction SilentlyContinue
if ($r.TcpTestSucceeded) { Write-Host "  [OK] 3306 端口可达（MySQL 已启动）" -ForegroundColor Green } else { Write-Host "  [X] 3306 不可达：请启动 MySQL80 服务" -ForegroundColor Red }

Write-Host "`n[4] Tomcat 8082 是否被占用"
$conn = Get-NetTCPConnection -LocalPort 8082 -State Listen -ErrorAction SilentlyContinue
if ($conn) { Write-Host "  [!] 8082 已被占用（PID: $($conn.OwningProcess -join ','))，部署前请确认是不是自己的 Tomcat" -ForegroundColor Yellow } else { Write-Host "  [OK] 8082 空闲" -ForegroundColor Green }

Write-Host "`n[5] MySQL 客户端 / 数据库文件"
$mysql = "D:\javalearn\mysql-8.0.28-winx64\bin\mysql.exe"
if (Test-Path $mysql) { Write-Host "  [OK] 找到 mysql 客户端：$mysql" -ForegroundColor Green } else {
  $cmd = Get-Command mysql -ErrorAction SilentlyContinue
  if ($cmd) { Write-Host "  [OK] mysql 在 PATH：$($cmd.Source)" -ForegroundColor Green } else { Write-Host "  [!] 未找到 mysql 客户端（可手动用 Navicat/IDEA 执行 sql）" -ForegroundColor Yellow }
}
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
foreach ($f in @("03-团队协作\schema.sql", "03-团队协作\seed-demo.sql", "03-团队协作\接口清单.md")) {
  if (Test-Path (Join-Path $root $f)) { Write-Host "  [OK] $f" -ForegroundColor Green } else { Write-Host "  [X] 缺少 $f" -ForegroundColor Red }
}
Write-Host "`n自检结束。下一步见《启动与部署手册.md》" -ForegroundColor Cyan
