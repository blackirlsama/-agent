# ========================================
# KuiCoding Docker 一键部署脚本
# ========================================

Write-Host "========================================" -ForegroundColor Green
Write-Host "KuiCoding PostgreSQL + pgvector 部署" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# 检查Docker是否安装
Write-Host "[1/6] 检查Docker安装状态..." -ForegroundColor Yellow
try {
    docker --version | Out-Null
    Write-Host "✓ Docker已安装" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker未安装，请先安装Docker Desktop" -ForegroundColor Red
    Write-Host "下载地址: https://www.docker.com/products/docker-desktop" -ForegroundColor Cyan
    exit 1
}

# 停止本地PostgreSQL服务（如果在运行）
Write-Host ""
Write-Host "[2/6] 停止本地PostgreSQL服务..." -ForegroundColor Yellow
try {
    Stop-Service -Name "postgresql-x64-14" -ErrorAction SilentlyContinue
    Write-Host "✓ 本地PostgreSQL服务已停止" -ForegroundColor Green
} catch {
    Write-Host "! 本地PostgreSQL服务未运行或不存在" -ForegroundColor Yellow
}

# 检查并删除旧容器
Write-Host ""
Write-Host "[3/6] 清理旧容器..." -ForegroundColor Yellow
$existingContainer = docker ps -a --filter "name=kui-postgres" --format "{{.Names}}"
if ($existingContainer -eq "kui-postgres") {
    docker rm -f kui-postgres | Out-Null
    Write-Host "✓ 旧容器已删除" -ForegroundColor Green
} else {
    Write-Host "! 未发现旧容器" -ForegroundColor Yellow
}

# 启动新的PostgreSQL容器
Write-Host ""
Write-Host "[4/6] 启动PostgreSQL + pgvector容器..." -ForegroundColor Yellow
try {
    docker run -d `
        --name kui-postgres `
        -e POSTGRES_PASSWORD=080355 `
        -e POSTGRES_USER=postgres `
        -e POSTGRES_DB=embedding `
        -p 5432:5432 `
        pgvector/pgvector:pg16 | Out-Null
    
    Write-Host "✓ 容器启动成功" -ForegroundColor Green
    
    # 等待容器完全启动
    Write-Host "  等待数据库初始化..." -ForegroundColor Cyan
    Start-Sleep -Seconds 10
    
} catch {
    Write-Host "✗ 容器启动失败: $_" -ForegroundColor Red
    exit 1
}

# 验证容器状态
Write-Host ""
Write-Host "[5/6] 验证容器状态..." -ForegroundColor Yellow
$containerStatus = docker ps --filter "name=kui-postgres" --format "{{.Status}}"
if ($containerStatus) {
    Write-Host "✓ 容器运行状态: $containerStatus" -ForegroundColor Green
} else {
    Write-Host "✗ 容器未运行" -ForegroundColor Red
    exit 1
}

# 执行建表脚本
Write-Host ""
Write-Host "[6/6] 执行建表脚本..." -ForegroundColor Yellow
try {
    $sqlContent = Get-Content -Path "create_table_complete.sql" -Raw
    docker exec -i kui-postgres psql -U postgres -d embedding -c $sqlContent | Out-Null
    Write-Host "✓ 数据表创建成功" -ForegroundColor Green
} catch {
    Write-Host "! 建表脚本执行失败，请手动执行" -ForegroundColor Yellow
    Write-Host "  手动执行命令: docker exec -it kui-postgres psql -U postgres -d embedding" -ForegroundColor Cyan
}

# 显示连接信息
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "部署完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "数据库连接信息:" -ForegroundColor Cyan
Write-Host "  Host: localhost" -ForegroundColor White
Write-Host "  Port: 5432" -ForegroundColor White
Write-Host "  Database: embedding" -ForegroundColor White
Write-Host "  Username: postgres" -ForegroundColor White
Write-Host "  Password: 080355" -ForegroundColor White
Write-Host ""
Write-Host "常用命令:" -ForegroundColor Cyan
Write-Host "  查看容器状态: docker ps -a" -ForegroundColor White
Write-Host "  连接数据库: docker exec -it kui-postgres psql -U postgres -d embedding" -ForegroundColor White
Write-Host "  停止容器: docker stop kui-postgres" -ForegroundColor White
Write-Host "  启动容器: docker start kui-postgres" -ForegroundColor White
Write-Host "  删除容器: docker rm -f kui-postgres" -ForegroundColor White
Write-Host ""
Write-Host "下一步: 启动KuiCoding项目" -ForegroundColor Yellow
Write-Host "  cd c:\Users\79924\Downloads\KUI-main\KUI-main" -ForegroundColor White
Write-Host "  mvn spring-boot:run" -ForegroundColor White
Write-Host ""
