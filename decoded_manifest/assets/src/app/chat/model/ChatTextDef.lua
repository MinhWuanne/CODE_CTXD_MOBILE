local ChatTextDef = class("ChatTextDef", require "src.app.chat.model.ChatMessageDef")

function ChatTextDef:Init()
    (require "src.app.chat.model.ChatMessageDef").Init(self)

    self.content = ""
end

function ChatTextDef:SearchEmotion_(font_template, size)
    local i = 1
    local j = 0
    local insert_string = ""
    while true do
        i, j = string.find(self.html_string, "/%d%d%d", i)
        if nil == i  or j <= i then break end
        if "Indonesia" == ProductLine.UseNation or "Singapore" == ProductLine.UseNation or "America" == ProductLine.UseNation then
            insert_string = "</FONT><FRAME \"file\"=Data/Art/UI_new/func_chat_emotion_2.plist>" .. string.sub(self.html_string, i + 1, j) .. "</FRAME><FONT template=" .. font_template .. " size=" .. size ..">"
        else
            insert_string = "</FONT><ACTION \"file\"=Data/Art/UI_new/func_chat_emotion.action>" .. string.sub(self.html_string, i + 1, j) .. "</ACTION><FONT template=" .. font_template .. " size=" .. size ..">"
        end
        self.html_string = string.sub(self.html_string, 1, i - 1) .. insert_string .. string.sub(self.html_string, j + 1)
        i = i + string.len(insert_string)
    end
end

function ChatTextDef:SearchTag_(tag, font_template, size)
    local found = false
    local i = 1
    local j = 0
    local insert_string = ""

    while true do
        i, j = string.find(self.html_string, "/" .. tag .. ".-/", i)
        if nil == i or j <= i then break end
        insert_string = "</FONT><" .. tag .. " " .. string.sub(self.html_string, i + string.len(tag) + 2, j - 1) .. "></" .. tag .."><FONT \"template\"=" .. font_template .. " \"size\"=" .. size ..">"
        self.html_string = string.sub(self.html_string, 1, i - 1) .. insert_string .. string.sub(self.html_string, j + 1)
        i = i + string.len(insert_string)
        found = true
    end

    return found
end

function ChatTextDef:GenerateHTMLString(font_template, size)
    if "" == self.html_string then

        self.html_string = "<FONT template=" .. font_template .. " size=" .. size .. ">" .. self.content .. "</FONT>"

        local hasNationTag = self:SearchTag_(CustomTag.NATION, font_template, size)
        local hasPlayerTag = self:SearchTag_(CustomTag.PLAYER, font_template, size)
        local hasCityTag = self:SearchTag_(CustomTag.CITY, font_template, size)
        local hasHeroTag = self:SearchTag_(CustomTag.HERO, font_template, size)
        local hasTreasureTag = self:SearchTag_(CustomTag.TREASURE, font_template, size)
        local hasItemTag = self:SearchTag_(CustomTag.ITEM, font_template, size)

        if not (hasNationTag or hasPlayerTag or hasCityTag or hasHeroTag or hasTreasureTag or hasItemTag) then
            self:SearchEmotion_(font_template, size)
            self:SearchCity_(font_template, size)
        end

        self:AddSender_()
    else
 
        local i, j, font_template_original = string.find(self.html_string, "template=(.-) ")
        if font_template_original ~= font_template then
            string.gsub(self.html_string, font_template_original, font_template)
        end

        
        local m, n, size_original = string.find(self.html_string, "size=(%d+)")
        if size_original ~= tostring(size) then
            string.gsub(self.html_string, size_original, tostring(size))
        end  

    end

    return self.html_string
end

return ChatTextDef