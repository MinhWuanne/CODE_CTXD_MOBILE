ChatSDKMgr = ChatSDKMgr or {}

ChatSDKMgr.volume_changed  = false
ChatSDKMgr.work_type       = 0      -- 0，聊天     1，答题

-- 1, 答题
function ChatSDKMgr.StartSpecialWork(work_type)
    if work_type ~= nil then
        ChatSDKMgr.work_type = work_type
    end
end

function ChatSDKMgr.FinishSpecialWork()
    ChatSDKMgr.work_type = 0
end

function ChatSDKMgr.GetSoleVoiceName()
    local name = ""
    -- 产品线 + 用户ID + 时间 +　随机数
    if PlayerData.uniqueId == nil then
        name = ConstantConfig.buildChannel .. "_None" .. math.random(1000000, 9999999) .. "_" .. os.date("%m%d%H%M%S", os.time()) .. math.random(1000000, 9999999)
    else
        name = ConstantConfig.buildChannel .. "_" .. PlayerData.uniqueId .. "_" .. os.date("%m%d%H%M%S", os.time()) .. math.random(1000000, 9999999)
    end
    
    return name
end

function ChatSDKMgr.OnVolumeChanged(volume)
    if     ChatSDKMgr.work_type == 0 then
        ChatVoice.OnRecordVolume_(volume)
    elseif ChatSDKMgr.work_type == 1 then
        EssayQuestionMgr.VoiceCalBack("OnRecordVolume_",volume)
    end
    --
    ChatSDKMgr.volume_changed = true
end

function ChatSDKMgr.OnBeginOfSpeech( ... )
    --
    AudioMgr.AppPause()
    ChatSDKMgr.volume_changed = false
    --
    if     ChatSDKMgr.work_type == 0 then
        ChatVoice.OnRecordStart_(voice_length)
    elseif ChatSDKMgr.work_type == 1 then
        EssayQuestionMgr.VoiceCalBack("OnRecordStart_",voice_length)
    end
end

function ChatSDKMgr.OnEndOfSpeech(voice_length)
    --
    AudioMgr.AppResume()
    --
    if     ChatSDKMgr.work_type == 0 then
        if ChatSDKMgr.volume_changed then
            ChatVoice.OnRecordEnd_(voice_length)
        else
            ChatVoice.OnError_(10118)
        end
    elseif ChatSDKMgr.work_type == 1 then
        if ChatSDKMgr.volume_changed then
            EssayQuestionMgr.VoiceCalBack("OnRecordEnd_",voice_length)
        else
            EssayQuestionMgr.VoiceCalBack("OnError_",10118)
        end
        
    end
end

function ChatSDKMgr.OnResult(text, isLast)
    if     ChatSDKMgr.work_type == 0 then
        ChatVoice.OnRecognizeResults_(text, isLast)
    elseif ChatSDKMgr.work_type == 1 then
        EssayQuestionMgr.VoiceCalBack("OnRecognizeResults_",text,isLast)
    end
end

function ChatSDKMgr.OnError(code, error)
    if     ChatSDKMgr.work_type == 0 then
        if code ~= 0 then
            if cc.PLATFORM_OS_ANDROID == TargetPlatform or (LuaJavaBridge ~= nil and LuaJavaBridge.isAndroid == true) then
                AudioMgr.AppResume()
            end
            ChatVoice.OnError_(code, error)
        end
    elseif ChatSDKMgr.work_type == 1 then
        if code ~= 0 then
            if cc.PLATFORM_OS_ANDROID == TargetPlatform or (LuaJavaBridge ~= nil and LuaJavaBridge.isAndroid == true) then
                AudioMgr.AppResume()
            end
            EssayQuestionMgr.VoiceCalBack("OnError_",code,error)
        end
    end
end

function ChatSDKMgr.OnEvent(var1, var2, var3)
    -- body
end

function ChatSDKMgr.OnCancel()
    -- body
end

function ChatSDKMgr.OnPlayRecord()
     if    ChatSDKMgr.work_type == 0 then
        ChatVoice.OnPlayEnd_()
    elseif ChatSDKMgr.work_type == 1 then
        -- do nothing.
    end
end

function ChatSDKMgr.OnUpload(code, name)
    if     ChatSDKMgr.work_type == 0 then
        if code == 0 then
            ChatVoice.OnUploadSuccess_(name)
        else
            ChatVoice.OnUploadError_(name)
        end
    elseif ChatSDKMgr.work_type == 1 then
        if code == 0 then
            EssayQuestionMgr.VoiceCalBack("OnUploadSuccess_",name)
        else
            EssayQuestionMgr.VoiceCalBack("OnUploadError_",name)
        end
    end
end

