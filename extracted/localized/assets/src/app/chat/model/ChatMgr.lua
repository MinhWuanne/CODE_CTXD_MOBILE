require "src.app.chat.view.ChatWidget"
require "src.app.chat.view.ChatWidgetMini"
require "src.app.chat.view.ChatSDKMgr"
require "src.app.chat.view.ChatVoice"
require "src.app.chat.view.ChatPublicTrumpet"

--后端定义，游戏中很多并没用
ChatChannelType = ChatChannelType or {}
ChatChannelType.ALL_CHANNEL = -2
ChatChannelType.NONE    = -1
ChatChannelType.NOTICE  = 0     --公告
ChatChannelType.SYSTEM  = 1     --公告
ChatChannelType.PUBLIC  = 2     --全服
ChatChannelType.PRIVATE = 3     --私聊
ChatChannelType.CUSTOM  = 4     --自定义频道
ChatChannelType.COUNTRY  = 5    --国家
ChatChannelType.THREE_KINDLE_BATTLE = 7  --三国争霸
ChatChannelType.NATIONTASKSHOT = 8       --国家战报
ChatChannelType.TEAM = 10                --组队
ChatChannelType.ALL_STAR_GAME = 11       --全明星赛

ChatChannelType.TRACE  = 100    --调试

ChatTalkerType = ChatTalkerType or {}
ChatTalkerType.NONE = -1
ChatTalkerType.SYSTEM = 0             --系统
ChatTalkerType.PLAYER = 1             --玩家
ChatTalkerType.NPC = 2                --NPC
ChatTalkerType.ALL = 3                --所有玩家
ChatTalkerType.GROUP = 4              --某个组
ChatTalkerType.COUNTRY = 5            --国家

ChatMode = ChatMode or {}
ChatMode.NONE = {
    sendingChannel = ChatChannelType.NONE,
    receivingChannel = {},
    enableVoice = false,
    enablePublicTrumpet = false,
    enableMail = false,
    enableTeam = false
}
ChatMode.NORMAL = {
    sendingChannel = ChatChannelType.COUNTRY,
    receivingChannel = {ChatChannelType.NOTICE, ChatChannelType.SYSTEM, ChatChannelType.PUBLIC, ChatChannelType.PRIVATE, ChatChannelType.CUSTOM, ChatChannelType.TEAM, ChatChannelType.COUNTRY, ChatChannelType.TRACE},
    enableVoice = true,
    enablePublicTrumpet = true,
    enableMail = true,
    enableTeam = true
}
ChatMode.THREE_KINDLE_BATTLE = {
    sendingChannel = ChatChannelType.THREE_KINDLE_BATTLE,
    receivingChannel = {ChatChannelType.THREE_KINDLE_BATTLE, ChatChannelType.TRACE},
    enableVoice = true,
    enablePublicTrumpet = false,
    enableMail = false,
    enableTeam = false
}
ChatMode.BATTLE = {
    sendingChannel = ChatChannelType.COUNTRY,
    receivingChannel = {ChatChannelType.NOTICE, ChatChannelType.SYSTEM, ChatChannelType.PUBLIC, ChatChannelType.PRIVATE, ChatChannelType.CUSTOM, ChatChannelType.TEAM, ChatChannelType.COUNTRY, ChatChannelType.TRACE},
    enableVoice = true,
    enablePublicTrumpet = true,
    enableMail = false,
    enableTeam = true
}
ChatMode.ALL_STAR_GAME = {
    sendingChannel = ChatChannelType.ALL_STAR_GAME,
    receivingChannel = {ChatChannelType.ALL_STAR_GAME, ChatChannelType.TRACE},
    enableVoice = true,
    enablePublicTrumpet = false,
    enableMail = false,
    enableTeam = false
}

CustomTag = CustomTag or {}

CustomTag.SENDER = "sender"
CustomTag.SENDER_SYSTEM = "system"
CustomTag.PLAYER = "player"
CustomTag.NATION = "nation"
CustomTag.TREASURE = "treas"
CustomTag.CITY = "worldArea"
CustomTag.VOICE = "voice"
CustomTag.HERO = "hero"
CustomTag.PLAYER_HERO = "playerHero"
CustomTag.ITEM = "item"
CustomTag.CHAPTER = "dungeons"

