ChatVoice = ChatVoice or {}

function ChatVoice.AddListeners()
    ChatSDKMgr.AddListeners()
    ChatSDKMgr.CallSpeakingFunction("registerListener", "")

    -- ChatSDKMgr.CallSpeakingFunction("enableUpload", tostring(false))
end

function ChatVoice.RemoveListeners()
    ChatSDKMgr.CallSpeakingFunction("deregisterListener", "")
    ChatSDKMgr.RemoveListeners()
end

local _ui = nil

function ChatVoice.CreateUI()
    _ui = wolf.UnitUIMgr:CreateUITemplate("chat_voice")
    display.getRootTop():AddChild(_ui)

    _ui.pnlRecord = wolf.UnitUIMgr:GetUINode(_ui, "Panel_record")
    _ui.pnlRecord.lblTip = wolf.UnitUIMgr:GetUINode(_ui.pnlRecord, "Label_state")
    _ui.pnlRecord.lblTip:SetTextStr(Utils.GenerateHtmlStr({"chat_edit_after_voice", "new_common2", 20}))
    _ui.pnlRecord:Hide()

    _ui.pnlEdit = wolf.UnitUIMgr:GetUINode(_ui, "Panel_edit")
    _ui.pnlEdit.inputRecognize = wolf.UnitUIMgr:GetUINode(_ui.pnlEdit, "Panel_recognize/EditBox_recognize")
    _ui.pnlEdit.btnWithdraw = wolf.UnitUIMgr:GetUINode(_ui.pnlEdit, "Btn_cancel")
    _ui.pnlEdit.btnSend = wolf.UnitUIMgr:GetUINode(_ui.pnlEdit, "Btn_send")
    _ui.pnlEdit:Hide()

    UIbtn.MakeBtn(_ui.pnlEdit.btnWithdraw, "chat_withdraw", ChatVoice.Withdraw_)
    UIbtn.MakeBtn(_ui.pnlEdit.btnSend, "chat_send", ChatVoice.Send_)

    ChatVoice.DisableEdit_()
end

function ChatVoice.DisposeUI()
    _ui:LeaveParent()
    _ui:UnActive()
    _ui = nil
end

----------------------------------------------------------------------

local _voiceIdCurPreAlloc = nil
local _voiceIdCur = nil
local _startVoiceTimestamp = nil

local function __NowSec()
    if LuaJavaBridge and LuaJavaBridge.nowSec then
        return LuaJavaBridge.nowSec()
    end
    return os.clock()
end

function ChatVoice.StartVoice()
    if _voiceIdCur then return end

    ChatVoice.audioEnable = false
    ChatVoice.SetAudioStatue()

    _startVoiceTimestamp = __NowSec()

    _voiceIdCurPreAlloc = ChatSDKMgr.GetSoleVoiceName()
    ChatSDKMgr.CallSpeakingFunction("speakingStart", _voiceIdCurPreAlloc)

    _ui.pnlRecord:PlayShow()
end

function ChatVoice.FinishVoice()
    local speedDurationThreshold
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        speedDurationThreshold = 0.01
    else
        speedDurationThreshold = 0.4
    end

    if _voiceIdCur and (__NowSec() - _startVoiceTimestamp) > speedDurationThreshold then
        ChatSDKMgr.CallSpeakingFunction("speakingStop", "")
    else
        ChatVoice.CancelVoice()
    end
    AudioMgr.ResumeMusic()
    AudioMgr.ResumeAllSounds()
end

function ChatVoice.CancelVoice()
    ChatSDKMgr.CallSpeakingFunction("speakingCancel", "")

    _voiceIdCur = nil
    _voiceIdCurPreAlloc = nil

    _ui.pnlRecord:PlayHide()
    if _ui.pnlEdit:IsVisible() then
        _ui.pnlEdit.inputRecognize:CloseKeyboard()
        _ui.pnlEdit:PlayHide()
    end
    AudioMgr.ResumeMusic()
    AudioMgr.ResumeAllSounds()
end

function ChatVoice.OnRecordVolume_(volume)
--    ChatVoice.label_volume:SetTextStr(tostring(volume))
end

function ChatVoice.OnRecordStart_()
    if nil == _voiceIdCurPreAlloc then return end

    _voiceIdCur = _voiceIdCurPreAlloc
    _voiceIdCurPreAlloc = nil

    if ChatMgr.voice_to_text then
        _ui.pnlEdit.inputRecognize:SetText("")
        _ui.pnlEdit:PlayShow()
    end
end

