local has_value
has_value = function(t, target)
	for _, v in pairs(t) do
		if v == target then
			return true
		end
	end
	return false
end
local add_table
add_table = function(a, b)
	return table.move(b, 1, #b, #a + 1, a)
end
local _anon_func_0 = function(d)
	if d then
		return "    "
	else
		return "│   "
	end
end
local process_list
process_list = function(items, depth_states)
	local lines = { }
	local count = #items
	for i, item in ipairs(items) do
		local is_last = (i == count)
		for _index_0 = 1, #item do
			local block = item[_index_0]
			if block.tag == "BulletList" then
				depth_states[#depth_states + 1] = is_last
				local sub_lines = process_list(block.content, depth_states)
				add_table(lines, sub_lines)
				table.remove(depth_states)
			else
				local name = pandoc.utils.stringify(block)
				local prefix_tbl
				do
					local _accum_0 = { }
					local _len_0 = 1
					for _index_1 = 1, #depth_states do
						local d = depth_states[_index_1]
						_accum_0[_len_0] = (_anon_func_0(d))
						_len_0 = _len_0 + 1
					end
					prefix_tbl = _accum_0
				end
				local prefix = table.concat(prefix_tbl)
				local connector
				if is_last then
					connector = "└── "
				else
					connector = "├── "
				end
				lines[#lines + 1] = prefix .. connector .. name
			end
		end
	end
	return lines
end
local process_bullet_list
process_bullet_list = function(el)
	local result_lines = { }
	local _list_0 = el.content
	for _index_0 = 1, #_list_0 do
		local root = _list_0[_index_0]
		local root_name = ""
		local sub_list = nil
		for _index_1 = 1, #root do
			local block = root[_index_1]
			if block.tag == "BulletList" then
				sub_list = block
			else
				root_name = pandoc.utils.stringify(block)
			end
		end
		result_lines[#result_lines + 1] = root_name
		if sub_list then
			add_table(result_lines, process_list(sub_list.content, { }))
		end
	end
	return table.concat(result_lines, "\n")
end
Div = function(el)
	if el.classes and has_value(el.classes, "dir-tree") then
		local lines = { }
		local _list_0 = el.content
		for _index_0 = 1, #_list_0 do
			local val = _list_0[_index_0]
			if val.tag == "BulletList" then
				lines[#lines + 1] = process_bullet_list(val)
			end
		end
		return pandoc.CodeBlock(table.concat(lines, "\n"))
	end
	return el
end