ChatMgr = ChatMgr or {}

ChatMgr.recognize_voice = false

ChatMgr.public_trumpet_availible = false
ChatMgr.team_available = false

ChatMgr.enable_voice = false
ChatMgr.enable_public_trumpet = false
ChatMgr.enable_mail = false
ChatMgr.enable_team = false

ChatMgr.auto_play_voice = false
ChatMgr.voice_to_text = false

ChatMgr.message_array = {}
ChatMgr.message_showing = {}
ChatMgr.message_showing_ptr = 0
ChatMgr.unread_message_count = 0

ChatMgr.voice_map = {}

ChatMgr.VOICE_UPLOAD_RETRY = 10
ChatMgr.VOICR_DOWNLOAD_RETRY = 10

function ChatMgr.Init()
    ChatMgr.recognize_voice = 1 == ProductLine.UseSpeechType

    if "1" == ClientLocalData.UserInfo["auto_play_voice"] then
        ChatMgr.auto_play_voice = true
    end
    if ChatMgr.recognize_voice and "1" == ClientLocalData.UserInfo["voice_to_text"] then
        ChatMgr.voice_to_text = true
    end

    ChatMgr.mode = ChatMode.NONE

    ChatVoice.AddListeners()

    ChatWidgetMini.CreateUI()
    ChatWidget.CreateUI()

    ChatMgr.playerPopup = (require "src.app.chat.view.ChatPlayerPopup").new()
    ChatMgr.playerPopup:Init()

    ChatWidget.UpdateUnreadMessageHint()
    ChatWidgetMini.UpdateUnreadMessageHint()

    ChatVoice.CreateUI()
    ChatPublicTrumpet.CreateUI()
end

function ChatMgr.Free()
    ChatMgr.ClearMessages(true)

    ChatMgr.playerPopup:Free()
    ChatMgr.playerPopup = nil

    ChatVoice.CancelVoice()
    ChatVoice.StopPlayRecord()
    ChatVoice.RemoveListeners()
    ChatVoice.DisposeUI()

    ChatPublicTrumpet.DisposeUI()

    ChatWidget.DisposeUI()
    ChatWidgetMini.DisposeUI()
end

function ChatMgr.Start()
end

function ChatMgr.Over()
end

function ChatMgr.Update(delta)
    local chat_message_def
    local num = 0

    local MAX_NUM = 1

    while num < MAX_NUM do
        chat_message_def = ChatMgr.message_showing[ChatMgr.message_showing_ptr + 1]
        if nil == chat_message_def then return end

        num = num + 1
        ChatMgr.message_showing_ptr = ChatMgr.message_showing_ptr + 1

        AppUser.DoSafeFunc(function()
            ChatMgr.AppendReceivedMessageToViews_(chat_message_def)
        end)
        local chatErr = AppUser.GetLuaError()
        if chatErr then
            wolf.Utility:GetInstance():Print("[ChatMgr] AppendReceivedMessageToViews_ error: " .. tostring(chatErr))
        end
    end
end

function ChatMgr.SetPublicTrumpetAvailable(available)
    ChatMgr.public_trumpet_availible = available

    if ChatMgr.public_trumpet_availible then
        ChatMgr.SetPublicTrumpetEnabled(ChatMgr.mode.enablePublicTrumpet)
    else
        ChatMgr.SetPublicTrumpetEnabled(false)
    end
end

function ChatMgr.SetPublicTrumpetEnabled(enable)
    ChatMgr.enable_public_trumpet = ChatMgr.public_trumpet_availible and enable

    ChatWidgetMini.SetPublicTrumpetEnabled(ChatMgr.enable_public_trumpet)
end

