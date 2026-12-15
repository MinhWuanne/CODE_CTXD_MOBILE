local EssayQuestionVoiceUI = class("EssayQuestionVoiceUI")

function EssayQuestionVoiceUI:ctor(callBack)
    self.ui = wolf.UnitUIMgr:CreateUITemplate("chat_voice")
    display.getRootTop():AddChild(self.ui)

    self.ui.pnlRecord = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_record")
    self.ui.pnlRecord.lblTip = wolf.UnitUIMgr:GetUINode(self.ui.pnlRecord, "Label_state")
    self.ui.pnlRecord.lblTip:SetTextStr(Utils.GenerateHtmlStr({"chat_edit_after_voice", "new_common2", 20}))
    self.ui.pnlRecord:Hide()

    self.ui.pnlEdit = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_edit")
    self.ui.pnlEdit.inputRecognize = wolf.UnitUIMgr:GetUINode(self.ui.pnlEdit, "Panel_recognize/EditBox_recognize")
    self.ui.pnlEdit.btnWithdraw = wolf.UnitUIMgr:GetUINode(self.ui.pnlEdit, "Btn_cancel")
    self.ui.pnlEdit.btnSend = wolf.UnitUIMgr:GetUINode(self.ui.pnlEdit, "Btn_send")
    self.ui.pnlEdit:Hide()

    UIbtn.MakeBtn(self.ui.pnlEdit.btnWithdraw, "chat_withdraw", function ( ... )
        self:Withdraw_()
    end)
    UIbtn.MakeBtn(self.ui.pnlEdit.btnSend, "chat_send", function ( ... )
        self:Send_()
    end)

    self.callBack = callBack
    self.voice_map = {}
    self.playingQueue = {}
    self.cur_vid = nil
    self.start_time = nil
    self.voiceIdCurPreAlloc = nil
    self.recordPlayingName = nil

    ChatSDKMgr.StartSpecialWork(1)
end

function EssayQuestionVoiceUI:Destory( )
    self.ui:LeaveParent()
    self.ui:UnActive()
    self.ui = nil
    ChatSDKMgr.FinishSpecialWork()
end

--[[
    UI功能部分
]]

function EssayQuestionVoiceUI:StartShow(  )
    self.ui.pnlRecord:PlayShow()
end

function EssayQuestionVoiceUI:Hide(  )
    self.ui.pnlRecord:PlayHide()
    if self.ui.pnlEdit:IsVisible() then
        self.ui.pnlEdit.inputRecognize:CloseKeyboard()
        self.ui.pnlEdit:PlayHide()
    end
end

function EssayQuestionVoiceUI:ShowSubTextUI( )
    self.ui.pnlEdit:Show()
end

function EssayQuestionVoiceUI:HideSubTextUI( )
    self.ui.pnlEdit:Hide()
end

function EssayQuestionVoiceUI:DisableEdit_()
    print("EssayQuestionVoiceUI:DisableEdit_")
    UIbtn.ForbidBtn(self.ui.pnlEdit.btnWithdraw)

    UIbtn.ForbidBtn(self.ui.pnlEdit.btnSend)
    self.ui.pnlEdit.inputRecognize:RemoveEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed)
end

function EssayQuestionVoiceUI:EnableEdit_()
    print("EssayQuestionVoiceUI:EnableEdit_")
    UIbtn.ActiveBtn(self.ui.pnlEdit.btnWithdraw)
    UIbtn.ActiveBtn(self.ui.pnlEdit.btnSend)
    self:SyncInputRecognize_()
    self.ui.pnlEdit.inputRecognize:AddEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed, function ( ... )
        print("Evt:Evt_Core_UI_EditBox_Text_Changed")
        self:SyncInputRecognize_()
    end)
end

--[[
    语音逻辑部分
]]

function EssayQuestionVoiceUI:Clear(  )
    self:CancelVoice()
    self.voice_map = {}
    self.playingQueue = {} 
end

function EssayQuestionVoiceUI:AddVoiceToMap( voice_def )
    self.voice_map[voice_def.voice_id] = voice_def
end


--[[
    语音sdk回调部分
]]

function EssayQuestionVoiceUI:StartVoice()
    if self.cur_vid then return end

    self.start_time = os.clock()

    self.voiceIdCurPreAlloc = ChatSDKMgr.GetSoleVoiceName()
    ChatSDKMgr.CallSpeakingFunction("speakingStart", self.voiceIdCurPreAlloc)
    self:StartShow()
end

function EssayQuestionVoiceUI:FinishVoice()
    local speedDurationThreshold
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        speedDurationThreshold = 0.01
    else
        speedDurationThreshold = 0.5
    end

    if self.cur_vid and os.clock() - self.start_time > speedDurationThreshold then
        ChatSDKMgr.CallSpeakingFunction("speakingStop", "")
    else
        self:CancelVoice()
    end