function ChatVoice.OnRecordEnd_(length)
    if nil == _voiceIdCur then return end

    _ui.pnlRecord:PlayHide()

    local chatVoiceDef = (require "src.app.chat.model.ChatVoiceDef").new()
    chatVoiceDef:Init()

    chatVoiceDef.from_type = ChatTalkerType.PLAYER
    chatVoiceDef.from_id = PlayerData.id
    chatVoiceDef.from_name = PlayerData.name
    chatVoiceDef.from_official = ValueModify.GetValue(ValueModify.type.officialNick)
    chatVoiceDef.from_pic = PlayerData.playerPic
    chatVoiceDef.from_is_counsellor = PlayerData.isCounsellor
    
    chatVoiceDef.channel_type = ChatMgr.mode.sendingChannel
    chatVoiceDef.to_name = ""
    
    chatVoiceDef.voice_id = _voiceIdCur
    chatVoiceDef.file_path = "Chat/" .. _voiceIdCur .. ".mp3"
    chatVoiceDef.voice_length = length
    
    chatVoiceDef.played = true

    ChatMgr.voice_map[_voiceIdCur] = chatVoiceDef

    if not ChatMgr.recognize_voice then
        chatVoiceDef.recognize_results = ""
        ChatVoice.Send_()
    else
        -- wait OnRecognizeResults_()
        AudioMgr.ResumeMusic()
        AudioMgr.ResumeAllSounds()
    end
    
end

function ChatVoice.OnError_(code, error)
    if nil == _voiceIdCurPreAlloc and nil == _voiceIdCur then return end

    if _voiceIdCur then
        if ChatMgr.voice_map[_voiceIdCur] then
            ChatMgr.voice_map[_voiceIdCur] = nil
        end
        _voiceIdCur = nil
    end
    _voiceIdCurPreAlloc = nil

    _ui.pnlRecord:PlayHide()
    if _ui.pnlEdit:IsVisible() then
        _ui.pnlEdit.inputRecognize:CloseKeyboard()
        _ui.pnlEdit:PlayHide()
    end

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

function ChatVoice.OnRecognizeResults_(text, isLast)
    if nil == _voiceIdCur then return end

    if ChatMgr.voice_to_text then
        _ui.pnlEdit.inputRecognize:SetText(text)
    end

    if isLast then
        local chatVoiceDef = ChatMgr.voice_map[_voiceIdCur]
        chatVoiceDef.recognize_results = text

        if ChatMgr.voice_to_text then
            ChatVoice.EnableEdit_()
        else
            ChatVoice.Send_()
        end
    end
end

function ChatVoice.OnVoceNotRecognize_()
    if nil == _voiceIdCur then return end

    _ui.pnlEdit.inputRecognize:SetText("")

    if ChatMgr.voice_to_text then
        ChatVoice.EnableEdit_()
    else
        ChatVoice.Send_()
    end
end

function ChatVoice.DisableEdit_()
    UIbtn.ForbidBtn(_ui.pnlEdit.btnWithdraw)

    UIbtn.ForbidBtn(_ui.pnlEdit.btnSend)
    _ui.pnlEdit.inputRecognize:RemoveEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed)
end

function ChatVoice.EnableEdit_()
    UIbtn.ActiveBtn(_ui.pnlEdit.btnWithdraw)

    ChatVoice.SyncInputRecognize_()
    _ui.pnlEdit.inputRecognize:AddEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed, ChatVoice.SyncInputRecognize_)
end

function ChatVoice.SyncInputRecognize_()
    if nil == _voiceIdCur then return end

    local chatVoiceDef = ChatMgr.voice_map[_voiceIdCur]
    chatVoiceDef.recognize_results = _ui.pnlEdit.inputRecognize:GetText()

    if "" == chatVoiceDef.recognize_results then
        UIbtn.ForbidBtn(_ui.pnlEdit.btnSend)
    else
        UIbtn.ActiveBtn(_ui.pnlEdit.btnSend)
    end
end

function ChatVoice.Send_()
    local chatVoiceDef = ChatMgr.voice_map[_voiceIdCur]

    if ChatMgr.voice_to_text then
        ChatVoice.DisableEdit_()
        ChatMgr.SendTextContent(chatVoiceDef.recognize_results)
        AudioMgr.ResumeMusic()
        AudioMgr.ResumeAllSounds()
    else
        ChatSDKMgr.CallSpeakingFunction("uploadObject", "Chat/" .. chatVoiceDef.voice_id .. ".wav")
    end

    _voiceIdCur = nil

    if _ui.pnlEdit:IsVisible() then
        _ui.pnlEdit.inputRecognize:CloseKeyboard()
        _ui.pnlEdit:PlayHide()
    end

    MessageInfo.ShowMsgError("chat_send_ok")
end

function ChatVoice.Withdraw_()
    ChatMgr.voice_map[_voiceIdCur] = nil

    _voiceIdCur = nil
    
    ChatVoice.DisableEdit_()

    _ui.pnlEdit.inputRecognize:CloseKeyboard()
    _ui.pnlEdit:PlayHide()
end

function ChatVoice.OnUploadError_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    local chatVoiceDef = ChatMgr.voice_map[voiceId]

    if chatVoiceDef.current_upload_retry_time < ChatMgr.VOICE_UPLOAD_RETRY then
        chatVoiceDef.current_upload_retry_time = chatVoiceDef.current_upload_retry_time + 1

        ChatSDKMgr.CallSpeakingFunction("uploadObject", "Chat/" .. chatVoiceDef.voice_id .. ".wav")
    end
end

