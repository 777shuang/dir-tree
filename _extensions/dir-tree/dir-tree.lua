local function has_value(tab, val)
    for _, value in ipairs(tab) do
        if value == val then
            return true
        end
    end
    return false
end

-- 再帰的にリストを処理して文字列のテーブルを作る関数
local function process_list(items, depth_states)
    local lines = {}
    local count = #items

    for i, item in ipairs(items) do
        local is_last = (i == count)

        -- アイテム内の各要素（通常は Plain か Para）を処理
        for _, block in ipairs(item) do
            if block.tag == "BulletList" then
                -- 入れ子のリストがある場合は再帰
                -- 現在の要素が最後なら、その下の階層では「│」を書かないよう true を渡す
                table.insert(depth_states, is_last)
                local sub_lines = process_list(block.content, depth_states)
                for _, sl in ipairs(sub_lines) do
                    table.insert(lines, sl)
                end
                table.remove(depth_states) -- 戻るときに状態を破棄
            else
                local name = pandoc.utils.stringify(block)

                -- インデント部分の構築
                local prefix = ""
                for d = 1, #depth_states do
                    if depth_states[d] then
                        prefix = prefix .. "    "
                    else
                        prefix = prefix .. "│   "
                    end
                end

                local connector = is_last and "└── " or "├── "
                table.insert(lines, prefix .. connector .. name)
            end
        end
    end
    return lines
end

function process_bullet_list(el)
    local result_lines = {}

    for _, root in ipairs(el.content) do
        local root_name = ""
        local sub_list = nil

        -- ルートの名前と、その下のリストを分離
        for _, block in ipairs(root) do
            if block.tag == "BulletList" then
                sub_list = block
            else
                root_name = pandoc.utils.stringify(block)
            end
        end

        table.insert(result_lines, root_name)
        if sub_list then
            local tree_body = process_list(sub_list.content, {})
            for _, line in ipairs(tree_body) do
                table.insert(result_lines, line)
            end
        end
    end
    return table.concat(result_lines, "\n")
end

function Div(el)
    if el.classes and has_value(el.classes, "dir-tree") then
        lines = {}

        for _, value in ipairs(el.content) do
            if value.tag == "BulletList" then
                table.insert(lines, process_bullet_list(value))
            end
        end
        return pandoc.CodeBlock(table.concat(lines, "\n"))
    end
    return el
end