function ChatMgr.SetVoiceEnabled(enable)
    ChatMgr.enable_voice = enable and (ProductLine.UseSpeechType ~= nil)

    ChatWidget.SetVoiceEnabled(ChatMgr.enable_voice)
    ChatWidgetMini.SetVoiceEnabled(ChatMgr.enable_voice)

    if false == ChatMgr.enable_voice then
        ChatVoice.CancelVoice()
        ChatVoice.StopPlayRecord()
    end
end

function ChatMgr.SetMailEnabled(enable)
    ChatMgr.enable_mail = enable

    ChatWidgetMini.SetMailEnabled(ChatMgr.enable_mail)
end

function ChatMgr.SetTeamAvailable(available)
    ChatMgr.team_available = available
    
    if ChatMgr.team_available then
        ChatMgr.SetTeamEnabled(ChatMgr.mode.enableTeam)
    else
        ChatMgr.SetTeamEnabled(false)
    end
end

function ChatMgr.SetTeamEnabled(enable)
    ChatMgr.enable_team = ChatMgr.team_available and enable

    ChatWidget.SetTeamEnabled(ChatMgr.enable_team)
end

function ChatMgr.AddToView(root, index, mode, renderLayer)
    if not root or not index or not mode then
        return
    end

    if root == ChatWidget.layout:GetParent() and mode == ChatMgr.mode then
        return
    end

    if nil == renderLayer then renderLayer = 0 end

    ChatWidget.layout:LeaveParent()
    ChatWidgetMini.layout:LeaveParent()
    ChatWidget.layout_emotion:LeaveParent()

    local num = root:GetChildNum()
    num = num - index

    root:AddChildAt(ChatWidget.layout_emotion, num)
    root:AddChildAt(ChatWidget.layout, num)
    root:AddChildAt(ChatWidgetMini.layout, num)

    ChatWidget.layout_emotion:SetRenderLayer(renderLayer)
    ChatWidget.layout:SetRenderLayer(renderLayer)
    ChatWidgetMini.layout:SetRenderLayer(renderLayer)

    MainUI.ResetChatUI()

    ChatWidgetMini.Show(false)
    ChatWidget.Hide(false)

    if mode ~= ChatMgr.mode then
        ChatMgr.ChangeMode_(mode)
    end
end

function ChatMgr.ChangeMode_(mode)
    ChatMgr.mode = mode

    ChatWidget.ClearMessages()
    ChatWidgetMini.ClearMessages()

    if ChatMode.THREE_KINDLE_BATTLE == ChatMgr.mode then
        for i = #ChatMgr.message_array, 1, -1 do
            if ChatChannelType.THREE_KINDLE_BATTLE == ChatMgr.message_array[i].channel_type then
                table.remove(ChatMgr.message_array, i)
            end
        end
    end

    if ChatMode.ALL_STAR_GAME == ChatMgr.mode then
        -- 清除全明星聊天缓存
        for i = #ChatMgr.message_array, 1, -1 do
            if ChatChannelType.ALL_STAR_GAME == ChatMgr.message_array[i].channel_type then
                table.remove(ChatMgr.message_array, i)
            end
        end
    end

    ChatMgr.message_showing = {}
    for i, chat_message_def in ipairs(ChatMgr.message_array) do
        if ChatChannelType.ALL_CHANNEL == ChatMgr.mode.receivingChannel[1] or false ~= table.indexof(ChatMgr.mode.receivingChannel, chat_message_def.channel_type) then
            table.insert(ChatMgr.message_showing, chat_message_def)
        end
    end

    local num = 0
    for _, chat_message_def in pairs(ChatMgr.message_showing) do
        if chat_message_def.node_in_widget_height and chat_message_def.node_in_widget_mini_height then     -- size calculated
            num = num + 1
        else
            break
        end
    end
    ChatWidgetMini.InitMessagePage(num)
    ChatWidget.InitMessagePage(num) 
    ChatMgr.message_showing_ptr = num

    ChatMgr.SetVoiceEnabled(ChatMgr.mode.enableVoice)
    ChatMgr.SetPublicTrumpetEnabled(ChatMgr.mode.enablePublicTrumpet)
    ChatMgr.SetMailEnabled(ChatMgr.mode.enableMail)
    ChatMgr.SetTeamEnabled(ChatMgr.mode.enableTeam)
