-- module(..., package.seeall)

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
--
-- xml.lua - XML parser for use with the Corona SDK.
--
-- version: 1.2
--
-- CHANGELOG:
--
-- 1.2 - Created new structure for returned table
-- 1.1 - Fixed base directory issue with the loadFile() function.
--
-- NOTE: This is a modified version of Alexander Makeev's Lua-only XML parser
-- found here: http://lua-users.org/wiki/LuaXml
--
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------

local XmlParser = class("XmlParser")

function XmlParser.newNode(name)
    local node = {}
    node.___value = nil
    node.___name = name
    node.___children = {}
    node.___props = {}

    function node:value() return self.___value end
    function node:setValue(val) self.___value = val end
    function node:name() return self.___name end
    function node:setName(name) self.___name = name end
    function node:children() return self.___children end
    function node:numChildren() return #self.___children end
    function node:addChild(child)
        if self[child:name()] ~= nil then
            if type(self[child:name()].name) == "function" then
                local tempTable = {}
                table.insert(tempTable, self[child:name()])
                self[child:name()] = tempTable
            end
            table.insert(self[child:name()], child)
        else
            self[child:name()] = child
        end
        table.insert(self.___children, child)
    end
    function node:clearChildren( ... )
        for i=1, #self.___children do
            local name = self.___children[i]:name()
            self[name] = {}
        end
        self.___children = {}
    end
    function node:properties() return self.___props end
    function node:numProperties() return #self.___props end
    function node:addProperty(name, value)
        local lName = "@" .. name
        if self[lName] ~= nil then
        --     if type(self[lName]) == "string" then
        --         local tempTable = {}
        --         table.insert(tempTable, self[lName])
        --         self[lName] = tempTable
        --     end
        --     table.insert(self[lName], value)
            self[lName] = value
        else
            self[lName] = value
            table.insert(self.___props, { name = name, value = self[name] })
        end

    end
    function node:getProperty(name)
        local lName = "@" .. name
        return self[lName]
    end
    return node
end

function XmlParser:ToXmlString(value)
    value = string.gsub(value, "&", "&amp;"); -- '&' -> "&amp;"
    value = string.gsub(value, "<", "&lt;"); -- '<' -> "&lt;"
    value = string.gsub(value, ">", "&gt;"); -- '>' -> "&gt;"
    value = string.gsub(value, "\"", "&quot;"); -- '"' -> "&quot;"
    value = string.gsub(value, "([^%w%&%;%p%\t% ])",
        function(c)
            return string.format("&#x%X;", string.byte(c))
        end);
    return value;
end

function XmlParser:FromXmlString(value)
    value = string.gsub(value, "&#x([%x]+)%;",
        function(h)
            return string.char(tonumber(h, 16))
        end);
    value = string.gsub(value, "&#([0-9]+)%;",
        function(h)
            return string.char(tonumber(h, 10))
        end);
    value = string.gsub(value, "&quot;", "\"");
    value = string.gsub(value, "&apos;", "'");
    value = string.gsub(value, "&gt;", ">");
    value = string.gsub(value, "&lt;", "<");
    value = string.gsub(value, "&amp;", "&");
    return value;
end

function XmlParser:ParseArgs(node, s)
    string.gsub(s, "(%w+)=([\"'])(.-)%2", function(w, _, a)
        node:addProperty(w, self:FromXmlString(a))
    end)
end

