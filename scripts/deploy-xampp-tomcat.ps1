param(
    [string]$TomcatHome = "C:\xampp\tomcat",
    [string]$Jre8Home = "C:\Program Files\Java\jre1.8.0_461",
    [switch]$SkipStart
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Write-Host "==> 1. Build du an bang Maven..." -ForegroundColor Cyan
Push-Location $ProjectRoot
try {
    & mvn clean package
    if ($LASTEXITCODE -ne 0) {
        throw "Maven build that bai."
    }
} finally {
    Pop-Location
}

$WarPath = Join-Path $ProjectRoot "target\van-phong-pham.war"
if (-not (Test-Path $WarPath)) {
    throw "Khong tim thay file WAR tai: $WarPath"
}

if (-not (Test-Path (Join-Path $TomcatHome "webapps"))) {
    throw "Khong tim thay thu muc Tomcat tai: $TomcatHome"
}

Write-Host "==> 2. Deploy van-phong-pham.war vao $TomcatHome\webapps..." -ForegroundColor Cyan
$ExplodedDir = Join-Path $TomcatHome "webapps\van-phong-pham"
$TargetWar = Join-Path $TomcatHome "webapps\van-phong-pham.war"

if (Test-Path $ExplodedDir) {
    Remove-Item -Recurse -Force $ExplodedDir
}
Copy-Item -Force $WarPath $TargetWar
Write-Host "    Da copy WAR thanh cong!" -ForegroundColor Green

if (-not $SkipStart) {
    $env:CATALINA_HOME = $TomcatHome
    if (Test-Path (Join-Path $Jre8Home "bin\java.exe")) {
        $env:JRE_HOME = $Jre8Home
        Write-Host "==> 3. Khoi dong Tomcat 8.5 voi JRE 8 ($Jre8Home)..." -ForegroundColor Cyan
    } else {
        Write-Host "==> 3. Khoi dong Tomcat ($TomcatHome)..." -ForegroundColor Cyan
    }
    & (Join-Path $TomcatHome "bin\startup.bat")
    Write-Host ""
    Write-Host "Hoan tat! Hay dam bao MySQL (XAMPP) da duoc Bat va truy cap:" -ForegroundColor Green
    Write-Host "  - Trang chu : http://localhost:8080/van-phong-pham/" -ForegroundColor Yellow
    Write-Host "  - Quan tri  : http://localhost:8080/van-phong-pham/admin/dashboard" -ForegroundColor Yellow
}