end

function EssayQuestionVoiceUI:CancelVoice()
    ChatSDKMgr.CallSpeakingFunction("speakingCancel", "")

    self.cur_vid = nil
    self.voiceIdCurPreAlloc = nil

    self:Hide()
end

function EssayQuestionVoiceUI:OnRecordVolume_(volume)
--    ChatVoice.label_volume:SetTextStr(tostring(volume))
end

function EssayQuestionVoiceUI:OnRecordStart_()
    if nil == self.voiceIdCurPreAlloc then return end

    self.cur_vid = self.voiceIdCurPreAlloc
    self.voiceIdCurPreAlloc = nil

    if true then
        self.ui.pnlEdit.inputRecognize:SetText("")
        self.ui.pnlEdit:PlayShow()
    end
end

function EssayQuestionVoiceUI:OnRecordEnd_(length)
    if nil == self.cur_vid then return end
    self.ui.pnlRecord:PlayHide()

    local chatVoiceDef = (require "src.app.chat.model.ChatVoiceDef").new()
    chatVoiceDef:Init()
    chatVoiceDef.from_type = ChatTalkerType.PLAYER
    chatVoiceDef.from_id = PlayerData.id
    chatVoiceDef.from_name = PlayerData.name
    chatVoiceDef.from_official = ValueModify.GetValue(ValueModify.type.officialNick)
    chatVoiceDef.from_pic = PlayerData.playerPic
    chatVoiceDef.from_is_counsellor = false
    
    chatVoiceDef.channel_type = ChatMgr.mode.sendingChannel
    chatVoiceDef.to_name = ""
    
    chatVoiceDef.voice_id = self.cur_vid
    chatVoiceDef.file_path = "Chat/" .. self.cur_vid .. ".mp3"
    chatVoiceDef.voice_length = length
    
    chatVoiceDef.played = true
    
    self.voice_map[self.cur_vid] = chatVoiceDef
end

function EssayQuestionVoiceUI:OnError_(code, error)
    if nil == self.voiceIdCurPreAlloc and nil == self.cur_vid then return end

    if self.cur_vid then
        if self.voice_map[self.cur_vid] then
            self.voice_map[self.cur_vid] = nil
        end
        self.cur_vid = nil
    end
    self.voiceIdCurPreAlloc = nil

    self:Hide()

    if 10118 == code then
        MessageInfo.ShowMsgError("chat_no_speech")
    elseif 20006 == code then
        MessageInfo.ShowMsgError("chat_no_power")
    elseif nil ~= error and "" ~= error then
        MessageInfo.ShowMsgError(code .. ": " .. error)
    else
        MessageInfo.ShowMsgError(code)
    end
end

