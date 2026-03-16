-- ========================================
-- KuiCoding pgvector 完整建表脚本
-- ========================================

-- 步骤1：连接到数据库（如果还没有连接）
-- \c embedding

-- 步骤2：安装pgvector扩展（如果还没有安装）
CREATE EXTENSION IF NOT EXISTS vector;

-- 步骤3：验证扩展是否安装成功
SELECT * FROM pg_extension WHERE extname = 'vector';

-- 步骤4：删除已存在的表（如果有）
DROP TABLE IF EXISTS embedding_store CASCADE;

-- 步骤5：创建向量存储表
CREATE TABLE embedding_store (
    id bigserial PRIMARY KEY,
    embedding vector(1024),
    text text,
    metadata jsonb,
    created_at timestamp DEFAULT CURRENT_TIMESTAMP
);

-- 步骤6：创建向量索引（IVFFlat）
CREATE INDEX idx_embedding_store_embedding 
ON embedding_store 
USING ivfflat (embedding vector_cosine_ops) 
WITH (lists = 100);

-- 步骤7：创建元数据索引
CREATE INDEX idx_embedding_store_metadata 
ON embedding_store USING gin (metadata);

-- 步骤8：添加表注释
COMMENT ON TABLE embedding_store IS '向量存储表，用于RAG检索';
COMMENT ON COLUMN embedding_store.embedding IS '1024维向量嵌入';
COMMENT ON COLUMN embedding_store.text IS '原始文本内容';
COMMENT ON COLUMN embedding_store.metadata IS '元数据信息（JSON格式）';

-- 步骤9：验证表创建
SELECT 
    table_name,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'embedding_store'
ORDER BY ordinal_position;

-- 步骤10：插入测试数据
INSERT INTO embedding_store (embedding, text, metadata)
VALUES (
    array_fill(0.1, ARRAY[1024])::vector(1024),
    '测试文本',
    '{"source": "test", "type": "demo"}'::jsonb
);

-- 步骤11：查询测试
SELECT id, text, metadata, vector_dims(embedding) as dimensions
FROM embedding_store
LIMIT 1;

-- 步骤12：清空测试数据
DELETE FROM embedding_store;

-- 完成！
SELECT 'Table created successfully!' as status;
