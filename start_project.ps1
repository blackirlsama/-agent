# ========================================
# KuiCoding 项目启动指南
# ========================================

Write-Host "========================================" -ForegroundColor Green
Write-Host "KuiCoding 项目启动指南" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# 步骤1：验证PostgreSQL和pgvector
Write-Host "[步骤1/5] 验证PostgreSQL和pgvector..." -ForegroundColor Yellow
try {
    $result = psql -U postgres -d embedding -c "SELECT * FROM pg_extension WHERE extname = 'vector';" 2>&1
    if ($result -match "vector") {
        Write-Host "✓ pgvector扩展已安装" -ForegroundColor Green
    } else {
        Write-Host "! pgvector扩展未安装，请先运行建表脚本" -ForegroundColor Yellow
    }
} catch {
    Write-Host "! 无法连接到PostgreSQL，请检查服务是否运行" -ForegroundColor Yellow
}

# 步骤2：验证Redis连接
Write-Host ""
Write-Host "[步骤2/5] 验证Redis连接..." -ForegroundColor Yellow
Write-Host "Redis配置信息:" -ForegroundColor Cyan
Write-Host "  Host: 120.53.45.251" -ForegroundColor White
Write-Host "  Port: 6379" -ForegroundColor White
Write-Host "  Password: e65K4t8w2" -ForegroundColor White
Write-Host ""
Write-Host "注意: Redis为远程服务器，请确保网络连接正常" -ForegroundColor Yellow

# 步骤3：检查项目配置
Write-Host ""
Write-Host "[步骤3/5] 检查项目配置..." -ForegroundColor Yellow
$configFile = "src\main\resources\application.yml"
if (Test-Path $configFile) {
    Write-Host "✓ 配置文件存在" -ForegroundColor Green
    
    # 显示关键配置
    Write-Host ""
    Write-Host "关键配置信息:" -ForegroundColor Cyan
    Write-Host "  数据库: jdbc:postgresql://127.0.0.1:5432/embedding" -ForegroundColor White
    Write-Host "  Redis: 120.53.45.251:6379" -ForegroundColor White
    Write-Host "  模型: qwen-plus (通义千问)" -ForegroundColor White
} else {
    Write-Host "✗ 配置文件不存在" -ForegroundColor Red
    exit 1
}

# 步骤4：构建项目
Write-Host ""
Write-Host "[步骤4/5] 构建项目..." -ForegroundColor Yellow
Write-Host "执行命令: mvn clean package -DskipTests" -ForegroundColor Cyan
Write-Host "请在新终端窗口执行此命令，或按任意键继续..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# 步骤5：启动项目
Write-Host ""
Write-Host "[步骤5/5] 启动项目..." -ForegroundColor Yellow
Write-Host "执行命令: mvn spring-boot:run" -ForegroundColor Cyan
Write-Host "请在新终端窗口执行此命令，或按任意键继续..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# 显示API测试命令
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "项目启动完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "API测试命令:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. 测试常规API:" -ForegroundColor Yellow
Write-Host "curl -X POST http://localhost:8080/kui/chat ``" -ForegroundColor White
Write-Host "  -H 'Content-Type: application/json' ``" -ForegroundColor White
Write-Host "  -d '{``" -ForegroundColor White
Write-Host "    `"messages`": {``" -ForegroundColor White
Write-Host "      `"content`": `"请给出一个快速排序的模板`",``" -ForegroundColor White
Write-Host "      `"role`": `"user`"``" -ForegroundColor White
Write-Host "    }``" -ForegroundColor White
Write-Host "  }'" -ForegroundColor White
Write-Host ""
Write-Host "2. 测试流式API:" -ForegroundColor Yellow
Write-Host "curl -X POST http://localhost:8080/stream/api/workflow ``" -ForegroundColor White
Write-Host "  -H 'Content-Type: application/json' ``" -ForegroundColor White
Write-Host "  -H 'Accept: application/x-ndjson' ``" -ForegroundColor White
Write-Host "  -d '{``" -ForegroundColor White
Write-Host "    `"messages`": {``" -ForegroundColor White
Write-Host "      `"content`": `"请给出一个快速排序的模板`",``" -ForegroundColor White
Write-Host "      `"role`": `"user`"``" -ForegroundColor White
Write-Host "    }``" -ForegroundColor White
Write-Host "  }'" -ForegroundColor White
Write-Host ""
Write-Host "3. 访问Web界面:" -ForegroundColor Yellow
Write-Host "http://localhost:8080" -ForegroundColor White
Write-Host ""
Write-Host "常见问题:" -ForegroundColor Cyan
Write-Host "1. 如果端口8080被占用，修改application.yml中的server.port" -ForegroundColor White
Write-Host "2. 如果Redis连接失败，检查网络和防火墙设置" -ForegroundColor White
Write-Host "3. 如果模型调用失败，检查API密钥是否有效" -ForegroundColor White
Write-Host ""