function ChatSDKMgr.OnDownload(code, name)
    if     ChatSDKMgr.work_type == 0 then
        if code == 0 then
            ChatVoice.OnDownloadSuccess_(name)
        else
            ChatVoice.OnDownloadError_(name)
        end
    elseif ChatSDKMgr.work_type == 1 then
        if code == 0 then
            EssayQuestionMgr.VoiceCalBack("OnDownloadSuccess_",name)
        else
            EssayQuestionMgr.VoiceCalBack("OnDownloadError_",name)
        end
    end
end

----------------------------------------------------------------------------------
local cjson = require("cjson_safe")

function ChatSDKMgr.CallbackListener(var)
    local data = cjson.decode(var)

    if     data.action == 4000 then -- Const_Call_VolumeChanged
        ChatSDKMgr.OnVolumeChanged(data.msg.volume)
    elseif data.action == 4001 then -- Const_Call_BeginOfSpeech
        ChatSDKMgr.OnBeginOfSpeech()
    elseif data.action == 4002 then -- Const_Call_EndOfSpeech
        ChatSDKMgr.OnEndOfSpeech(data.msg.time)
    elseif data.action == 4003 then -- Const_Call_Result
        ChatSDKMgr.OnResult(data.msg.text, data.msg.isLast)
    elseif data.action == 4004 then -- Const_Call_Error
        ChatSDKMgr.OnError(data.msg.code, data.msg.error)
    elseif data.action == 4005 then -- Const_Call_Event
        ChatSDKMgr.OnEvent(data.msg.var1, data.msg.var2, data.msg.var3)
    elseif data.action == 4006 then -- Const_Call_Download
        ChatSDKMgr.OnDownload(data.msg.code, data.msg.name)
    elseif data.action == 4007 then -- Const_Call_Upload
        ChatSDKMgr.OnUpload(data.msg.code, data.msg.name)
    elseif data.action == 4008 then -- Const_Call_Cancel
        ChatSDKMgr.OnCancel()
    elseif data.action == 4009 then -- Const_Call_PlayRecord
        ChatSDKMgr.OnPlayRecord()
    else
        -- nothing.
    end
end

local function __UseAndroidVoiceBridge()
    return (cc.PLATFORM_OS_ANDROID == TargetPlatform) or (LuaJavaBridge ~= nil and LuaJavaBridge.isAndroid == true)
end

local function __GetVoiceServerUrl()
    if LoginFileServer and LoginFileServer.host and type(LoginFileServer.host) == "string" then
        local host = string.gsub(LoginFileServer.host, ":%d+/?$", "")
        host = string.gsub(host, "/+$", "")
        if host ~= "" then
            return host .. ":8088/voice"
        end
    end
    return "http://160.250.133.81/voice"
end

function ChatSDKMgr.AddListeners()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod("SpeechController", "speakingRegister",
            {handler = function(args) ChatSDKMgr.CallbackListener(args) end})
        if not ok then 
            --print("lua speakingRegister failure...........")
        else
            --print("lua speakingRegister ok")
        end
    elseif __UseAndroidVoiceBridge() then
        local callback = {function(args) ChatSDKMgr.CallbackListener(args) end}

        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "speakingRegister", callback, "(I)V")
        if ok then
            luaj.callStaticMethod(clz, "callSpeakingFunction", {"setVoiceServerUrl", __GetVoiceServerUrl()}, "(Ljava/lang/String;Ljava/lang/String;)V")
        end
    end
end

function ChatSDKMgr.RemoveListeners()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod("SpeechController", "speechDeregister", nil)
        if not ok then 
            --print("lua speechDeregister failure...........")
        else
            --print("lua speechDeregister ok")
        end
    elseif __UseAndroidVoiceBridge() then
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "speechDeregister", nil, "()V")
        if not ok then
            --print("luaj speechDeregister failure...........")
        else
            --print("luaj speechDeregister ok")
        end
    end
end

function ChatSDKMgr.CallSpeakingFunction(func, var)
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod("SpeechController", "callSpeakingFunction", 
            {fun = func, value = var})
        if not ok then 
            --print("lua callSpeakingFunction failure...........")
        else
            --print("lua callSpeakingFunction ok")
        end
    elseif __UseAndroidVoiceBridge() then
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "callSpeakingFunction", {func, var}, "(Ljava/lang/String;Ljava/lang/String;)V")
        if not ok then
            --print("luaj callSpeakingFunction "..func.." failure...........")
        else
            --print("luaj callSpeakingFunction "..func.." ok")

            -- 安卓取消识别，当前会话结束，未返回的结果将不再返回。所以，手动回调录音终止
            if func == "speakingCancel" then
                ChatSDKMgr.OnEndOfSpeech(0)
            end
        end
    end
end
