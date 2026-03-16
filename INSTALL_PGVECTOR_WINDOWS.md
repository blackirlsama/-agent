# pgvector Windows安装指南

## 方案一：使用预编译版本（推荐）

### 1. 下载pgvector预编译文件

访问以下链接下载对应PostgreSQL版本的pgvector：

- GitHub Releases: https://github.com/pgvector/pgvector/releases
- 选择与你的PostgreSQL版本匹配的zip文件
  - 例如：PostgreSQL 14 → pgvector-0.x.x-windows-x64-pg14.zip

### 2. 安装步骤

1. **解压下载的zip文件**

2. **复制文件到PostgreSQL目录**：
   ```
   将以下文件复制到PostgreSQL安装目录：
   
   - vector.dll → C:\Program Files\PostgreSQL\14\lib\
   - vector.control → C:\Program Files\PostgreSQL\14\share\extension\
   - vector--*.sql → C:\Program Files\PostgreSQL\14\share\extension\
   ```

3. **重启PostgreSQL服务**：
   ```powershell
   # 以管理员身份运行PowerShell
   net stop postgresql-x64-14
   net start postgresql-x64-14
   ```

4. **验证安装**：
   ```sql
   -- 连接到PostgreSQL
   psql -U postgres
   
   -- 检查扩展是否可用
   SELECT * FROM pg_available_extensions WHERE name = 'vector';
   
   -- 安装扩展
   CREATE EXTENSION vector;
   
   -- 验证
   SELECT * FROM pg_extension WHERE extname = 'vector';
   ```

## 方案二：使用Docker（最简单）

### 1. 停止本地PostgreSQL服务

```powershell
# 以管理员身份运行
net stop postgresql-x64-14
```

### 2. 使用Docker运行带pgvector的PostgreSQL

```powershell
# 拉取并运行容器
docker run -d `
  --name kui-postgres `
  -e POSTGRES_PASSWORD=080355 `
  -e POSTGRES_USER=postgres `
  -e POSTGRES_DB=embedding `
  -p 5432:5432 `
  pgvector/pgvector:pg16

# 等待容器启动
Start-Sleep -Seconds 10

# 验证容器运行
docker ps | findstr kui-postgres
```

### 3. 执行建表脚本

```powershell
# 进入项目目录
cd c:\Users\79924\Downloads\KUI-main\KUI-main

# 执行建表脚本
docker exec -i kui-postgres psql -U postgres -d embedding < create_table_complete.sql
```

### 4. 修改项目配置

修改 `src/main/resources/application.yml`：

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/embedding
    username: postgres
    password: 080355
    driver-class-name: org.postgresql.Driver
```

## 方案三：使用Stack Builder（图形界面）

### 1. 打开Stack Builder

从PostgreSQL安装目录运行Stack Builder

### 2. 选择扩展

1. 选择你的PostgreSQL服务器
2. 在"Spatial Extensions"分类下找到"PostGIS Bundle"
3. 勾选并安装（PostGIS包含pgvector）

### 3. 重启服务

安装完成后重启PostgreSQL服务

## 验证安装成功

执行以下SQL验证：

```sql
-- 1. 检查扩展是否可用
SELECT * FROM pg_available_extensions WHERE name = 'vector';

-- 2. 安装扩展
CREATE EXTENSION vector;

-- 3. 验证安装
SELECT * FROM pg_extension WHERE extname = 'vector';

-- 4. 测试功能
SELECT '[1,2,3]'::vector;
```

## 常见问题

### 问题1：找不到vector.dll

**解决方案**：
- 确认文件已复制到正确的lib目录
- 检查PostgreSQL版本是否匹配
- 确认文件权限正确

### 问题2：服务无法启动

**解决方案**：
- 检查PostgreSQL日志文件
- 确认所有文件都已正确复制
- 尝试重新安装PostgreSQL

### 问题3：权限不足

**解决方案**：
```sql
-- 授予超级用户权限
ALTER USER postgres WITH SUPERUSER;
```

## 推荐方案

**如果遇到困难，强烈推荐使用Docker方案**：

优点：
- 无需手动安装
- 环境隔离
- 一键启动
- 版本兼容性好

缺点：
- 需要安装Docker Desktop
- 占用额外资源

## 下一步

安装完成后，执行以下步骤：

1. 运行 `create_table_complete.sql` 创建表
2. 启动KuiCoding项目
3. 测试API接口
