local ChatVoiceDef = class("ChatVoiceDef", require "src.app.chat.model.ChatMessageDef")

function ChatVoiceDef:Init()
    (require "src.app.chat.model.ChatMessageDef").Init(self)

    self.voice_id = ""

    self.recognize_tried = false
    self.recognize_results = ""
    self.voice_length = 0
    self.file_path = ""
    self.url = ""

    self.played = false

    self.current_download_retry_time = 0
    self.current_upload_retry_time = 0
end

function ChatVoiceDef:GenerateHTMLString(font_template, size, show_recognize_results)
    if false ~= show_recognize_results then
        local rec = self.recognize_results or ""
        if not ChatMgr.recognize_voice or rec ~= "" then
            self.html_string = "<FONT \"template\"=" .. font_template .. " \"size\"=" .. size .. ">" .. rec .. "</FONT>"
        else
            self.html_string = "<FONT \"template\"=" .. font_template .. " \"size\"=" .. size .. ">" .. wolf.TranslateMgr:GetInstance():GetText("chat_results_not_recognized") .. "</FONT>"
        end

        self:SearchCity_(font_template, size)
    else
        self.html_string = "<" .. CustomTag.VOICE .. ">" .. self.voice_id .. "</" .. CustomTag.VOICE .. ">"
    end

    self:AddSender_()

    return self.html_string
end

return ChatVoiceDef