# KuiCoding - 多智能体代码助手

<p align="center">
  <img src="./kui.png" alt="KuiCoding mascot sunflower" width="280">
</p>

<p align="center">
  <strong>基于 Spring Boot + LangChain4j + LangGraph4j 的企业级多智能体代码助手</strong>
</p>

<p align="center">
  <a href="#-项目概述">项目概述</a> •
  <a href="#-核心特性">核心特性</a> •
  <a href="#-架构设计">架构设计</a> •
  <a href="#-快速开始">快速开始</a> •
  <a href="#-开发指南">开发指南</a> •
  <a href="#-最佳实践">最佳实践</a>
</p>

---

## 📖 目录

- [项目概述](#-项目概述)
- [核心特性](#-核心特性)
- [架构设计](#-架构设计)
  - [系统架构](#系统架构)
  - [核心组件](#核心组件)
  - [工作流设计](#工作流设计)
  - [数据流分析](#数据流分析)
- [技术栈](#-技术栈)
- [快速开始](#-快速开始)
  - [环境要求](#环境要求)
  - [安装部署](#安装部署)
  - [配置说明](#配置说明)
- [API文档](#-api文档)
- [开发指南](#-开发指南)
  - [项目结构](#项目结构)
  - [核心模块详解](#核心模块详解)
  - [扩展开发](#扩展开发)
- [最佳实践](#-最佳实践)
- [性能优化](#-性能优化)
- [故障排查](#-故障排查)
- [常见问题](#-常见问题)
- [项目路线图](#-项目路线图)
- [贡献指南](#-贡献指南)
- [许可证](#-许可证)

---

## 🎯 项目概述

### 什么是KuiCoding？

KuiCoding 是一个**企业级多智能体代码助手**，它将意图识别、代码生成/调试、知识检索与Web搜索串联成一个可编排的工作流。通过 LangGraph4j 实现智能体间的协调与路由，结合 Redis 会话记忆、PgVector 向量库与 Tavily Web 搜索，为开发者提供可扩展、可自定义的 AI 编程体验。

### 核心价值

- **🤖 多智能体协作**：不同智能体负责不同领域，实现专业化分工
- **🔄 智能工作流编排**：基于意图识别的自动路由，支持复杂任务分解
- **⚡ 实时流式输出**：打字机效果的实时响应，提升用户体验
- **🧠 知识增强**：RAG技术结合向量数据库，提供精准的知识检索
- **🛠️ 高度可扩展**：模块化设计，易于添加新智能体和功能

### 适用场景

- **代码生成与优化**：自动生成高质量代码，并提供优化建议
- **代码调试与修复**：智能分析代码问题，提供修复方案
- **知识检索与推荐**：基于知识库的模板和最佳实践推荐
- **技术问答**：结合Web搜索的实时技术问题解答
- **企业内部知识库**：定制化的企业级代码助手

---

## 🚀 核心特性

### 1. 多智能体编排系统

```
用户请求 → 意图识别 → 智能路由 → 专业智能体处理 → 文本规范化 → 流式输出
```

**支持的智能体**：
- **IntentAgent**: 意图识别（问题求解/代码调试/模板推荐/其他）
- **CodeAgent**: 代码生成与验证
- **DebugAgent**: 代码调试与修复
- **KnowledgeAgent**: 知识检索与推荐
- **OtherAgent**: 通用问答
- **WebSearchAgent**: 网络搜索

### 2. LangChain4j深度集成

- **统一模型管理**：支持OpenAI、通义千问等多种大模型
- **流式输出**：实时响应，打字机效果
- **Chat Memory**：多轮对话上下文管理
- **RAG ContentRetriever**：检索增强生成

### 3. 流式输出架构

```java
// 观察者模式实现实时推送
WorkflowStreamRegistry → WorkflowStreamObserver → ResponseBodyEmitter → 前端
```

**优势**：
- 降低首字延迟，提升用户体验
- 支持长时间生成任务
- 实时错误反馈

### 4. Redis会话记忆

- **持久化存储**：多轮对话上下文不丢失
- **多线程支持**：支持多个会话并发
- **派生Memory**：支持任务隔离（如测试生成与代码生成分离）

### 5. PgVector RAG系统

- **向量检索**：基于语义相似度的精准检索
- **自动文档加载**：启动时自动导入知识库
- **智能分块**：递归分割，保持语义完整性

### 6. 自动代码验证

```java
// CodeSolveNode的核心流程
1. 并发生成测试用例 + 代码草案
2. 验证代码是否通过测试用例
3. 失败则重新生成修正代码
4. 返回最终验证通过的代码
```

### 7. 可配置提示词系统

- **YAML格式**：易于编辑和维护
- **热切换**：无需重启即可更新提示词
- **分层管理**：支持多层级提示词组织

---

## 🏗 架构设计

### 系统架构

```
┌─────────────────────────────────────────────────────────────┐
│                        前端应用层                              │
│                   (Web/Mobile/Desktop)                       │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                      API网关层                                │
│          CodeController / WorkflowController                 │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                      服务层                                   │
│    GraphExecutionService / WorkflowService                   │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                   工作流编排层                                │
│              MainWorkflowGraph (LangGraph4j)                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │
│  │ Intent   │  │  Code    │  │  Debug   │  │Knowledge │    │
│  │  Node    │→ │  Node    │  │  Node    │  │  Node    │    │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘    │
│         ↓             ↓             ↓             ↓          │
│  ┌──────────────────────────────────────────────────────┐   │
│  │            TextualNormsNode (流式输出)                │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                     智能体层                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │
│  │ Intent   │  │  Code    │  │  Debug   │  │Knowledge │    │
│  │  Agent   │  │  Agent   │  │  Agent   │  │  Agent   │    │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘    │
│  ┌──────────┐  ┌──────────┐                                 │
│  │  Other   │  │WebSearch │                                 │
│  │  Agent   │  │  Agent   │                                 │
│  └──────────┘  └──────────┘                                 │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                   基础设施层                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │
│  │  Redis   │  │PostgreSQL│  │  Model   │  │  Tools   │    │
│  │  Memory  │  │ PgVector │  │ Provider │  │  & Util  │    │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘    │
└─────────────────────────────────────────────────────────────┘
```

### 核心组件

#### 1. 工作流编排器 (MainWorkflowGraph)

**职责**：
- 定义工作流节点和边
- 管理状态流转
- 实现条件路由

**关键代码**：
```java
StateGraph<WorkflowState> work = new StateGraph<>(WorkflowState.SCHEMA, serializer)
    .addNode("IntentRecognitionNode", node_async(intentRecognitionNode))
    .addNode("CodeSolveNode", node_async(codeSolveNode))
    .addConditionalEdges("IntentRecognitionNode", edge_async(state -> {
        String intent = state.intentRecognition().orElse("OTHER");
        // 路由逻辑
        return routeToNode(intent);
    }))
    .addEdge("CodeSolveNode", "TextualNormsNode")
    .addEdge("TextualNormsNode", END);
```

#### 2. 状态管理器 (WorkflowState)

**状态结构**：
```java
public class WorkflowState extends MessagesState<ChatMessage> {
    // 对话历史
    private List<ChatMessage> messages;
    // 会话ID
    private String threadId;
    // 识别的意图
    private String intentRecognition;
}
```

#### 3. 流式输出系统

**组件协作**：
```
WorkflowService (创建Emitter)
    ↓
WorkflowStreamRegistry (注册Observer)
    ↓
TextualNormsNode (流式生成)
    ↓
WorkflowStreamObserver (实时推送)
    ↓
ResponseBodyEmitter (发送到前端)
```

#### 4. 智能体基类

**所有智能体的共同特征**：
```java
@AiService(
    wiringMode = EXPLICIT,
    chatModel = "openAiChatModel",
    streamingChatModel = "openAiStreamingChatModel",
    chatMemory = "chatMemory",
    chatMemoryProvider = "chatMemoryProvider"
)
public interface BaseAgent {
    @SystemMessage("{{systemPrompt}}")
    String chat(@MemoryId String memoryId, 
                @UserMessage String message, 
                @V("systemPrompt") String prompt);
}
```

### 工作流设计

#### 完整工作流流程

```mermaid
flowchart TD
    Start([用户请求]) --> IntentRecognition{意图识别}
    
    IntentRecognition -->|PROBLEM_SOLVING| CodeSolve[代码生成节点]
    IntentRecognition -->|CODE_DEBUGGING| Debug[代码调试节点]
    IntentRecognition -->|TEMPLATE_RECOMMENDATION| Knowledge[知识检索节点]
    IntentRecognition -->|OTHER| Other[通用问答节点]
    
    CodeSolve --> TextNorms[文本规范化]
    Debug --> TextNorms
    Knowledge --> TextNorms
    Other --> TextNorms
    
    TextNorms --> End([返回结果])
    
    style Start fill:#E3F2FD,stroke:#1976D2
    style End fill:#E3F2FD,stroke:#1976D2
    style IntentRecognition fill:#BBDEFB,stroke:#1565C0
    style TextNorms fill:#E8F5E8,stroke:#2E7D32
```

#### 节点详细说明

**1. IntentRecognitionNode**
- **功能**：识别用户意图
- **输入**：用户消息
- **输出**：意图类型（PROBLEM_SOLVING/CODE_DEBUGGING/TEMPLATE_RECOMMENDATION/OTHER）
- **实现**：调用IntentAgent，使用意图识别提示词

**2. CodeSolveNode**
- **功能**：生成并验证代码
- **流程**：
  1. 并发生成测试用例和代码草案
  2. 验证代码是否通过测试
  3. 失败则重新生成修正代码
  4. 返回最终验证通过的代码
- **特点**：使用派生Memory隔离不同任务

**3. DebugNode**
- **功能**：调试和修复代码
- **输入**：错误代码和错误信息
- **输出**：问题分析和修复方案
- **特点**：支持代码解释和调试两种模式

**4. KnowledgeRetrievalNode**
- **功能**：知识检索和推荐
- **技术**：RAG + PgVector
- **配置**：minScore=0.5, maxResults=10

**5. OtherNode**
- **功能**：通用问答
- **特点**：可集成Web搜索（当前已注释）

**6. TextualNormsNode**
- **功能**：文本规范化和流式输出
- **实现**：调用StreamingChatModel，实时推送结果
- **特点**：所有节点的最终汇聚点

### 数据流分析

#### 请求处理流程

```
1. 用户发送请求
   POST /stream/api/workflow
   {
     "threadId": "xxx",
     "messages": {"content": "...", "role": "user"}
   }

2. WorkflowService处理
   - 创建ResponseBodyEmitter
   - 注册WorkflowStreamObserver
   - 构建初始WorkflowState
   - 启动工作流

3. 工作流执行
   - IntentRecognitionNode识别意图
   - 根据意图路由到对应节点
   - 节点调用对应Agent处理
   - TextualNormsNode流式生成

4. 流式输出
   - 每次部分响应触发onPartialResponse
   - 通过Observer推送到前端
   - 最终响应触发onCompleteResponse

5. 返回结果
   - 前端接收NDJSON流
   - 实时渲染UI
   - 显示最终结果
```

#### 状态流转

```
初始状态
{
  messages: [UserMessage],
  threadId: "xxx",
  intentRecognition: null
}
    ↓
IntentRecognitionNode后
{
  messages: [UserMessage],
  threadId: "xxx",
  intentRecognition: "PROBLEM_SOLVING"
}
    ↓
CodeSolveNode后
{
  messages: [UserMessage, AiMessage(code), AiMessage(verify)],
  threadId: "xxx",
  intentRecognition: "PROBLEM_SOLVING"
}
    ↓
TextualNormsNode后
{
  messages: [UserMessage, AiMessage(code), AiMessage(verify), AiMessage(final)],
  threadId: "xxx",
  intentRecognition: "PROBLEM_SOLVING"
}
```

---

## 🛠 技术栈

### 核心框架

| 技术 | 版本 | 用途 |
|------|------|------|
| Spring Boot | 3.5.7 | 应用框架 |
| LangChain4j | 1.0.1-beta6 | AI服务框架 |
| LangGraph4j | 1.6.0-beta6 | 工作流编排 |

### 数据存储

| 技术 | 用途 |
|------|------|
| Redis 6+ | 会话记忆存储 |
| PostgreSQL 14+ | 向量数据库（pgvector扩展） |

### AI模型

| 模型 | 用途 |
|------|------|
| 通义千问 | 主模型（兼容OpenAI API） |
| Tavily | Web搜索引擎 |

### 工具库

| 库 | 用途 |
|------|------|
| Lombok | 简化代码 |
| Jackson | JSON处理 |
| SnakeYAML | YAML解析 |
| PdfBox | PDF文档解析 |

---

## 🚀 快速开始

### 环境要求

- **Java**: 17+
- **Maven**: 3.9+
- **Redis**: 6+
- **PostgreSQL**: 14+（需安装pgvector扩展）
- **Tavily API Key**: 可选（用于Web搜索）

### 安装部署

#### 1. 克隆项目

```bash
git clone https://github.com/<your-org>/kui.git
cd kui
```

#### 2. 准备数据库

```sql
-- 创建数据库
CREATE DATABASE embedding;

-- 连接数据库
\c embedding

-- 安装pgvector扩展
CREATE EXTENSION IF NOT EXISTS vector;

-- 创建向量存储表
CREATE TABLE IF NOT EXISTS embedding_store (
    id bigserial PRIMARY KEY,
    embedding vector(1024),
    text text,
    metadata jsonb
);
```

#### 3. 启动Redis

```bash
# 使用Docker
docker run -d -p 6379:6379 redis:latest

# 或使用本地安装
redis-server
```

#### 4. 配置密钥

编辑 `src/main/resources/application.yml`：

```yaml
langchain4j:
  open-ai:
    chat-model:
      api-key: ${QWEN_API_KEY}  # 通义千问API Key
    embedding-model:
      api-key: ${EMBEDDING_API_KEY}  # 嵌入模型API Key
  web-search-engine:
    tavily:
      api-key: ${TAVILY_API_KEY}  # Tavily API Key（可选）
```

或使用环境变量：

```bash
export QWEN_API_KEY="your-api-key"
export EMBEDDING_API_KEY="your-api-key"
export TAVILY_API_KEY="your-api-key"
```

#### 5. 构建项目

```bash
mvn clean package
```

#### 6. 运行应用

```bash
# 使用Maven
mvn spring-boot:run

# 或使用JAR
java -jar target/KUI-0.0.1-SNAPSHOT.jar
```

#### 7. 验证部署

```bash
# 测试常规API
curl -X POST http://localhost:8080/kui/chat \
  -H "Content-Type: application/json" \
  -d '{
    "messages": {
      "content": "请给出一个快速排序的模板",
      "role": "user"
    }
  }'

# 测试流式API
curl -X POST http://localhost:8080/stream/api/workflow \
  -H "Content-Type: application/json" \
  -H "Accept: application/x-ndjson" \
  -d '{
    "messages": {
      "content": "请给出一个快速排序的模板",
      "role": "user"
    }
  }'
```

### 配置说明

#### 核心配置项

```yaml
# 模型配置
langchain4j:
  open-ai:
    chat-model:
      base-url: https://dashscope.aliyuncs.com/compatible-mode/v1
      model-name: qwen-plus
      log-requests: true
      log-responses: true
    streaming-chat-model:
      base-url: https://dashscope.aliyuncs.com/compatible-mode/v1
      model-name: qwen-plus

# Redis配置
langchain4j:
  community:
    redis:
      host: localhost
      port: 6379

# 数据库配置
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/embedding
    username: postgres
    password: root

# 知识库配置
kui:
  content:
    auto-load-on-startup: true  # 启动时自动加载知识库
    base-path: content          # 知识库路径

# 日志配置
logging:
  level:
    dev.langchain4j: debug
    com.example.kui: info
```

#### 环境变量

| 变量名 | 说明 | 必需 |
|--------|------|------|
| QWEN_API_KEY | 通义千问API密钥 | 是 |
| EMBEDDING_API_KEY | 嵌入模型API密钥 | 是 |
| TAVILY_API_KEY | Tavily搜索API密钥 | 否 |

---

## 📡 API文档

### 1. 常规对话API

**端点**: `POST /kui/chat`

**请求示例**:
```json
{
  "threadId": "optional-thread-id",
  "messages": {
    "content": "请给出二叉树层序遍历模板",
    "role": "user"
  }
}
```

**响应示例**:
```json
{
  "message": "以下是二叉树层序遍历的模板代码...",
  "intent": "TEMPLATE_RECOMMENDATION",
  "threadId": "auto-generated-or-reused"
}
```

**说明**:
- `threadId`: 可选，用于保持会话上下文
- 如果不提供`threadId`，系统会自动生成
- 响应中包含识别的意图类型

### 2. 流式对话API

**端点**: `POST /stream/api/workflow`

**请求头**:
- `Content-Type`: `application/json`
- `Accept`: `application/x-ndjson`

**请求示例**:
```json
{
  "threadId": "optional-thread-id",
  "messages": {
    "content": "请给出二叉树层序遍历模板",
    "role": "user"
  }
}
```

**响应格式**: NDJSON流（每行一个JSON对象）

```json
{"stage":"IntentRecognitionNode","node":"IntentRecognitionNode","content":"","intent":"TEMPLATE_RECOMMENDATION","threadId":"xxx","end":false,"timestamp":1234567890}
{"stage":"KnowledgeRetrievalNode","node":"KnowledgeRetrievalNode","content":"检索到相关模板...","intent":"TEMPLATE_RECOMMENDATION","threadId":"xxx","end":false,"timestamp":1234567891}
{"stage":"TextualNormsNode","node":"TextualNormsNode","content":"以下是","intent":"TEMPLATE_RECOMMENDATION","threadId":"xxx","end":false,"timestamp":1234567892}
{"stage":"TextualNormsNode","node":"TextualNormsNode","content":"以下是二叉树层序遍历模板...","intent":"TEMPLATE_RECOMMENDATION","threadId":"xxx","end":true,"timestamp":1234567893}
```

**字段说明**:
- `stage`: 当前阶段
- `node`: 节点名称
- `content`: 内容（增量）
- `intent`: 识别的意图
- `threadId`: 会话ID
- `end`: 是否结束（true表示最后一个数据块）

### 3. Web搜索API

**端点**: `POST /kui/search`

**请求**: 文本字符串

**响应**: Tavily搜索结果结合LLM生成的答案

### 4. 留言API

**端点**: `POST /kui/liuyan`

**请求**: 文本字符串

**功能**: 将用户留言存入Redis List，用于收集反馈

---

## 👨‍💻 开发指南

### 项目结构

```
KUI/
├── pom.xml                          # Maven配置
├── README.md                        # 项目文档
├── src/
│   ├── main/
│   │   ├── java/com/example/kui/
│   │   │   ├── KuiApplication.java              # Spring Boot入口
│   │   │   ├── agents/                          # 智能体层
│   │   │   │   ├── core/                        # 核心智能体
│   │   │   │   │   ├── CodeAgent.java
│   │   │   │   │   ├── DebugAgent.java
│   │   │   │   │   ├── IntentAgent.java
│   │   │   │   │   ├── KnowledgeAgent.java
│   │   │   │   │   ├── OtherAgent.java
│   │   │   │   │   ├── TextualNormsAgent.java
│   │   │   │   │   └── WebSearchAgent.java
│   │   │   │   └── tools/                       # 智能体工具
│   │   │   │       └── CommentTool.java
│   │   │   ├── common/                          # 通用组件
│   │   │   │   ├── dto/                         # 数据传输对象
│   │   │   │   │   ├── ChatRequest.java
│   │   │   │   │   ├── ChatResponse.java
│   │   │   │   │   └── WorkflowStreamChunk.java
│   │   │   │   └── enums/                       # 枚举类型
│   │   │   │       └── PromptKey.java
│   │   │   ├── config/                          # 配置层
│   │   │   │   ├── AgentConfig.java
│   │   │   │   ├── LangChainConfig.java
│   │   │   │   └── WebSearchConfig.java
│   │   │   ├── controller/                      # 控制器层
│   │   │   │   ├── CodeController.java
│   │   │   │   └── WorkflowController.java
│   │   │   ├── graph/                           # 工作流层
│   │   │   │   ├── nodes/                       # 工作流节点
│   │   │   │   │   ├── CodeSolveNode.java
│   │   │   │   │   ├── DebugNode.java
│   │   │   │   │   ├── IntentRecognitionNode.java
│   │   │   │   │   ├── KnowledgeRetrievalNode.java
│   │   │   │   │   ├── OtherNode.java
│   │   │   │   │   ├── TextualNormsNode.java
│   │   │   │   │   └── WebSearchNode.java
│   │   │   │   ├── state/                       # 状态管理
│   │   │   │   │   └── WorkflowState.java
│   │   │   │   └── workflows/                   # 工作流定义
│   │   │   │       └── MainWorkflowGraph.java
│   │   │   ├── memory/                          # 内存管理
│   │   │   │   └── RedisChatMemoryStore.java
│   │   │   ├── services/                        # 服务层
│   │   │   │   ├── GraphExecutionService.java
│   │   │   │   └── WorkflowService.java
│   │   │   ├── streaming/                       # 流式输出
│   │   │   │   ├── WorkflowStreamObserver.java
│   │   │   │   └── WorkflowStreamRegistry.java
│   │   │   └── util/                            # 工具类
│   │   │       ├── ChatMessageUtil.java
│   │   │       ├── ExecutorUtil.java
│   │   │       └── PromptUtil.java
│   │   └── resources/
│   │       ├── application.yml                  # 应用配置
│   │       ├── prompt/                          # 提示词模板
│   │       │   ├── code-agent.yml
│   │       │   ├── debug-agent.yml
│   │       │   ├── intent-agent.yml
│   │       │   ├── knowledge-agent.yml
│   │       │   ├── other-agent.yml
│   │       │   └── text-agent.yml
│   │       ├── static/                          # 静态文件
│   │       │   └── index.html
│   │       └── content/                         # 知识库文档
│   └── test/                                    # 测试代码
│       └── java/com/example/kui/
│           └── KuiApplicationTests.java
└── target/                                      # 构建产物
```

### 核心模块详解

#### 1. 智能体层 (agents/)

**设计理念**: 每个智能体专注于特定领域，通过`@AiService`注解声明式定义。

**示例**:
```java
@AiService(
    wiringMode = EXPLICIT,
    chatModel = "openAiChatModel",
    streamingChatModel = "openAiStreamingChatModel",
    chatMemory = "chatMemory",
    chatMemoryProvider = "chatMemoryProvider"
)
public interface CodeAgent {
    @SystemMessage("{{systemPrompt}}")
    String chat(@MemoryId String memoryId, 
                @UserMessage String message, 
                @V("systemPrompt") String prompt);
}
```

**关键特性**:
- `@MemoryId`: 会话记忆标识
- `@UserMessage`: 用户输入
- `@V`: 变量注入
- `@SystemMessage`: 系统提示词

#### 2. 工作流层 (graph/)

**核心组件**:
- `MainWorkflowGraph`: 工作流定义和编译
- `WorkflowState`: 状态管理
- `NodeAction`: 节点接口

**工作流定义示例**:
```java
StateGraph<WorkflowState> work = new StateGraph<>(WorkflowState.SCHEMA, serializer)
    .addNode("IntentRecognitionNode", node_async(intentRecognitionNode))
    .addEdge(START, "IntentRecognitionNode")
    .addConditionalEdges("IntentRecognitionNode", edge_async(state -> {
        String intent = state.intentRecognition().orElse("OTHER");
        return routeToNode(intent);
    }))
    .addEdge("TextualNormsNode", END);
```

#### 3. 流式输出系统 (streaming/)

**观察者模式实现**:
```java
// 观察者接口
public interface WorkflowStreamObserver {
    void onTextualUpdate(String content, String intent, boolean end);
}

// 注册表
@Component
public class WorkflowStreamRegistry {
    private final Map<String, WorkflowStreamObserver> observers = new ConcurrentHashMap<>();
    
    public void register(String threadId, WorkflowStreamObserver observer) {
        observers.put(threadId, observer);
    }
    
    public Optional<WorkflowStreamObserver> get(String threadId) {
        return Optional.ofNullable(observers.get(threadId));
    }
}
```

#### 4. 内存管理 (memory/)

**Redis会话记忆**:
```java
@Repository
public class RedisChatMemoryStore implements ChatMemoryStore {
    @Autowired
    private StringRedisTemplate redisTemplate;
    
    public List<ChatMessage> getMessages(Object threadId) {
        String message = redisTemplate.opsForValue().get(threadId.toString());
        return ChatMessageDeserializer.messagesFromJson(message);
    }
    
    public void updateMessages(Object threadId, List<ChatMessage> list) {
        String message = ChatMessageSerializer.messagesToJson(list);
        redisTemplate.opsForValue().set(threadId.toString(), message, Duration.ofDays(2));
    }
}
```

### 扩展开发

#### 1. 新增智能体

**步骤1**: 创建智能体接口
```java
@AiService(
    wiringMode = EXPLICIT,
    chatModel = "openAiChatModel",
    streamingChatModel = "openAiStreamingChatModel",
    chatMemory = "chatMemory",
    chatMemoryProvider = "chatMemoryProvider"
)
public interface ReviewAgent {
    @SystemMessage("{{systemPrompt}}")
    String review(@MemoryId String memoryId,
                  @UserMessage String message,
                  @V("systemPrompt") String prompt);
}
```

**步骤2**: 创建对应节点
```java
@Component
public class ReviewNode implements NodeAction<WorkflowState> {
    @Autowired
    private ReviewAgent reviewAgent;
    
    @Autowired
    private PromptUtil promptUtil;
    
    @Override
    public Map<String, Object> apply(WorkflowState state) throws Exception {
        String threadId = state.threadId().orElseThrow();
        String message = state.lastMessage().map(Object::toString).orElse("");
        String reply = reviewAgent.review(threadId, message, 
                                         promptUtil.getPrompt(PromptKey.REVIEW));
        return Map.of("messages", List.of(AiMessage.from(reply)));
    }
}
```

**步骤3**: 在MainWorkflowGraph中注册
```java
.addNode("ReviewNode", node_async(reviewNode))
.addConditionalEdges("IntentRecognitionNode", edge_async(state -> {
    String intent = state.intentRecognition().orElse("OTHER");
    if (intent.equals("CODE_REVIEW")) {
        return "ReviewNode";
    }
    // ...
}))
.addEdge("ReviewNode", "TextualNormsNode")
```

**步骤4**: 添加提示词
```yaml
# src/main/resources/prompt/review-agent.yml
prompts:
  review:
    system: |
      你是一个专业的代码审查专家...
```

**步骤5**: 更新PromptKey枚举
```java
public enum PromptKey {
    // ...
    REVIEW("review-agent", "prompts.review.system");
}
```

#### 2. 新增工具

**步骤1**: 创建工具类
```java
@Component
public class CodeAnalysisTool {
    @Tool("分析代码复杂度")
    public String analyzeComplexity(String code) {
        // 实现代码复杂度分析
        return "复杂度分析结果...";
    }
}
```

**步骤2**: 在智能体中注册
```java
@AiService(
    wiringMode = EXPLICIT,
    chatModel = "openAiChatModel",
    tools = "codeAnalysisTool"  // 注册工具
)
public interface CodeAgent {
    // ...
}
```

#### 3. 自定义工作流

**示例**: 添加并行处理节点
```java
.addNode("ParallelProcessingNode", node_async(state -> {
    // 并行处理多个任务
    CompletableFuture<String> task1 = CompletableFuture.supplyAsync(() -> {
        return agent1.process(state);
    });
    
    CompletableFuture<String> task2 = CompletableFuture.supplyAsync(() -> {
        return agent2.process(state);
    });
    
    CompletableFuture.allOf(task1, task2).join();
    
    return Map.of(
        "messages", List.of(
            AiMessage.from(task1.get()),
            AiMessage.from(task2.get())
        )
    );
}))
```

---

## 🎯 最佳实践

### 1. 提示词设计

**原则**:
- 清晰明确的角色定义
- 具体的任务描述
- 结构化的输出要求
- 适当的示例

**示例**:
```yaml
prompts:
  solve-problem:
    system: |
      你是一个专业的Java后端开发专家，专注于解决企业级应用开发问题。
      
      核心能力：
      - Spring Boot应用开发
      - 微服务架构设计
      - 数据库设计与优化
      
      输出要求：
      - 必须使用JSON格式返回
      - 包含问题分析和解决方案
      - 提供可执行的代码示例
```

### 2. 会话管理

**最佳实践**:
```java
// 使用有意义的threadId
String threadId = userId + "-" + sessionId;

// 及时清理过期会话
@Scheduled(fixedRate = 3600000) // 每小时
public void cleanExpiredSessions() {
    // 清理超过24小时未活跃的会话
}

// 使用派生Memory隔离任务
String testMemoryId = threadId + "-test";
String chatMemoryId = threadId + "-chat";
```

### 3. 错误处理

**推荐做法**:
```java
@Override
public Map<String, Object> apply(WorkflowState state) throws Exception {
    try {
        // 业务逻辑
        String result = agent.chat(threadId, message, prompt);
        return Map.of("messages", List.of(AiMessage.from(result)));
    } catch (AIModelException e) {
        log.error("AI模型调用失败", e);
        // 降级处理
        return Map.of("messages", List.of(AiMessage.from("抱歉，服务暂时不可用")));
    } catch (Exception e) {
        log.error("节点执行异常", e);
        throw e;
    }
}
```

### 4. 性能优化

**并发控制**:
```java
// 使用有界线程池
ExecutorService executor = new ThreadPoolExecutor(
    10,  // 核心线程数
    50,  // 最大线程数
    60L, TimeUnit.SECONDS,
    new LinkedBlockingQueue<>(100),
    new ThreadPoolExecutor.CallerRunsPolicy()
);
```

**缓存策略**:
```java
// 缓存常用提示词
@Cacheable(value = "prompts", key = "#promptKey")
public String getPrompt(PromptKey promptKey) {
    // ...
}

// 缓存向量检索结果
@Cacheable(value = "embeddings", key = "#query")
public List<TextSegment> retrieve(String query) {
    // ...
}
```

### 5. 监控和日志

**详细日志**:
```java
@Override
public Map<String, Object> apply(WorkflowState state) throws Exception {
    long startTime = System.currentTimeMillis();
    String threadId = state.threadId().orElse("unknown");
    
    log.info("[{}] Node {} started", threadId, this.getClass().getSimpleName());
    
    try {
        Map<String, Object> result = doApply(state);
        long duration = System.currentTimeMillis() - startTime;
        log.info("[{}] Node {} completed in {}ms", threadId, 
                this.getClass().getSimpleName(), duration);
        return result;
    } catch (Exception e) {
        log.error("[{}] Node {} failed: {}", threadId, 
                 this.getClass().getSimpleName(), e.getMessage(), e);
        throw e;
    }
}
```

---

## ⚡ 性能优化

### 1. 模型调用优化

**并发调用**:
```java
// 并发调用多个模型
CompletableFuture<String> future1 = CompletableFuture.supplyAsync(() -> 
    model1.generate(input), executor);
CompletableFuture<String> future2 = CompletableFuture.supplyAsync(() -> 
    model2.generate(input), executor);

CompletableFuture.allOf(future1, future2).join();
```

**批量处理**:
```java
// 批量生成嵌入向量
List<String> texts = Arrays.asList("text1", "text2", "text3");
List<Embedding> embeddings = embeddingModel.embedAll(texts);
```

### 2. 向量检索优化

**索引优化**:
```sql
-- 创建向量索引
CREATE INDEX ON embedding_store USING ivfflat (embedding vector_cosine_ops);
```

**参数调优**:
```java
EmbeddingStoreContentRetriever.builder()
    .embeddingStore(pgVectorEmbeddingStore)
    .embeddingModel(embeddingModel)
    .minScore(0.5)      // 提高阈值，减少无效检索
    .maxResults(10)     // 限制返回数量
    .build();
```

### 3. 内存优化

**Redis配置**:
```yaml
spring:
  redis:
    timeout: 3000
    lettuce:
      pool:
        max-active: 20
        max-idle: 10
        min-idle: 5
```

**会话清理**:
```java
@Scheduled(cron = "0 0 2 * * ?")  // 每天凌晨2点
public void cleanOldSessions() {
    // 清理超过7天的会话
    redisTemplate.execute((RedisCallback<Void>) connection -> {
        connection.keyCommands().del(/* old keys */);
        return null;
    });
}
```

### 4. JVM调优

**推荐参数**:
```bash
java -jar target/KUI-0.0.1-SNAPSHOT.jar \
  -Xms2g \
  -Xmx4g \
  -XX:+UseG1GC \
  -XX:MaxGCPauseMillis=200 \
  -XX:+HeapDumpOnOutOfMemoryError
```

---

## 🔧 故障排查

### 常见问题

#### 1. 模型调用失败

**症状**: AI模型调用超时或返回错误

**排查步骤**:
```bash
# 检查API密钥
echo $QWEN_API_KEY

# 测试API连接
curl -X POST https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions \
  -H "Authorization: Bearer $QWEN_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen-plus","messages":[{"role":"user","content":"test"}]}'

# 查看日志
tail -f logs/application.log | grep "AI模型"
```

**解决方案**:
- 检查API密钥是否正确
- 检查网络连接
- 增加超时时间
- 实现重试机制

#### 2. Redis连接失败

**症状**: 会话记忆无法保存或读取

**排查步骤**:
```bash
# 检查Redis状态
redis-cli ping

# 检查Redis配置
redis-cli config get "*"

# 测试连接
redis-cli set test "hello"
redis-cli get test
```

**解决方案**:
- 确认Redis服务已启动
- 检查防火墙设置
- 验证连接配置

#### 3. 向量检索无结果

**症状**: 知识检索节点返回空结果

**排查步骤**:
```sql
-- 检查数据是否导入
SELECT COUNT(*) FROM embedding_store;

-- 检查向量维度
SELECT vector_dims(embedding) FROM embedding_store LIMIT 1;

-- 测试相似度检索
SELECT text, 1 - (embedding <=> '[0.1,0.2,...]'::vector) as similarity
FROM embedding_store
ORDER BY similarity DESC
LIMIT 5;
```

**解决方案**:
- 确认文档已导入
- 检查向量维度是否匹配
- 调整minScore阈值

#### 4. 流式输出中断

**症状**: 流式输出中途停止或报错

**排查步骤**:
```bash
# 查看观察者注册情况
# 在WorkflowStreamRegistry中添加日志

# 检查前端连接
curl -N http://localhost:8080/stream/api/workflow \
  -H "Accept: application/x-ndjson" \
  -d '{"messages":{"content":"test","role":"user"}}'
```

**解决方案**:
- 检查网络连接稳定性
- 增加超时时间
- 实现断线重连

### 性能问题

#### 1. 响应缓慢

**诊断**:
```bash
# 启用详细日志
logging.level.com.example.kui=debug

# 监控JVM
jstat -gc <pid> 1000

# 分析线程
jstack <pid> > thread_dump.txt
```

**优化**:
- 增加线程池大小
- 优化数据库查询
- 启用缓存

#### 2. 内存泄漏

**诊断**:
```bash
# 生成堆转储
jmap -dump:format=b,file=heap.hprof <pid>

# 分析堆转储
jhat heap.hprof
```

**优化**:
- 检查大对象创建
- 优化集合使用
- 及时释放资源

---

## ❓ 常见问题

### Q1: 如何切换到其他大模型？

**A**: 修改`application.yml`配置：
```yaml
langchain4j:
  open-ai:
    chat-model:
      base-url: https://api.openai.com/v1  # OpenAI
      # base-url: https://api.deepseek.com/v1  # DeepSeek
      # base-url: https://api.minimax.chat/v1  # Minimax
      api-key: ${YOUR_API_KEY}
      model-name: gpt-4  # 或其他模型名称
```

### Q2: 如何添加自定义知识库？

**A**: 将文档放入`src/main/resources/content/`目录，支持：
- Markdown文件 (.md)
- 文本文件 (.txt)
- PDF文件 (.pdf)

系统启动时会自动加载并建立向量索引。

### Q3: 如何实现多租户隔离？

**A**: 使用不同的threadId前缀：
```java
String threadId = tenantId + "-" + userId + "-" + sessionId;
```

### Q4: 如何限制用户请求频率？

**A**: 实现限流拦截器：
```java
@Component
public class RateLimitInterceptor implements HandlerInterceptor {
    @Override
    public boolean preHandle(HttpServletRequest request, 
                            HttpServletResponse response, 
                            Object handler) {
        // 实现限流逻辑
        return true;
    }
}
```

### Q5: 如何监控智能体执行情况？

**A**: 添加自定义监听器：
```java
@Component
public class AgentExecutionListener {
    @EventListener
    public void onNodeExecution(NodeExecutionEvent event) {
        // 记录执行指标
        metricsService.record(event);
    }
}
```

---

## 🗺 项目路线图

### v1.0 (当前版本)
- ✅ 多智能体协作框架
- ✅ 流式输出支持
- ✅ RAG知识检索
- ✅ Redis会话记忆
- ✅ 基础API接口

### v1.1 (计划中)
- 🔄 智能体间通信机制
- 🔄 增强的错误处理
- 🔄 性能监控面板
- 🔄 多模型支持

### v1.2 (规划中)
- 📋 插件系统
- 📋 可视化工作流编辑器
- 📋 企业级权限管理
- 📋 多租户支持

### v2.0 (远期目标)
- 📋 自主学习和优化
- 📋 多模态支持
- 📋 分布式部署
- 📋 企业级SLA保障

---

## 🤝 贡献指南

### 开发环境设置

```bash
# 克隆项目
git clone https://github.com/<your-org>/kui.git
cd kui

# 安装依赖
mvn clean install

# 运行测试
mvn test

# 启动开发服务器
mvn spring-boot:run
```

### 代码规范

- 遵循Google Java Style Guide
- 使用Lombok简化代码
- 编写单元测试
- 添加必要的注释

### 提交规范

```
feat: 添加新功能
fix: 修复bug
docs: 文档更新
style: 代码格式调整
refactor: 代码重构
test: 测试相关
chore: 构建/工具相关
```

### Pull Request流程

1. Fork项目
2. 创建特性分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'feat: add amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建Pull Request

---

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

---

## 🙏 致谢

感谢以下开源项目：
- [Spring Boot](https://spring.io/projects/spring-boot)
- [LangChain4j](https://github.com/langchain4j/langchain4j)
- [LangGraph4j](https://github.com/bsorrentino/langgraph4j)
- [PostgreSQL](https://www.postgresql.org/)
- [Redis](https://redis.io/)

---

<p align="center">
  <strong>KuiCoding - 让多智能体开发更简单 🚀</strong>
</p>

<p align="center">
  Made with ❤️ by the KuiCoding Team
</p>