function XmlParser:ParseXmlText(xmlText)
    local stack = {}
    local top = self.newNode()
    table.insert(stack, top)
    local ni, c, label, xarg, empty
    local i, j = 1, 1
    while true do
        ni, j, c, label, xarg, empty = string.find(xmlText, "<(%/?)([%w_:]+)(.-)(%/?)>", i)
        if not ni then break end
        local text = string.sub(xmlText, i, ni - 1);
        if not string.find(text, "^%s*$") then
            local lVal = (top:value() or "") .. self:FromXmlString(text)
            stack[#stack]:setValue(lVal)
        end
        if empty == "/" then -- empty element tag
            local lNode = self.newNode(label)
            self:ParseArgs(lNode, xarg)
            top:addChild(lNode)
        elseif c == "" then -- start tag
            local lNode = self.newNode(label)
            self:ParseArgs(lNode, xarg)
            table.insert(stack, lNode)
            top = lNode
        else -- end tag
            local toclose = table.remove(stack) -- remove top

            top = stack[#stack]
            if #stack < 1 then
                error("XmlParser: nothing to close with " .. label)
            end
            if toclose:name() ~= label then
                error("XmlParser: trying to close " .. toclose.name .. " with " .. label)
            end
            top:addChild(toclose)
        end
        i = j + 1
    end
    local text = string.sub(xmlText, i);
    if #stack > 1 then
        error("XmlParser: unclosed " .. stack[#stack]:name())
    end
    return top
end

function XmlParser:loadFile(xmlFilename, base)
    local path = xmlFilename
    local hFile = cc.FileUtils:getInstance():getStringFromFile(path)
    if hFile then
        local xmlText = hFile
        return self:ParseXmlText(xmlText), nil
    else
        return nil
    end
end

-- 参数: strIndent分隔符;  addEndNewLine: 是否在末尾插入空行
function XmlParser:saveFile(xmlFilename, rootNode, strIndent, addEndNewLine)
    if strIndent == nil then
        strIndent="\t"
    end
    local strNewLine = "\n"
    local hFile, err = io.open(xmlFilename, "w");
    if hFile and not err then
        hFile:write("<?xml version=\'1.0\' encoding=\'UTF-8\'?>\n")
        local function writeNode(node, indentNum)
            local numAttr = node:numProperties()
            local numChild = node:numChildren()
            local strTotal=""
            local strFront = ""
            local strBack = ""
            local name = node:name()
            if(name ~= nil) then
                indentNum = indentNum + 1
                strFront = strFront .. "<" .. name
                if(numAttr ~= 0) then
                    local keys = {}
                    for k, v in pairs(node) do
                        if(string.find(k, "@")) then
                            k = string.sub(k, 2)
                            table.insert(keys, k)   
                        end
                    end
                    local function SortKey(a, b)
                        return a < b
                    end
                    table.sort(keys, SortKey)
                    for i=1, #keys do
                        strFront = strFront .. " " .. keys[i] .. "=\"" .. node["@" .. keys[i]] .. "\""
                    end
                end
                if(numChild ~= 0) then 
                    strFront = strFront .. ">"
                    strBack = "</" .. name .. ">" .. strBack
                    for i=0, indentNum-1 do
                        strFront = strIndent .. strFront
                        strBack = strIndent .. strBack
                    end
                    strBack = strBack                
                else
                    strFront = strFront .. " />"
                    strBack = ""
                    for i=0, indentNum-1 do
                        strFront = strIndent .. strFront
                    end
                end
            end
            strTotal = strTotal .. strFront
            for i=1, numChild do
                local child = node:children()[i]
                local _str = writeNode(child, indentNum)
                if i==1 then
                    if name == nil then
                        strTotal = strTotal  .. _str
                    else
                        strTotal = strTotal .. strNewLine .. _str
                    end    
                else
                    strTotal = strTotal .. strNewLine .. _str
                end
            end
            if numChild ~=0 and strBack ~= "" then
                strTotal = strTotal .. strNewLine
            end
            strTotal = strTotal .. strBack
            return strTotal
        end
        local s1 = writeNode(rootNode, -1)
        hFile:write(s1)
        -- 为符合python的输出风格
        if addEndNewLine == true then
            hFile:write(strNewLine)
        end
        hFile:flush()
        hFile:close()
    else
        print(err)
        return -1
    end
    return 0
end

return XmlParser
