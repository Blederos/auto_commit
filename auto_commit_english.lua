-- auto_commit_english.lua
-- 功能：指定英文单词和中文词句在输入完成时自动上屏
-- 英文词库：lua/auto_commit_english.dict.yaml
-- 中文词库：lua/auto_commit_chinese.dict.yaml

local auto_commit = {}

-- 读取 dict.yaml 格式的词库文件，返回 {编码 = 词条} 的表
local function load_dict(filepath)
    local words = {}
    local f = io.open(filepath, "r")
    if not f then
        return words
    end

    local header_passed = false
    for line in f:lines() do
        -- 跳过 YAML 头部（--- 之前的内容）
        if not header_passed then
            if line:match("^%-%-%-") then
                header_passed = true
            end
        else
            -- 跳过注释、空行、YAML 元数据
            if line and not line:match("^%s*#") and not line:match("^%s*$")
               and not line:match("^name:") and not line:match("^version:")
               and not line:match("^sort:") and not line:match("^%.%.%.") then
                -- 提取 tab 分隔的两个字段：编码\t词条
                local code, text = line:match("^(%S+)\t(%S+)")
                if code and text then
                    words[code] = text
                end
            end
        end
    end
    f:close()
    return words
end

function auto_commit.init(env)
    local dir = rime_api.get_user_data_dir() .. "/lua/"

    -- 加载英文词库（编码和词条相同，直接上屏编码）
    local en_words = load_dict(dir .. "auto_commit_english.dict.yaml")
    for code, text in pairs(en_words) do
        env.auto_words = env.auto_words or {}
        env.auto_words[code] = text
    end

    -- 加载中文词库（编码是拼音，词条是中文，上屏中文）
    local zh_words = load_dict(dir .. "auto_commit_chinese.dict.yaml")
    for code, text in pairs(zh_words) do
        env.auto_words = env.auto_words or {}
        env.auto_words[code] = text
    end
end

function auto_commit.func(key, env)
    local engine = env.engine
    local context = engine.context

    -- 只处理按键释放事件
    if not key:release() then
        return 2
    end

    -- 检查是否正在输入
    if not context:is_composing() then
        return 2
    end

    -- 获取当前输入
    local input = context.input

    -- 检查输入是否在自动上屏列表中
    local text = env.auto_words and env.auto_words[input]
    if text then
        -- 提交词条（英文为原词，中文为对应汉字）
        engine:commit_text(text)
        -- 清空输入缓冲区
        context:clear()
        return 1  -- 已处理
    end

    return 2  -- 未处理，交给其他处理器
end

return auto_commit
