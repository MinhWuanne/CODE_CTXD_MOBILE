local StrUtils = StrUtils or {}

function StrUtils.utf8len(input)
    local len  = string.len(input)
    local left = len
    local cnt  = 0
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    while left ~= 0 do
        local tmp = string.byte(input, -left)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - i
                break
            end
            i = i - 1
        end
        cnt = cnt + 1
    end
    return cnt
end

function StrUtils.utf8StrSize( input , font_size )
    local len  = string.len(input)
    local left = len
    local _size = 0
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    while left ~= 0 do
        local tmp = string.byte(input, -left)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - i
                break
            end
            i = i - 1
        end
        if i > 1 then
            _size = _size + font_size
        else
            _size = _size + font_size / 2
        end
    end
    return _size
end

--[[
    label
]]

--纵向
local Directions = { Vertical = 1 , Horizontal = 2 }
function StrUtils.utf8PageArr(input,size,font_size, direction)
    local len  = string.len(input)
    local left = len
    local cnt  = 0
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    local pages = {}
    local width = size.x
    local height = size.y
    height = height - font_size
    local _size = 0
    local cur_str = nil
    local last_idx = 1
    local start = nil
    print("start")
    local strs = ""
    local tempstr = ""
    local row = 1
    while left ~= 0 do
        local tmp = string.byte(input, -left)
        start = -left
        local i   = #arr
            while arr[i] do
                if tmp >= arr[i] then
                    left = left - i
                    break
                end
                i = i - 1
            end

            if i > 1 then
                _size = font_size
            else
                _size = font_size / 2
            end

            cur_str = string.sub(input,start,start + i - 1)
            
            if cur_str == "\n" then
                width = size.x
                height = height - font_size - 4
                row = row + 1
                if height < 0 then
                    height = size.y - font_size
                    pages[#pages + 1] = strs
                    last_idx = -left
                    strs = ""
                else
                    strs = strs..cur_str
                end
            else
                width = width - _size
                if width < 0 then
                    width = size.x - _size
                    height = height - font_size - 4
                    row = row + 1
                    if height < 0 then
                        height = size.y - font_size
                        left = left + i
                        pages[#pages + 1] = strs
                        last_idx = -left
                        strs = ""
                    else
                        strs = strs..cur_str
                    end
                else
                    strs = strs..cur_str
                end
            end
    end
    if strs:len() >0 then
        pages[#pages + 1] = strs
    end
    print("over")
    return pages,row
end

function StrUtils.utf8fill( input,row_max_num,target_num )
    local len  = string.len(input)
    local left = len
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    local size = nil
    local total = 0
    local output = clone(input)
    while left ~= 0 do
        local tmp = string.byte(input, -left)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - i
                break
            end
            i = i - 1
        end

        if i > 1 then
            size = 1
        else
            size = 0.5
        end
        total = total + size
    end

    while total < target_num do
        output = output.."  "
        total = total + 0.5
    end
    return output
end

--[[
    rich_str
    <FONT template=new_special2 size=30 texture=Data/Font/wenzi_jianbian_huodetanchu.jpg>
    <FRAME file=Data/Art/UI_new/func_common_other.plist scale=1.0>%s</FRAME>
]]
--[[
    Analysis && Calculate
]]
function StrUtils.getRichAttr( rich_item )
    local attr = nil
    local s_pos = 1
    local e_pos = rich_item:find(" ")
    local str = rich_item:sub(s_pos + 1, e_pos - 1)

    --text:
    if str == "FONT" then
        attr = StrUtils.getRichTextAttr( rich_item )
    else
        attr = StrUtils.getRichPicAttr( rich_item )
    end
    
    return attr
end

function StrUtils.getRichTextAttr( str )
    local rich_attr = {}
    -- print("getRichTextAttr->>>>>>>>>>>>>>>>>>>>>>>>>")
    -- print(str)
    local e_pos = str:find(">")
    local s_pos = e_pos + 1
    local tempstr = str:sub(7,e_pos - 1)
    local attrs = string.split(tempstr, " ")

    --attr
    for i=1,#attrs do
        local attr = attrs[i]
        local values = string.split(attr, "=")
        rich_attr[values[1]] = values[2]
    end

    --content
    e_pos = str:find("</")
    tempstr = str:sub(s_pos,e_pos - 1)
    rich_attr.content = tempstr

    local sign = string.split(rich_attr.template, "_")
    local last_str = sign[#sign]

    --固定死的字符文本
    if last_str == tostring(tonumber(last_str)) and tonumber(last_str) > 15 then
        rich_attr.size = last_str
        rich_attr.o_template = table.concat( sign, "_", 1, #sign - 1 )
    end
    rich_attr.size = tonumber(rich_attr.size)
    rich_attr.scale = 1 --后面根据scale折算成文字尺寸(size = 18, scale = 0.6,则 最终size = math.floor(18* 0.6))
    return rich_attr
end

function StrUtils.getRichPicAttr( str )
    local rich_attr = {}
    local e_pos = str:find(">")
    local s_pos = e_pos + 1
    local tempstr = str:sub(8,e_pos - 1)
    local attrs = string.split(tempstr, " ")

    --attr
    for i=1,#attrs do
        local attr = attrs[i]
        local values = string.split(attr, "=")
        rich_attr[values[1]] = values[2]
    end

    rich_attr.scale = rich_attr.scale or 1

    --pic
    e_pos = str:find("<")
    tempstr = str:sub(s_pos,e_pos - 1)
    rich_attr.pic = tempstr

    --size
    local scale = rich_attr.scale --后面根据scale折算成文字尺寸(最终scale = scale* 0.6(缩放scale))
    local temp_node = display.newFrame()
    temp_node:SetFileInfo(rich_attr.file)
    temp_node:SetFrame(rich_attr.pic)
    temp_node:SetLocalScale(scale)

    rich_attr.size = temp_node:GetSize()
    rich_attr.size.x = rich_attr.size.x * scale
    rich_attr.size.y = rich_attr.size.y * scale
    print("ItemSize:  ")
    print(rich_attr.size)
    return rich_attr
end

function StrUtils.getRichAttrs( rich_str )
    --将富文本空串强制转化成空格富文本
    rich_str = rich_str:gsub("></","> </")
    local temp = rich_str:gsub("><",">shengyifeiyu<")
    local rich_strs = string.split(temp,"shengyifeiyu")
    local attrs = {}

    for i=1,#rich_strs do
        local rich_str = rich_strs[i]
        local attr = StrUtils.getRichAttr(rich_str)
        attrs[#attrs + 1] = attr
    end

    return attrs
end

function StrUtils.utf8PageRichPages(rich_items, size, direction)
    local count = #rich_items
    local pages = {}
    local width = size.x
    local height = size.y
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    local rich_package = {}
    local total_size = cc.p(0,0)
    local max_y = 0
    local function inputItemSize( rich_item,cur_str,font_size,_size,left,last_idx,offset )

        if max_y < font_size then
            max_y = font_size 
        end
        local interval = 0
        if cur_str and cur_str == "\n" then
            width = size.x
            height = height - max_y - interval
            if height < 0 then
                height = size.y - max_y
                pages[#pages + 1] = rich_package
                total_size.x = total_size.x + size.x
                total_size.y = total_size.y + size.y + interval
                last_idx = -left
                rich_package = {}
                max_y = 0
            elseif not rich_package[#rich_package] or (rich_package[#rich_package].content ~= rich_item.content) then
                rich_package[#rich_package + 1] = rich_item
            end
        else
            width = width - _size
            if width < 0 then
                width = size.x - _size
                height = height - max_y - interval
                total_size.x = total_size.x + size.x
                if height < 0 then
                    height = size.y - max_y
                    total_size.y = total_size.y + size.y + interval
                    left = left + offset
                    pages[#pages + 1] = rich_package
                    last_idx = -left
                    rich_package = {}
                    max_y = 0
                elseif not rich_package[#rich_package] or (rich_package[#rich_package].content ~= rich_item.content) then
                    rich_package[#rich_package + 1] = rich_item
                end
            elseif not rich_package[#rich_package] or (rich_package[#rich_package].content ~= rich_item.content) then
                rich_package[#rich_package + 1] = rich_item
            end
        end
        -- print("-----------------------------><-------------------------------------")
        -- print(cur_str)
        -- print(width)
        -- print(height)
        return left,last_idx
    end

    for i=1,count do
        local rich_item = rich_items[i]
        local input = rich_item.content
        local font_size = rich_item.size

        --pic
        if not input then
            inputItemSize(rich_item,nil,font_size,font_size,1,1,1)
        --text
        else
            local len  = string.len(input)
            local left = len
            local _size = 0
            local cur_str = nil
            local last_idx = 1
            local start = nil            
            local tempstr = ""

            --content layout
            while left ~= 0 do
                local tmp = string.byte(input, -left)
                start = -left
                local i  = #arr
                while arr[i] do
                    if tmp >= arr[i] then
                        left = left - i
                        break
                    end
                    i = i - 1
                end

                if i > 1 then
                    _size = font_size
                else
                    _size = font_size / 2
                end

                cur_str = string.sub(input,start,start + i - 1)
                
                left,last_idx = inputItemSize(rich_item,cur_str,font_size,_size,left,last_idx,i)
            end
        end
    end
    if #rich_package > 0 then
        pages[#pages + 1] = rich_package
        rich_package = {}
        total_size.x = total_size.x + size.x - width
        total_size.y = total_size.y + size.y - height
    end
    pages.total_size = total_size
    -- print("over")
    return pages
end

--[[
    Translation table to rich
]]
function StrUtils.translateFromItemToString( rich_item )
    local string = ""

    --text
    if rich_item.content then
        if rich_item.scale ~= 1 then
            rich_item.size = math.floor(rich_item.size * rich_item.scale)
            if rich_item.o_template then
                rich_item.template = rich_item.o_template
            end 
        end
        string = Utils.GenerateHtmlStr({rich_item.content, rich_item.template, rich_item.size})

    --pic
    else
        string = "<FRAME file="..rich_item.file.." scale="..rich_item.scale..">"..rich.pic.."</FRAME>"
    end
    return string
end

function StrUtils.richTextAdapter( rich_strs,size,max_page )

    if not rich_strs or not rich_strs:find("</") then
        return rich_strs
    end
    max_page = max_page or cc.p(0,1)

    if max_page.x <= 0 then
        max_page.x = 9999
    end

    if max_page.y <= 0 then
        max_page.y = 9999
    end

    local rich_items = StrUtils.getRichAttrs(rich_strs)
    local pages = StrUtils.utf8PageRichPages(rich_items, size, direction)
    local max_size = cc.p(size.x * max_page.x, size.y * max_page.y)
    local x_scale = math.min(max_size.x / pages.total_size.x,1)
    local y_scale = math.min(max_size.y / pages.total_size.y,1)

    local scale = math.min(x_scale,y_scale)
    if scale == 1 then 
        return rich_strs,#pages
    end

    local rich = ""
    for i=1,#rich_items do
        local rich_item = rich_items[i]
        rich_item.scale = scale
        rich = rich..StrUtils.translateFromItemToString( rich_item )
    end
    -- rich = rich_strs
    return rich,#pages
end

return StrUtils