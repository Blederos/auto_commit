# Rime 雾凇拼音自动上屏插件

在中文输入法模式下，输入指定英文单词或中文词句时**自动上屏**，无需手动选择候选词或按空格/回车。

## 功能特点

- ✅ **英文自动上屏**：输入 `hello`、`fn`、`Vec` 等编程关键字直接上屏
- ✅ **中文自动上屏**：输入全拼如 `nihao`、`xiugai` 直接上屏对应中文
- ✅ **双词库支持**：英文和中文独立词库，方便管理
- ✅ **完全离线**：所有数据处理在本地完成
- ✅ **高度可定制**：随时增删单词，重新部署即生效

## 文件结构

```
Rime/
├── rime_ice.custom.yaml              # 配置文件：注册处理器
└── lua/
    ├── auto_commit_english.lua       # Lua 脚本：核心逻辑
    ├── auto_commit_english.dict.yaml # 英文词库
    └── auto_commit_chinese.dict.yaml # 中文词库
```

## 安装步骤

### 1. 复制文件

将以下文件复制到 Rime 配置目录（`%APPDATA%\Rime\`）：

| 源文件 | 目标路径 |
|--------|----------|
| `rime_ice.custom.yaml` | `%APPDATA%\Rime\` |
| `auto_commit_english.lua` | `%APPDATA%\Rime\lua\` |
| `auto_commit_english.dict.yaml` | `%APPDATA%\Rime\lua\` |
| `auto_commit_chinese.dict.yaml` | `%APPDATA%\Rime\lua\` |

### 2. 重新部署

右键点击任务栏小狼毫图标 → **重新部署**

### 3. 验证安装

输入以下内容测试：

| 输入 | 预期结果 |
|------|----------|
| `hello` | 自动上屏 `hello` |
| `fn` | 自动上屏 `fn` |
| `nihao` | 自动上屏 `你好` |
| `xiugai` | 自动上屏 `修改` |

## 词库说明

### 英文词库 (`auto_commit_english.dict.yaml`)

包含以下分类：

- **Rust 关键字**：`fn`, `let`, `mut`, `impl`, `trait`, `async`, `await` 等
- **Rust 标准库类型**：`Vec`, `String`, `HashMap`, `Option`, `Result`, `Arc`, `Box` 等
- **Bevy 引擎核心**：`App`, `Commands`, `Query`, `Plugin`, `Resource`, `World` 等
- **Bevy 渲染/UI/物理/ECS**：各类组件和系统类型
- **通用编程关键字**：`class`, `interface`, `extends`, `import` 等
- **常用缩写**：`TODO`, `API`, `JSON`, `HTTP`, `UUID`, `RGB`, `FPS` 等

**格式**：
```yaml
hello	hello
fn	fn
Vec	Vec
```

### 中文词库 (`auto_commit_chinese.dict.yaml`)

包含以下分类：

- **日常用语**：`你好`, `谢谢`, `对不起`, `没关系`, `再见` 等
- **简短回复**：`好的`, `行的`, `不是`, `没有`, `可以` 等
- **时间频率**：`现在`, `马上`, `等一下`, `明天`, `昨天` 等
- **编程相关**：`代码`, `编程`, `测试`, `数据`, `函数`, `变量` 等
- **开发操作**：`修改`, `保存`, `运行`, `调试`, `编译`, `配置` 等
- **UI/UX 术语**：`布局`, `样式`, `主题`, `颜色`, `动画`, `交互` 等

**格式**：
```yaml
nihao	你好
xiexie	谢谢
daima	代码
```

**注意**：
- 使用**全拼**，不使用简拼
- 必须是**多字词**（≥2字），不支持单字

## 自定义词库

### 添加英文单词

编辑 `lua/auto_commit_english.dict.yaml`，在 `...` 之后添加：

```yaml
myword	myword
another	another
```

保存后重新部署即可。

### 添加中文词句

编辑 `lua/auto_commit_chinese.dict.yaml`，添加：

```yaml
wodeci	我的词
```

**规则**：
- 编码（拼音）和词条用 **Tab** 分隔
- 使用全拼，如 `wodeci` 而非 `wdc`
- 词条内容必须 ≥2 个汉字
- 可在行首加 `#` 添加注释

### 删除词条

直接删除对应行，或在该行开头加 `#` 注释掉：

```yaml
# 这行被注释，不会生效
# hello	hello
```

## 工作原理

1. **初始化阶段**：Lua 脚本读取两个 `.dict.yaml` 文件，建立 `{编码: 词条}` 映射表
2. **输入阶段**：每次按键释放时，检查当前输入是否在映射表中
3. **匹配上屏**：如果匹配，直接提交对应词条，清空输入缓冲区
4. **未匹配**：继续正常输入流程，显示候选词列表

## 注意事项

### 编码冲突

- **英文与中文词库之间**：无冲突（英文编码是单词，中文编码是拼音）
- **同一词库内部**：避免重复编码，后者会覆盖前者

### 与 Rime 其他功能的配合

- **英文模式（Shift）**：不影响，切换后输入英文走正常流程
- **候选词选择**：只有匹配的编码才会自动上屏，其他输入正常显示候选
- **回车清屏**：输入未匹配的编码后按回车，仍可直接上屏原输入

### 性能

- 词库在输入法初始化时加载，不影响输入响应速度
- 内存占用：约 100-200KB（取决于词库大小）

## 故障排查

### 功能不生效

1. 检查文件是否复制到正确位置
2. 检查日志：`%APPDATA%\Rime\rime_ice.USERDATA\log\rime.log`
3. 确认重新部署成功（无报错提示）
4. 检查词库文件格式（Tab 分隔、UTF-8 编码）

### 某些单词不上屏

1. 确认单词在 `.dict.yaml` 文件中存在
2. 检查是否有编码重复（后者覆盖前者）
3. 检查是否使用了全拼（中文词库）

### 输入卡顿

- 词库过大时可能影响初始化速度
- 建议英文词库 < 1000 条，中文词库 < 500 条

## 更新日志

### 2026-05-11
- 初始版本
- 支持英文单词自动上屏
- 支持中文词句自动上屏
- 双词库独立管理

## 参考

- [Rime 官方文档](https://rime.im/docs/)
- [雾凇拼音 GitHub](https://github.com/iDvel/rime-ice)
- [librime-lua 文档](https://github.com/hchunhui/librime-lua/wiki/Scripting)

## 许可

与雾凇拼音使用相同许可。
