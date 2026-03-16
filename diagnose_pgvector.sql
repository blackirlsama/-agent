-- ========================================
-- PostgreSQL pgvector 诊断脚本
-- ========================================

-- 1. 检查PostgreSQL版本
SELECT version();

-- 2. 检查已安装的扩展
SELECT * FROM pg_extension;

-- 3. 检查pgvector扩展是否可用
SELECT * FROM pg_available_extensions WHERE name = 'vector';

-- 4. 检查当前数据库
SELECT current_database();

-- 5. 检查当前用户权限
SELECT current_user, session_user;

-- 6. 检查schema权限
SELECT nspname, has_schema_privilege(current_user, nspname, 'CREATE') as can_create
FROM pg_namespace
WHERE nspname NOT LIKE 'pg_%' AND nspname != 'information_schema';
