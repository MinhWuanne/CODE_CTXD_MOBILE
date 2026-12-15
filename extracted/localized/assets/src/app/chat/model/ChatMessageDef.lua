local ChatMessageDef = class("ChatMessageDef")

function ChatMessageDef:Init()
    self.channel_type = ChatChannelType.NONE

    self.from_type = ChatTalkerType.NONE
    self.from_id = -1
    self.from_name = ""
    self.from_official = ""
    self.from_pic = ""
    self.from_is_counsellor = false
    self.from_force = 0

    self.to_type = ChatTalkerType.NONE
    self.to_id = -1
    self.to_name = ""   --target
    
    self.timestamp = 0
    
    self.node_in_widget = nil
    self.node_in_widget_mini = nil

    self.html_string = ""
end

function ChatMessageDef:AddSender_()
    if ChatTalkerType.PLAYER == self.from_type then
        self.html_string = "<" .. CustomTag.SENDER .. " id=" .. self.from_id .." channel=" .. self.channel_type .. " official=" .. (self.from_official or "") .. " isCounsellor=" .. tostring(self.from_is_counsellor) .. " force=" .. self.from_force .. ">" .. self.from_name .. "</" .. CustomTag.SENDER .. ">" .. self.html_string
    elseif ChatTalkerType.SYSTEM == self.from_type then
        self.html_string = "<" .. CustomTag.SENDER_SYSTEM .. "></" .. CustomTag.SENDER_SYSTEM .. ">" .. self.html_string
    end
end

function ChatMessageDef:SearchCity_(font_template, size)
    if nil == ChatMgr.city_list then
        ChatMgr.city_list = {}
        for id, city in pairs(CfgMgr.citylist) do
            table.insert(ChatMgr.city_list, {id, wolf.TranslateMgr:GetInstance():GetText(city.name)})
        end
        local function SortByCityNameLength(cityInfoA, cityInfoB)
            return string.len(cityInfoA[2]) > string.len(cityInfoB[2])
        end
        table.sort(ChatMgr.city_list, SortByCityNameLength)

        ChatMgr.crossWorldPrefix = wolf.TranslateMgr:GetInstance():GetText("chat_crossworld")
    end

    local crossWorldPrefixLen = string.len(ChatMgr.crossWorldPrefix)

    local function search_city_func(id, name)
        local i = 1
        local j = 0
        local insert_string = ""
        while true do
		    i, j = string.find(self.html_string, name, i)
		    if nil == i or j <= i then break end
            if i - crossWorldPrefixLen > 0 then
                if string.sub(self.html_string, i - crossWorldPrefixLen, i - 1) == ChatMgr.crossWorldPrefix then
                    i = i - crossWorldPrefixLen
                    id = id + 10000
                end
            end
		    insert_string = "</FONT><" .. CustomTag.CITY .. " id=" .. id .. "></" .. CustomTag.CITY .. "><FONT template=" .. font_template .. " size=" .. size .. ">"
		    self.html_string = string.sub(self.html_string, 1, i - 1) .. insert_string .. string.sub(self.html_string, j + 1)
		    i = i + string.len(insert_string)
        end
	end

    for _, cityInfo in pairs(ChatMgr.city_list) do
	    search_city_func(cityInfo[1], cityInfo[2])
    end
end

function ChatMessageDef:SearchModuleLink_(font_template)

end

return ChatMessageDef