function ChatVoice.OnUploadSuccess_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    if ProductLine.UseSpeechType == 2 then
        voiceId = string.split(voiceId, "#")[1]
    end
    local chatVoiceDef = ChatMgr.voice_map[voiceId]

    chatVoiceDef.url = name

    ChatMgr.SendVoice(chatVoiceDef)
end

function ChatVoice.SetSendVoiceTouchInOut(isIn)
--    if isIn then
--        _ui.pnlRecord.lblTip:SetTextStr(Utils.GenerateHtmlStr({"chat_cancel_voice_touch_in", "new_common2", 20}, {"chat_cancel_voice", "new_common2", 20}))
--    else
--        _ui.pnlRecord.lblTip:SetTextStr(Utils.GenerateHtmlStr({"chat_cancel_voice_touch_out", "new_red", 20}, {"chat_cancel_voice", "new_common2", 20}))
--    end
end

----------------------------------------------------------------------

function ChatVoice.ClearMessages()

end

function ChatVoice.DeleteVoiceFiles()
    ChatSDKMgr.CallSpeakingFunction("cleanObjects", "")
end

----------------------------------------------------------------------

local _playingQueue = {}

function ChatVoice.PlayRecord(chatVoiceDef, immediately)
    if #_playingQueue > 0 and _playingQueue[1] == chatVoiceDef.voice_id then return end

    if immediately then
        ChatVoice.StopPlayRecord()
    end

    table.insert(_playingQueue, chatVoiceDef.voice_id)

    if 1 == #_playingQueue then
        ChatVoice.PlayNextRecord_()
    end
end

local _recordPlayingName = nil

function ChatVoice.OnDownloadError_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    local chatVoiceDef = ChatMgr.voice_map[voiceId]

    if chatVoiceDef.current_download_retry_time < ChatMgr.VOICR_DOWNLOAD_RETRY then
        chatVoiceDef.current_download_retry_time = chatVoiceDef.current_download_retry_time + 1

        ChatSDKMgr.CallSpeakingFunction("downloadObject", chatVoiceDef.url)
    
    else
        table.remove(_playingQueue, 1)

        if #_playingQueue > 0 then
            ChatVoice.PlayNextRecord_()
        end
    end
end

function ChatVoice.OnDownloadSuccess_(name)
    local voiceId = string.gsub(name, ".mp3", "")
    if ProductLine.UseSpeechType == 2 then
        voiceId = string.split(voiceId, "#")[1]
    end
    local chatVoiceDef = ChatMgr.voice_map[voiceId]
    chatVoiceDef.file_path = "Chat/" .. voiceId .. ".mp3"

    if nil == _recordPlayingName and voiceId == _playingQueue[1] then
        ChatVoice.DoPlay_(chatVoiceDef)
    end
end

function ChatVoice.DoPlay_(chatVoiceDef)
    AudioMgr.PauseMusic()
    AudioMgr.PauseAllSounds()

    _recordPlayingName = chatVoiceDef.file_path
    if ProductLine.UseSpeechType == 2 or (LuaJavaBridge and LuaJavaBridge.isAndroid) then
        ChatSDKMgr.CallSpeakingFunction("playRecordedFile", _recordPlayingName)
    else
        wolf.AudioMgr:GetInstance():PlayRecordEffect(_recordPlayingName, ChatVoice.OnPlayEnd_)
    end

    chatVoiceDef.played = true
    ChatMgr.UpdatePlayed(chatVoiceDef.voice_id)
end

function ChatVoice.PlayNextRecord_() 
    local chatVoiceDef = ChatMgr.voice_map[_playingQueue[1]]
    ChatVoice.audioEnable = false
    ChatVoice.SetAudioStatue()
    if "" ~= chatVoiceDef.file_path then
        ChatVoice.DoPlay_(chatVoiceDef)
    else
        chatVoiceDef.current_download_retry_time = 0
        ChatSDKMgr.CallSpeakingFunction("downloadObject", chatVoiceDef.url)
    end
end

function ChatVoice.OnPlayEnd_()
    AudioMgr.ResumeMusic()
    AudioMgr.ResumeAllSounds()

    _recordPlayingName = nil

    table.remove(_playingQueue, 1)
    
    if #_playingQueue > 0 then
        ChatVoice.PlayNextRecord_()
    end
end

function ChatVoice.StopPlayRecord()
    if _recordPlayingName then
        if ProductLine.UseSpeechType == 2 or (LuaJavaBridge and LuaJavaBridge.isAndroid) then
            ChatSDKMgr.CallSpeakingFunction("stopPlayFile", _recordPlayingName)
        else
            wolf.AudioMgr:GetInstance():StopRecordEffect(_recordPlayingName)
        end
        _recordPlayingName = nil
    end

    _playingQueue = {}
    AudioMgr.ResumeMusic()
    AudioMgr.ResumeAllSounds()
end

function ChatVoice.SetAudioStatue( )

    if ChatVoice.audioEnable then
        AudioMgr.ResumeMusic()
        AudioMgr.ResumeAllSounds(true)
    else
        AudioMgr.PauseMusic()
        AudioMgr.PauseAllSounds()
    end

    if ChatVoice.timer then
        ChatVoice.timer:TimerOver()
    end
    ChatVoice.timer = nil
end