end

function ChatMgr.ClearMessages(releaseNode)
    ChatWidget.ClearMessages(releaseNode)
    ChatWidgetMini.ClearMessages(releaseNode)

    ChatVoice.CancelVoice()
    ChatVoice.StopPlayRecord()
    ChatVoice.DeleteVoiceFiles()

    ChatVoice.ClearMessages()

    ChatMgr.message_array = {}
    ChatMgr.message_showing_ptr = 0
    ChatMgr.unread_message_count = 0

    ChatMgr.voice_map = {}
end

function ChatMgr.IsDebugConfig(text)
    if "*" == string.sub(text, 1, 1) then
        return true, string.sub(text, 2)
    end

    return false, nil
end

function ChatMgr.IsGMCommand(text)
    if "#" == string.sub(text, 1, 1) then
        return true
    end

    return false
end

function ChatMgr.IsCommand(text)
    if "fb " == string.sub(text, 1, 3) then
        return true
    end

    return false
end

function ChatMgr.SendGMCommand(command)
    local commands = string.split(command, "&")
    for _, command in pairs(commands) do
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            print("ChatMgr.SendGMCommand: " .. recv_data.data.msg)
        end

        local params = {
            ["command"] = string.sub(command, 2)
        }
        Network.Send_B_3("gmCommand", params, Recv)
    end
end

local cjson = require("cjson_safe")
function ChatMgr.SendCommand(command)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
    end
    local pos = string.find(string.sub(command, 4, string.len(command)), " ")

    local command_name = ""
    local params = {}
    if pos then
        pos = pos + 3
        command_name = string.sub(command, 4, pos - 1)
        local params_json = string.sub(command, pos + 1, string.len(command))
        params = cjson.decode(params_json)
    else
        command_name = string.sub(command, 4)
    end
    
    Network.Send_B_3(command_name, params, Recv)
end

function ChatMgr.SendTextContent(content, channel, callback, target)
    if "" == content then
        return
    end
    
    local chat_text_def = (require "src.app.chat.model.ChatTextDef").new()
    chat_text_def:Init()

    if channel then
        chat_text_def.channel_type = channel
    else
        chat_text_def.channel_type = ChatMgr.mode.sendingChannel
    end
    chat_text_def.to_name = target or ""
    chat_text_def.content = content

    ChatMgr.SendText(chat_text_def, callback)
end

function ChatMgr.AppendTextContent(content)
    ChatMgr.ShowWidget(true)
    ChatWidget.AppendTextContent(content)
end