function EssayQuestionVoiceUI:OnRecognizeResults_(text, isLast)
    if nil == self.cur_vid then return end
    text = string.sub(text,1,#text - 3)
    if true then
        self.ui.pnlEdit.inputRecognize:SetText(text)

    end
    print("OnRecognizeResults_")
    print(text)
    print(isLast)
    if isLast then
        local chatVoiceDef = self.voice_map[self.cur_vid]
        chatVoiceDef.recognize_results = text
        -- self:Send_()
        self:EnableEdit_()
        print(chatVoiceDef.recognize_results)
        -- if ChatMgr.voice_to_text then
        --     ChatVoice.EnableEdit_()
        -- else
        --     ChatVoice.Send_()
        -- end
    end
end

function EssayQuestionVoiceUI:OnVoceNotRecognize_()
    if nil == self.cur_vid then return end

    self.ui.pnlEdit.inputRecognize:SetText("")
    -- self:Send_()
    self:EnableEdit_()
    -- if ChatMgr.voice_to_text then
    --     ChatVoice.EnableEdit_()
    -- else
    --     ChatVoice.Send_()
    -- end
end

function EssayQuestionVoiceUI:OnUploadError_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    local chatVoiceDef = self.voice_map[voiceId]

    if chatVoiceDef.current_upload_retry_time < ChatMgr.VOICE_UPLOAD_RETRY then
        chatVoiceDef.current_upload_retry_time = chatVoiceDef.current_upload_retry_time + 1

        ChatSDKMgr.CallSpeakingFunction("uploadObject", "Chat/" .. chatVoiceDef.voice_id .. ".wav")
    end
end

function EssayQuestionVoiceUI:OnUploadSuccess_(name)

    local voiceId = string.gsub(name, ".mp3", "")
    local chatVoiceDef = self.voice_map[voiceId]
    chatVoiceDef.url = name
    self:SendVoice(chatVoiceDef)
end

function EssayQuestionVoiceUI:OnDownloadError_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    local chatVoiceDef = self.voice_map[voiceId]

    if chatVoiceDef.current_download_retry_time < ChatMgr.VOICR_DOWNLOAD_RETRY then
        chatVoiceDef.current_download_retry_time = chatVoiceDef.current_download_retry_time + 1

        ChatSDKMgr.CallSpeakingFunction("downloadObject", chatVoiceDef.url)
    
    else
        table.remove(self.playingQueue, 1)

        if #self.playingQueue > 0 then
            self:PlayNextRecord_()
        end
    end
end

function EssayQuestionVoiceUI:OnDownloadSuccess_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    local chatVoiceDef = self.voice_map[voiceId]

    chatVoiceDef.file_path = "Chat/" .. voiceId .. ".mp3"

    if nil == self.recordPlayingName and voiceId == self.playingQueue[1] then
        self:DoPlay_(chatVoiceDef)
    end
end

function EssayQuestionVoiceUI:PlayRecord(chatVoiceDef, immediately)
    print("EssayQuestionVoiceUI:PlayRecord")
    print(chatVoiceDef)
    print(#self.playingQueue)
    if #self.playingQueue > 0 and self.playingQueue[1] == chatVoiceDef.voice_id then return end

    if immediately then
        self:StopPlayRecord()
    end

    table.insert(self.playingQueue, chatVoiceDef.voice_id)

    if 1 == #self.playingQueue then
        self:PlayNextRecord_()
    end
end

function EssayQuestionVoiceUI:DoPlay_(chatVoiceDef)
    AudioMgr.PauseMusic()
    AudioMgr.PauseAllSounds()

    self.recordPlayingName = chatVoiceDef.file_path
    wolf.AudioMgr:GetInstance():PlayRecordEffect(self.recordPlayingName, function ( ... )
        self:OnPlayEnd_()
    end)

    chatVoiceDef.played = true
    -- ChatMgr.UpdatePlayed(chatVoiceDef.voice_id)
end

function EssayQuestionVoiceUI:PlayNextRecord_() 
    local chatVoiceDef = self.voice_map[self.playingQueue[1]]

    if "" ~= chatVoiceDef.file_path then
        self:DoPlay_(chatVoiceDef)
    else
        chatVoiceDef.current_download_retry_time = 0
        ChatSDKMgr.CallSpeakingFunction("downloadObject", chatVoiceDef.url)
    end
end

function EssayQuestionVoiceUI:OnPlayEnd_()
    AudioMgr.ResumeMusic()
    AudioMgr.ResumeAllSounds()

    self.recordPlayingName = nil

    table.remove(self.playingQueue, 1)
    
    if #self.playingQueue > 0 then
        ChatVoice.PlayNextRecord_()
    end
end

function EssayQuestionVoiceUI:StopPlayRecord()
    if self.recordPlayingName then
        wolf.AudioMgr:GetInstance():StopRecordEffect(self.recordPlayingName)
        self.recordPlayingName = nil
    end

    self.playingQueue = {}

    AudioMgr.ResumeMusic()
    AudioMgr.ResumeAllSounds()
end

function EssayQuestionVoiceUI:SyncInputRecognize_()
    print("EssayQuestionVoiceUI:SyncInputRecognize_")
    print(self.cur_vid)
    print(self.voice_map)
    if nil == self.cur_vid then return end
    
    local chatVoiceDef = self.voice_map[self.cur_vid]
    chatVoiceDef.recognize_results = self.ui.pnlEdit.inputRecognize:GetText()
    print(chatVoiceDef.recognize_results)
    if "" == chatVoiceDef.recognize_results then
        UIbtn.ForbidBtn(self.ui.pnlEdit.btnSend)
    else
        UIbtn.ActiveBtn(self.ui.pnlEdit.btnSend)
    end
end

function EssayQuestionVoiceUI:Send_(  )
    local chatVoiceDef = self.voice_map[self.cur_vid]

    ChatSDKMgr.CallSpeakingFunction("uploadObject", "Chat/" .. chatVoiceDef.voice_id .. ".wav")

    self.cur_vid = nil

    self:Hide()

    MessageInfo.ShowMsgError("chat_send_ok")
end

function EssayQuestionVoiceUI:SendVoice(chat_voice_def, callback)
    self.callBack(chat_voice_def,callback)
    self:Hide()
    self:DisableEdit_()
end

function EssayQuestionVoiceUI:Withdraw_()
    self.voice_map[self.cur_vid] = nil

    self.cur_vid = nil
    
    self:DisableEdit_()

    self.ui.pnlEdit.inputRecognize:CloseKeyboard()
    self.ui.pnlEdit:PlayHide()
end

return EssayQuestionVoiceUI