function ChatMgr.SendText(chat_text_def, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("ChatMgr.SendText: ok")
        else
            print("ChatMgr.SendText: " .. recv_data.data.msg)
        end

        if nil ~= callback then callback() end
    end

    local params = {
        ["chatType"] = chat_text_def.channel_type,
        ["target"] = chat_text_def.to_name,
        ["content"] = chat_text_def.content
    }
    Network.Send_B_3("chat", params, Recv)
end

function ChatMgr.SendVoice(chat_voice_def, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("ChatMgr.SendVoice: ok")
        else
            print("ChatMgr.SendVoice: " .. recv_data.data.msg)
        end

        if nil ~= callback then callback() end
    end

    local params = {
        ["chatType"] = chat_voice_def.channel_type,
        ["target"] = chat_voice_def.to_name or "",
        ["text"] = chat_voice_def.recognize_results or "",
        ["length"] = chat_voice_def.voice_length or 1000,
        ["url"] = chat_voice_def.url or "",
        ["voiceId"] = tostring(chat_voice_def.voice_id or "")
    }
    Network.Send_B_3("voice", params, Recv)
end

function ChatMgr.ShieldPlayer(playerId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if nil ~= callback then callback() end
        end
    end

    Network.Send_B("player@addBlackList", {["playerId_black"] = playerId}, Recv)
end

function ChatMgr.ShowOffTreasure(bagVid, name, quality)
    local content = "/" .. CustomTag.TREASURE .. " uniqueId=" .. PlayerData.uniqueId .. " .. bagVid=" .. bagVid .. " name=" .. name .. " quality=" .. quality .. "/" 
    ChatMgr.SendTextContent(content, ChatChannelType.COUNTRY)

    MessageInfo.ShowMsgNormal("chat_show_off_success")

    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShowOffTreasure)
end

function ChatMgr.RecvChatTextData(data)

    if data.content then
        data.content = data.content:gsub(">","***")
        data.content = data.content:gsub("<","***")
    end

    local chat_text_def = (require "src.app.chat.model.ChatTextDef").new()
    chat_text_def:Init()

    chat_text_def.channel_type = data.chatType

    chat_text_def.timestamp = data.chatTimestamp

    chat_text_def.from_type = data.from.type
    chat_text_def.from_id   = data.from.id
    chat_text_def.from_name = data.from.name
    chat_text_def.from_official = data.from.officialNick
    chat_text_def.from_pic = data.from.pic
    chat_text_def.from_headframe = data.from.headframe
    chat_text_def.from_is_counsellor = data.from.isCounsellor
    chat_text_def.from_force = data.from.forceId

    chat_text_def.to_type   = data.to.type
    chat_text_def.to_id     = data.to.id
    chat_text_def.to_name   = data.to.name

    chat_text_def.content   = data.content

    if ChatChannelType.ALL_CHANNEL == ChatMgr.mode.receivingChannel[1] or false ~= table.indexof(ChatMgr.mode.receivingChannel, chat_text_def.channel_type) then
        table.insert(ChatMgr.message_showing, chat_text_def)
    end

    table.insert(ChatMgr.message_array, chat_text_def)

    return chat_text_def
end

function ChatMgr.RecvChatVoiceData(data)
    local chat_voice_def = nil
    local is_my_voice = (nil ~= data.voiceId)

    if is_my_voice then
        chat_voice_def = ChatMgr.voice_map[data.voiceId]
        if nil == chat_voice_def then
            chat_voice_def = (require "src.app.chat.model.ChatVoiceDef").new()
            chat_voice_def:Init()
            chat_voice_def.voice_id = data.voiceId
            chat_voice_def.file_path = "Chat/" .. data.voiceId .. ".mp3"
            ChatMgr.voice_map[data.voiceId] = chat_voice_def
        end
    else
        chat_voice_def = (require "src.app.chat.model.ChatVoiceDef").new()
        chat_voice_def:Init()
        chat_voice_def.voice_id = string.gsub(data.voiceUrl or "", ".mp3", "")
        if ProductLine.UseSpeechType == 2 then
            chat_voice_def.voice_id = string.split(chat_voice_def.voice_id, "#")[1]
        end
        ChatMgr.voice_map[chat_voice_def.voice_id] = chat_voice_def
    end

    chat_voice_def.channel_type = data.chatType

    chat_voice_def.timestamp = data.chatTimestamp

    chat_voice_def.from_type = data.from.type
    chat_voice_def.from_id   = data.from.id
    chat_voice_def.from_name = data.from.name
    chat_voice_def.from_official = data.from.officialNick
    chat_voice_def.from_pic = data.from.pic
    chat_voice_def.from_is_counsellor = data.from.isCounsellor
    chat_voice_def.from_headframe = data.from.headframe
    chat_voice_def.from_force = data.from.forceId

    chat_voice_def.to_type   = data.to.type
    chat_voice_def.to_id     = data.to.id
    chat_voice_def.to_name   = data.to.name

    chat_voice_def.voice_length = tonumber(data.voiceLength) or 1000
    chat_voice_def.url          = data.voiceUrl or ""

    chat_voice_def.recognize_results = data.voiceText or ""

    chat_voice_def.played = is_my_voice

    table.insert(ChatMgr.message_array, chat_voice_def)

    if ChatChannelType.ALL_CHANNEL == ChatMgr.mode.receivingChannel[1] or false ~= table.indexof(ChatMgr.mode.receivingChannel, chat_voice_def.channel_type) then
        table.insert(ChatMgr.message_showing, chat_voice_def)
    end

    return chat_voice_def
end

function ChatMgr.RecvNationChatCache(messages)
    for _, data in pairs(messages) do
        if data.voiceUrl then
            ChatMgr.RecvChatVoiceData(data).played = true
        else
            ChatMgr.RecvChatTextData(data)
        end
    end
end

function ChatMgr.AppendReceivedMessageToViews_(chat_message_def)
    if chat_message_def.is_old then
        ChatWidget.AppendMessage(chat_message_def)
        ChatWidgetMini.AppendMessage(chat_message_def)

    else
        local read_1 = ChatWidget.AppendMessage(chat_message_def)
        local read_2 = ChatWidgetMini.AppendMessage(chat_message_def)
        local unread = true

        if PlayerData.id == chat_message_def.from_id then
            unread = false
        else
            if ChatWidget.is_show then
                unread = not read_1
            else
                unread = not read_2
            end

            if iskindof(chat_message_def, "ChatVoiceDef") and not chat_message_def.played then
                if ChatMgr.auto_play_voice then
                    unread = false
                    ChatVoice.PlayRecord(chat_message_def, false)
                end
            end

            if unread then
                ChatMgr.AddUnreadMessage_()
            end
        end

        chat_message_def.is_old = true
    end
end

function ChatMgr.AddUnreadMessage_()
    ChatMgr.unread_message_count = ChatMgr.unread_message_count + 1

    ChatWidget.UpdateUnreadMessageHint()
    ChatWidgetMini.UpdateUnreadMessageHint()
end

function ChatMgr.ClearUnreadMessages()
    ChatMgr.unread_message_count = 0

    ChatWidget.UpdateUnreadMessageHint()
    ChatWidgetMini.UpdateUnreadMessageHint()
end

function ChatMgr.ShowWidget(anim)
    if nil == anim then anim = true end
    ChatWidget.Show(anim)
end

function ChatMgr.HideWidget(anim)
    if nil == anim then anim = true end
    ChatWidget.Hide(anim)
end

function ChatMgr.ShowWidgetMini(anim)
    if nil == anim then anim = true end
    ChatWidgetMini.Show(anim)
end

function ChatMgr.HideWidgetMini(anim)
    if nil == anim then anim = true end
    ChatWidgetMini.Hide(anim)
end

function ChatMgr.ShowPlayerPopup(playerId, playerName, node, serverId, uniqueId, type)
    ChatMgr.playerPopup:Start(playerId, playerName, node, nil, serverId, uniqueId, type)
end

function ChatMgr.StartVoice()
    ChatVoice.StopPlayRecord()

    if ChatMgr.enable_voice then
        ChatVoice.StartVoice()
    end
end

function ChatMgr.CancelVoice()
    ChatVoice.CancelVoice()
end

function ChatMgr.FinishVoice()
    ChatVoice.FinishVoice()
end

function ChatMgr.SetSendVoiceTouchInOut(is_in)
    ChatVoice.SetSendVoiceTouchInOut(is_in)
end

function ChatMgr.AppendRecognizedVoice(chat_voice_def)
    table.insert(ChatMgr.message_showing, chat_voice_def)
end

function ChatMgr.UpdatePlayed(voice_id)
    ChatWidget.UpdateVoiceNodeState(voice_id)
    ChatWidgetMini.UpdateVoiceNodeState(voice_id)
end

--------------------------------------------------------------------------------------

function ChatMgr.CreateRichTextLinkNode(html_string, func)
    local button = wolf.UnitUIMgr:CreateUITemplate("chat_link")
    local rich_text = wolf.UnitUIMgr:GetUINode(button, "label")
    rich_text:SetTextStr(html_string)

    local size = rich_text:GetRichText():GetContentSize()
    UIHelper.HintLableSize(rich_text)
    UIHelper.SetUISize(button, size.x, size.y)
    
    if nil ~= func then
         button:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            if not PageMgr.IsInBattleScene() then func()
            elseif nil == BattleScheduler.battle then func()
            elseif BattleScheduler.battle:CanQuit() then func()
            end
         end)
    end

    return button
end

function ChatMgr.CreatePlayerNode(player_element_data)
    local template
    if nil ~= player_element_data["nation"] then
        template = "new_" .. Utils.GetAreaType(tonumber(player_element_data["nation"]))
    else
        template = "new_xitong_2"
    end

    return ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({player_element_data["name"], template, 20}), function()
        UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, tonumber(player_element_data["id"]))
    end)
end

function ChatMgr.CreateCityNode(city_element_data)
    local cityId = tonumber(city_element_data["id"])
    local cityName = wolf.TranslateMgr:GetInstance():GetText(CfgMgr.citylist[cityId % 10000].name)
    if cityId > 10000 then
        cityName = ChatMgr.crossWorldPrefix .. cityName
    end

    return ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({cityName, "new_ts2", 20}), function()
        local cityId = tonumber(city_element_data["id"])
        if BattleMgr.isIn then
            BattleMgr.Quit(false, {["cityId"] = cityId % 10000, ["isCross"] = cityId > 10000})
        else
            WGroupMgr.JumpToCity(cityId)
        end
    end)
end

function ChatMgr.CreateNationNode(nation_element_data)
    local nationName = Utils.GetNationName_2(tonumber(nation_element_data["id"]))
    local nationTemplate = "new_" .. Utils.GetAreaType(tonumber(nation_element_data["id"]))

    return ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({nationName, nationTemplate, 20}), function()end)
end

function ChatMgr.CreateHeroNode(hero_element_data)
    local heroData = Config.GetDataWithId("hero", "id")[hero_element_data["id"]]
    local heroName = hero_element_data["name"]
    local heroTemplate = "new_" .. Utils.GetQuality(tonumber(heroData["aptitude"]))

    return ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({heroName, heroTemplate, 20}), function()
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(tonumber(heroData["champ_id"])))
    end)
end

function ChatMgr.CreateTreasureNode(treasure_element_data)
    local treasureName = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), treasure_element_data["name"])
    local treasureTemplate = "new_" .. Utils.GetQuality(tonumber(treasure_element_data["quality"]))

    local node
    node = ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({treasureName, treasureTemplate, 20}), function()
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                TipsMgr.ShowTreasureTip(recv_data.data, node, "bottom", 0, true, 1)
            end
        end
        Network.Send_A("treasure@getPlayerTreasureInfo", {vid = tonumber(treasure_element_data["bagVid"]), uniqueId = treasure_element_data["uniqueId"]}, Recv)
    end)

    return node
end

function ChatMgr.CreateItemNode(item_element_data)
    local itemName = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), item_element_data["name"])
    local itemTemplate = "new_" .. Utils.GetQuality(tonumber(item_element_data["quality"]))

    return ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({itemName, itemTemplate, 20}), function()
    end)
end

--------------------------------------------------------------------------------------

function ChatMgr.SetDelegate(delegate)
    ChatMgr.delegate = delegate
end

--------------------------------------------------------------------------------------

function ChatMgr.Trace(msg)
    local chat_text_def = (require "src.app.chat.model.ChatTextDef").new()
    chat_text_def:Init()

    chat_text_def.channel_type = ChatChannelType.SYSTEM

    chat_text_def.timestamp = os.time()

    chat_text_def.from_type = ChatTalkerType.SYSTEM
    chat_text_def.from_id   = 0
    chat_text_def.from_name = ""

    chat_text_def.to_type   = ChatTalkerType.PLAYER
    chat_text_def.to_id     = 0
    chat_text_def.to_name   = ""

    chat_text_def.content = tostring(msg)

    if ChatChannelType.ALL_CHANNEL == ChatMgr.mode.receivingChannel[1] or false ~= table.indexof(ChatMgr.mode.receivingChannel, chat_text_def.channel_type) then
        table.insert(ChatMgr.message_showing, chat_text_def)
    end

    table.insert(ChatMgr.message_array, chat_text_def)

    print("ChatMgr Trace - " .. chat_text_def.content)
end

--------------------------------------------------------------------------------------

function ChatMgr.IsCanSendMsg()
    return false
end