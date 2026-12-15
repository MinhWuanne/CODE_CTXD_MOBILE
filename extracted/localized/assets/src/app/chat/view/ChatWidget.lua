 ChatWidget = ChatWidget or {}

ChatWidget.is_voice_to_cancel = false

function ChatWidget.CreateUI()
    local function OnScroll(event)
        if ChatMgr.unread_message_count > 0 and ChatWidget.page_messages:IsOnTail() then
            ChatMgr.ClearUnreadMessages()
        end
    end

    local function OnPressVoiceBtn()
        ChatWidget.is_voice_to_cancel = false
        ChatMgr.StartVoice()
        ChatMgr.SetSendVoiceTouchInOut(true)
    end

    local function OnMoveOutVoiceBtn()
        ChatWidget.is_voice_to_cancel = true
        ChatMgr.SetSendVoiceTouchInOut(false)
    end

    local function OnMoveInVoicrBtn()
        ChatWidget.is_voice_to_cancel = false
        ChatMgr.SetSendVoiceTouchInOut(true)
    end

    local function OnReleaseVoiceBtn()
        if ChatWidget.is_voice_to_cancel then
            ChatMgr.CancelVoice()
        else
            ChatMgr.FinishVoice()
        end
    end

    ChatWidget.layout = wolf.UnitUIMgr:CreateUITemplate("chat_widget")
    ChatWidget.layout:SetCreateRenderLayer(true)
    ChatWidget.layout:NotReleaseByParent()

    ChatWidget.panel_chat_widget = wolf.UnitUIMgr:GetUINode(ChatWidget.layout, "Panel_chat_widget")
    ChatWidget.page_messages = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "Page_messages")
    ChatWidget.effi_page_messages = (require "src.app.common.utility.EfficientPage").new(
        ChatWidget.page_messages, 0, ChatWidget.CreateMessageInPage_, ChatWidget.DestroyMessageInPage_, ChatWidget.GetMessageHeightInPage_)

    ChatWidget.scrollbar = ChatWidget.page_messages:GetScroll()
    ChatWidget.panel_new_message_hint = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "Panel_new_message_hint")
    ChatWidget.label_new_message_hint = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_new_message_hint, "Label_new_message_hint")
    ChatWidget.editbox = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "Image_input/EditBox_input")
    ChatWidget.btn_send_text = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "PushButton_send_text/btn")
    wolf.UnitUIMgr:GetUINode(ChatWidget.btn_send_text, "label"):SetTextStr("chat_send")
    ChatWidget.btn_send_voice = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "PushButton_send_voice")
    ChatWidget.btn_close = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "PushButton_close")
    ChatWidget.lbl_auto_play = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "Label_auto_play_voice")
    ChatWidget.cbx_auto_play = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "ToggleButton_auto_play_voice")
    ChatWidget.lbl_voice_to_text = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "Label_voice_to_text")
    ChatWidget.cbx_voice_to_text = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "ToggleButton_voice_to_text")
    ChatWidget.img_team = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "Image_team")
    ChatWidget.cbx_team = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "ToggleButton_team")

    ChatWidget.layout_emotion = wolf.UnitUIMgr:CreateUITemplate("chat_emotion")
    ChatWidget.layout_emotion:SetCreateRenderLayer(true)
    ChatWidget.layout_emotion:NotReleaseByParent()
    ChatWidget.panel_emotion = wolf.UnitUIMgr:GetUINode(ChatWidget.layout_emotion, "Panel_emotion")
    ChatWidget.box_emotion = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_emotion, "Box_emotion")
    ChatWidget.btn_emotion_btn = wolf.UnitUIMgr:GetUINode(ChatWidget.panel_chat_widget, "PushButton_emotion")
        

    if ProductLine.UseMainland and not ProductLine.enableSendMsg then
        ChatWidget.btn_send_voice:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() 
            MessageInfo.ShowMsgError("SendMsgTips2")
        end)
    else
        ChatWidget.btn_send_voice:AddEventLua(Evt.Evt_Core_UI_PushButton_Press, OnPressVoiceBtn)
        ChatWidget.btn_send_voice:AddEventLua(Evt.Evt_Core_UI_PushButton_Out, OnMoveOutVoiceBtn)
        ChatWidget.btn_send_voice:AddEventLua(Evt.Evt_Core_UI_PushButton_In, OnMoveInVoicrBtn)
        ChatWidget.btn_send_voice:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, OnReleaseVoiceBtn)
    end

    ChatWidget.btn_send_text:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChatWidget.SendText_)

    ChatWidget.btn_emotion_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChatWidget.ShowEmotionPanel_)
    ChatWidget.box_emotion:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ChatWidget.SetEmotionItem_)
    if ProductLine.efunRPIN or ProductLine.efunXM then
        ChatWidget.box_emotion:SetItemNum(60)
    else
        ChatWidget.box_emotion:SetItemNum(12)
    end

    ChatWidget.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() ChatMgr.HideWidget(true) end)

    ChatWidget.scrollbar:SendEvtWhenChange()
    ChatWidget.scrollbar:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, OnScroll)

    ChatWidget.panel_popup = nil

    ChatWidget.calc_size_templates = {}
end

function ChatWidget.DisposeUI()
    ChatWidget.layout:LeaveParent()
    ChatWidget.layout:UnActive()
    ChatWidget.layout = nil

    ChatWidget.layout_emotion:LeaveParent()
    ChatWidget.layout_emotion:UnActive()
    ChatWidget.layout_emotion = nil

    ChatWidget.panel_chat_widget = nil
    ChatWidget.effi_page_messages:Dispose()
    ChatWidget.effi_page_messages = nil
    ChatWidget.page_messages = nil
    ChatWidget.scrollbar = nil
    ChatWidget.panel_new_message_hint = nil
    ChatWidget.label_new_message_hint = nil
    ChatWidget.editbox = nil
    ChatWidget.btn_send_text = nil
    ChatWidget.btn_send_voice = nil
    ChatWidget.btn_emotion_btn = nil
    ChatWidget.btn_close = nil
    ChatWidget.lbl_auto_play = nil
    ChatWidget.cbx_auto_play = nil
    ChatWidget.lbl_voice_to_text = nil
    ChatWidget.cbx_voice_to_text = nil
    ChatWidget.img_team = nil
    ChatWidget.cbx_team = nil

    ChatWidget.panel_emotion = nil
    ChatWidget.box_emotion = nil

    for _, template in pairs(ChatWidget.calc_size_templates) do
        template:UnActive()
    end
    ChatWidget.calc_size_templates = nil
end

function ChatWidget.Show(anim)
    ChatWidget.layout:Show()

    if true == anim then
        ChatWidget.panel_chat_widget:PlayShow()
    else
        ChatWidget.panel_chat_widget:Show()
    end

    ChatWidget.page_messages:SetCurScroll(ChatWidget.page_messages:GetScrollLength(), true)
    ChatMgr.ClearUnreadMessages()

    local status = 0
    if ChatMgr.auto_play_voice then status = 1 end
    ChatWidget.cbx_auto_play:RemoveEventLua(Evt.Evt_Core_UI_ToggleButton_0)
    ChatWidget.cbx_auto_play:RemoveEventLua(Evt.Evt_Core_UI_ToggleButton_1)
    ChatWidget.cbx_auto_play:SetStatus(status)
    ChatWidget.cbx_auto_play:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
        ChatMgr.auto_play_voice = false
        ClientLocalData.UserInfo["auto_play_voice"] = 0
        ClientLocalData.SaveUserInfo()
    end)
    ChatWidget.cbx_auto_play:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
        ChatMgr.auto_play_voice = true
        ClientLocalData.UserInfo["auto_play_voice"] = 1
        ClientLocalData.SaveUserInfo()
    end)

    local status = 0
    if ChatMgr.voice_to_text then status = 1 end
    ChatWidget.cbx_voice_to_text:RemoveEventLua(Evt.Evt_Core_UI_ToggleButton_0)
    ChatWidget.cbx_voice_to_text:RemoveEventLua(Evt.Evt_Core_UI_ToggleButton_1)
    ChatWidget.cbx_voice_to_text:SetStatus(status)
    ChatWidget.cbx_voice_to_text:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
        ChatMgr.voice_to_text = false
        ClientLocalData.UserInfo["voice_to_text"] = 0
        ClientLocalData.SaveUserInfo()
    end)
    ChatWidget.cbx_voice_to_text:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
        ChatMgr.voice_to_text = true
        ClientLocalData.UserInfo["voice_to_text"] = 1
        ClientLocalData.SaveUserInfo()
    end)

    ChatWidget.cbx_team:SetStatus(1)

    ChatWidget.is_show = true
end

function ChatWidget.Hide(anim)
    if ChatWidget.panel_emotion:IsVisible() then
        ChatWidget.HideEmotionPanel_(anim)
    end

    ChatWidget.editbox:CloseKeyboard()

    if true == anim then
        ChatWidget.panel_chat_widget:PlayHide()
    else
        ChatWidget.panel_chat_widget:Hide()
    end
    ChatWidget.is_show = false
end

function ChatWidget.SetVoiceEnabled(enable)
    ChatWidget.btn_send_voice:SetVisible(enable)

    ChatWidget.lbl_auto_play:SetVisible(enable)
    ChatWidget.cbx_auto_play:SetVisible(enable)

    ChatWidget.lbl_voice_to_text:SetVisible(enable and ChatMgr.recognize_voice)
    ChatWidget.cbx_voice_to_text:SetVisible(enable and ChatMgr.recognize_voice)
end

function ChatWidget.SetTeamEnabled(enable)
    ChatWidget.img_team:SetVisible(enable)
    ChatWidget.cbx_team:SetVisible(enable)
end

function ChatWidget.InitMessagePage(num)
    ChatWidget.effi_page_messages:SetInitItemNum(num)
end

function ChatWidget.AppendMessage(chat_message_def)
    return ChatWidget.effi_page_messages:Push(chat_message_def.from_id == PlayerData.id)
end

function ChatWidget.GetMessageHeightInPage_(idx)
    local chat_message_def = ChatMgr.message_showing[idx]

    if nil == chat_message_def.node_in_widget_height then
        local templateName
        if ChatTalkerType.SYSTEM == chat_message_def.from_type then
            templateName = "chat_item_system"
        elseif PlayerData.id == chat_message_def.from_id or PlayerData.uniqueId == chat_message_def.from_id then
            templateName = "chat_item_mine"
        else
            templateName = "chat_item_others"
        end
        if nil == ChatWidget.calc_size_templates[templateName] then
            ChatWidget.calc_size_templates[templateName] = wolf.UnitUIMgr:CreateUITemplate(templateName)
        end

        local node = ChatWidget.calc_size_templates[templateName]

        local label_msg = wolf.UnitUIMgr:GetUINode(node, "Label_msg")
        label_msg:SetTextStr(chat_message_def:GenerateHTMLString("new_talk", 20))
        ChatWidget.AddCustomNode_(label_msg:GetRichText())

        local delta_height = label_msg:GetRichText():GetContentSize().y - label_msg:GetSize().y

        local node_height
        if delta_height > 0 then
            node_height = node:GetSize().y + delta_height
        else
            node_height = node:GetSize().y
        end

        chat_message_def.node_in_widget_height = node_height
    end
    return chat_message_def.node_in_widget_height
end   

function ChatWidget.CreateMessageInPage_(idx)
    local chat_message_def = ChatMgr.message_showing[idx]

    local templateName
    if ChatTalkerType.SYSTEM == chat_message_def.from_type then
        templateName = "chat_item_system"
    elseif PlayerData.id == chat_message_def.from_id  or PlayerData.uniqueId == chat_message_def.from_id then
        templateName = "chat_item_mine"
    else
        templateName = "chat_item_others"
    end

    local node = wolf.UnitUIMgr:CreateUITemplate(templateName)
    node:NotReleaseByParent()

    local label_timestamp = wolf.UnitUIMgr:GetUINode(node, "Label_timestamp")
    label_timestamp:SetTextStr(os.date("%H:%M", chat_message_def.timestamp / 1000))

    if ChatTalkerType.SYSTEM == chat_message_def.from_type then
        ChatWidget.SetMsgAndExpandNode_(node, chat_message_def)
    else

        local ui_player_pic = wolf.UnitUIMgr:GetUINode(node, "player_pic")
        -- local player_pic = UIicon.CreateItemData()
        -- player_pic.mode = 1
        -- player_pic.type = 9
        -- player_pic.pic = chat_message_def.from_pic

        local data = {
            pic = chat_message_def.from_pic,
            headframe = chat_message_def.from_headframe,
        }

        UIicon.SetItem(ui_player_pic, UIicon.RolePics(data), function()
            if ChatChannelType.ALL_STAR_GAME ~= chat_message_def.channel_type then
                ChatMgr.ShowPlayerPopup(chat_message_def.from_id, chat_message_def.from_name, ui_player_pic)
            end
        end)
        DownloadMgr.AddDownloadPic("ChatWidget", chat_message_def.from_pic, ui_player_pic, idx)

        local label_name = wolf.UnitUIMgr:GetUINode(node, "Label_name")

        local official_str = ""
        local official_template = "new_common"
        if ChatChannelType.TEAM ~= chat_message_def.channel_type then
            if wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_1") == chat_message_def.from_official
            then
                official_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), chat_message_def.from_official)
                official_template = "new_zhanli"
            elseif  wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_2") == chat_message_def.from_official or
                    wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_3") == chat_message_def.from_official
            then
                official_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), chat_message_def.from_official)
                official_template = "new_ts1"
            end
        end

        local counsellor_str = ""
        if ChatChannelType.TEAM ~= chat_message_def.channel_type then
            if chat_message_def.from_is_counsellor and ( NationMgr.IsCounsellorEnable() or ChatChannelType.ALL_STAR_GAME == chat_message_def.channel_type ) then
                counsellor_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), wolf.TranslateMgr:GetInstance():GetText("chat_counsellor"))
            end
        end

        local force_str = ""
        local force_template = "new_common"
        if ChatChannelType.PUBLIC == chat_message_def.channel_type then
            force_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), wolf.TranslateMgr:GetInstance():GetText(Utils.GetAreaName(chat_message_def.from_force)))
            force_template = "new_" .. Utils.GetAreaType(chat_message_def.from_force)
        end

        local team_str = ""
        if ChatChannelType.TEAM == chat_message_def.channel_type then
            team_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), wolf.TranslateMgr:GetInstance():GetText("chat_team"))
        end

        local voice_bubble = wolf.UnitUIMgr:GetUINode(node, "voice_bubble")
        voice_bubble:SetVisible(iskindof(chat_message_def, "ChatVoiceDef"))

        if PlayerData.id == chat_message_def.from_id  or PlayerData.uniqueId == chat_message_def.from_id then
            label_name:SetTextStr(Utils.GenerateHtmlStr(
                {chat_message_def.from_name, "new_common", 20},
                {counsellor_str, "new_zhanli", 20},
                {official_str, official_template, 20},
                {force_str, force_template, 20},
                {team_str, "new_ts2", 20}))

            if iskindof(chat_message_def, "ChatVoiceDef") then
                ChatWidget.InitVoiceBubble_(voice_bubble, chat_message_def, 300 - label_name:GetRichText():GetContentSize().x)
                voice_bubble:SetLocalPos(cc.p(label_name:GetLocalPos().x + label_name:GetSize().x - label_name:GetRichText():GetContentSize().x - voice_bubble:GetSize().x - 5, voice_bubble:GetLocalPos().y))
            end

            ChatWidget.SetMsgAndExpandNode_(node, chat_message_def)
        
        else
            label_name:SetTextStr(Utils.GenerateHtmlStr(
                {team_str, "new_ts2", 20},
                {force_str, force_template, 20},
                {official_str, official_template, 20},
                {counsellor_str, "new_zhanli", 20},
                {chat_message_def.from_name, "new_common", 20}))

            if iskindof(chat_message_def, "ChatVoiceDef") then
                ChatWidget.InitVoiceBubble_(voice_bubble, chat_message_def, 300 - label_name:GetRichText():GetContentSize().x)
                voice_bubble:SetLocalPos(cc.p(label_name:GetLocalPos().x + label_name:GetRichText():GetContentSize().x + 5, voice_bubble:GetLocalPos().y))
            end
            
            ChatWidget.SetMsgAndExpandNode_(node, chat_message_def)
        end

        if ChatChannelType.PUBLIC == chat_message_def.channel_type then
            node:SetImageInfo("liaotian_guojia_bg" .. chat_message_def.from_force)
        else
            node:SetImageInfo("")
        end
    end

    chat_message_def.node_in_widget = node
    chat_message_def.node_in_widget_height = node:GetSize().y

    return node
end

function ChatWidget.DestroyMessageInPage_(idx)
    local chat_message_def = ChatMgr.message_showing[idx]

    chat_message_def.node_in_widget:UnActive()
    chat_message_def.node_in_widget = nil

    DownloadMgr.DeleteDownloadPic("ChatWidget", idx)
end

function ChatWidget.SetMsgAndExpandNode_(node, chat_message_def)
    local label_msg = wolf.UnitUIMgr:GetUINode(node, "Label_msg")
    label_msg:SetTextStr(chat_message_def:GenerateHTMLString("new_talk", 20))
    ChatWidget.AddCustomNode_(label_msg:GetRichText())

    local content_size = label_msg:GetRichText():GetContentSize()
    local label_size = label_msg:GetSize()

    UIHelper.HintLableSize(label_msg)
    ChatWidget.AddCustomNode_(label_msg:GetRichText())

    if ChatTalkerType.SYSTEM ~= chat_message_def.from_type and PlayerData.id == chat_message_def.from_id then
        if content_size.x < label_size.x then
            label_msg:SetLocalPos(cc.p(12 + label_size.x - content_size.x, label_msg:GetLocalPos().y))
        end
    end

    local delta_height = content_size.y - label_size.y

    if delta_height > 0 then
        UIHelper.SetUISize(node, nil, node:GetSize().y + delta_height)

        local child_count = node:GetChildNum()
        local child = nil
        for i = 0, child_count - 1 do
            child = node:GetChildAt(i)
            if child ~= label_msg then
                child:SetLocalDeltaPos(cc.p(0, delta_height))
            end
        end
    end
end

function ChatWidget.ResetNode_(node, chat_message_def)
    if node._child_delta_height then
        local child_count = node:GetChildNum()
        local child = nil
        for i = 0, child_count - 1 do
            child = node:GetChildAt(i)
            child:SetLocalDeltaPos(cc.p(0, -node._child_delta_height))
        end

        node._child_delta_height = nil
    end

    if node._size_height then
        UIHelper.SetUISize(node, nil, node._size_height)
        node._size_height = nil
    end
end

function ChatWidget.InitVoiceBubble_(bubble, chat_voice_def, max_width)
    local bubble_width = math.ceil(chat_voice_def.voice_length / 1000) * 15 + 30
    if max_width and bubble_width > max_width then
        bubble_width = max_width
    end

    local btn_bubble = wolf.UnitUIMgr:GetUINode(bubble, "btn_bubble")
    local panel_info = wolf.UnitUIMgr:GetUINode(bubble, "Panel_info")
    UIHelper.SetUISize(btn_bubble, bubble_width, nil)
    UIHelper.SetUISize(bubble, panel_info:GetSize().x + bubble_width, nil)

    if PlayerData.id == chat_voice_def.from_id or PlayerData.uniqueId == chat_voice_def.from_id then
        
    else
        panel_info:SetLocalPos(cc.p(bubble_width, panel_info:GetLocalPos().y))
    end

    local label_voice_length = wolf.UnitUIMgr:GetUINode(panel_info, "Label_voice_length")
    label_voice_length:SetTextStr(math.ceil(chat_voice_def.voice_length / 1000) .. "''")

    btn_bubble:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ChatVoice.PlayRecord(chat_voice_def, true)
    end)

    local image_hint = wolf.UnitUIMgr:GetUINode(panel_info, "Image_hint")
    image_hint:SetVisible(not chat_voice_def.played)
end

function ChatWidget.SendText_()
    local content = ChatWidget.editbox:GetText()

    if "" == content then
        return
    end

    if ProductLine.UseMainland and not ProductLine.enableSendMsg then
        MessageInfo.ShowMsgError("SendMsgTips1")
        return
    end
    
    local isDebugConfig, config = ChatMgr.IsDebugConfig(content)
    local sign = "ZWXhoueiingCode: "
    if isDebugConfig then
        if string.find(config,"city") then
           WorldMgr.GMToCity(config)
           return 
        elseif string.find(config,sign) == 1 then
            local code = string.sub(config,string.len(sign) + 1)
            SdkMgr.SaveWhiteCode(code)
            return
        end

        ChatMgr.Trace(Utils.ClientDebugConfig(config))
        return
    end

    if ChatMgr.IsGMCommand(content) then
        ChatMgr.SendGMCommand(content)
        return
    end

    if ChatMgr.IsCommand(content) then
        ChatMgr.SendCommand(content)
        return
    end

    if ChatMgr.enable_team and 1 == ChatWidget.cbx_team:GetStatus() then
        ChatMgr.SendTextContent(content, ChatChannelType.TEAM)
    else
        ChatMgr.SendTextContent(content)
    end

    ChatWidget.editbox:SetText("")
end

function ChatWidget.ShowEmotionPanel_()
    ChatWidget.panel_emotion:PlayShow()

    local btn
    ChatWidget.modal_emotion, btn = Utils.AddModal(ChatWidget.btn_send_text, 0)
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() ChatWidget.HideEmotionPanel_(true) end)
end

function ChatWidget.HideEmotionPanel_(anim)
    if nil == anim then anim = true end

    if true == anim then
        ChatWidget.panel_emotion:PlayHide()
    else
        ChatWidget.panel_emotion:Hide()
    end

    Utils.RemoveModal(ChatWidget.modal_emotion, not anim)
    ChatWidget.modal_emotion = nil
end

function ChatWidget.SetEmotionItem_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    if nil == ui:GetChildByName("emotion") then
        local action_res = tostring(index + 1)
        local length = string.len(action_res)
        if 1 == length then
            action_res = "00".. action_res
        elseif 2 == length then
            action_res = "0" .. action_res
        end

        local emotion = nil
        if ProductLine.efunRPIN or ProductLine.efunXM then
            emotion = display.newFrame()
            emotion:SetFileInfo("Data/Art/UI_new/func_chat_emotion_2.plist")
            emotion:SetFrame(action_res)
            emotion:SetNodeName("emotion")
        else
            emotion = display.newAction()
            emotion:SetFileInfo("Data/Art/UI_new/func_chat_emotion.action")
            emotion:SetAction(action_res)
            emotion:SetNodeName("emotion")
            emotion:Play()
        end
    
        local size = ui:GetSize()
        emotion:SetLocalPos(cc.p(size.x / 2, size.y / 2))
    
        ui:AddChild(emotion)

        local function OnClick()
            local content = ChatWidget.editbox:GetText()
            ChatWidget.editbox:SetText(content .. "/" .. action_res)
        end

        ui:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnClick)
    end
end

function ChatWidget.CreateRichTextForTextMsg_(ui_rich_text, chat_text_def)
    ui_rich_text:SetTextStr(chat_text_def:GenerateHTMLString("new_talk", 20))
    ChatWidget.AddCustomNode_(ui_rich_text:GetRichText())
end

function ChatWidget.AddCustomNode_(rich_text)
    local custom_element_count = rich_text:GetCustomElementCount()
    local custom_element = nil
    local custom_element_data = nil
    for i = 0, custom_element_count - 1 do
        custom_element = rich_text:GetCustomElementAt(i)
        custom_element_data = custom_element:GetData()

        if CustomTag.PLAYER == custom_element_data.Tag then
            custom_element:SetNode(ChatMgr.CreatePlayerNode(custom_element_data))
        elseif CustomTag.CITY == custom_element_data.Tag then
            custom_element:SetNode(ChatMgr.CreateCityNode(custom_element_data))
        elseif CustomTag.NATION == custom_element_data.Tag then
            custom_element:SetNode(ChatMgr.CreateNationNode(custom_element_data))
        elseif CustomTag.HERO == custom_element_data.Tag then
            custom_element:SetNode(ChatMgr.CreateHeroNode(custom_element_data))
        elseif CustomTag.TREASURE == custom_element_data.Tag then
            custom_element:SetNode(ChatMgr.CreateTreasureNode(custom_element_data))
        elseif CustomTag.ITEM == custom_element_data.Tag then
            custom_element:SetNode(ChatMgr.CreateItemNode(custom_element_data))
        end
    end

    if custom_element_count > 0 then
        rich_text:Format()
    end
end

function ChatWidget.ClearMessages()
    ChatWidget.effi_page_messages:Clear()
end

function ChatWidget.UpdateUnreadMessageHint()
    if ChatMgr.unread_message_count > 0 then
        ChatWidget.panel_new_message_hint:Show()
        ChatWidget.label_new_message_hint:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("chat_new_message_1") .. ChatMgr.unread_message_count .. wolf.TranslateMgr:GetInstance():GetText("chat_new_message_2"))
    else
        ChatWidget.panel_new_message_hint:Hide()
    end
end

function ChatWidget.UpdateVoiceNodeState(voice_id)
    local chat_voice_def = ChatMgr.voice_map[voice_id]
    if nil == chat_voice_def then return end

    local node = chat_voice_def.node_in_widget
    if nil == node then return end

    local image_hint = wolf.UnitUIMgr:GetUINode(node, "voice_bubble/Panel_info/Image_hint")
    image_hint:SetVisible(not chat_voice_def.played)
end

function ChatWidget.AppendTextContent(content)
    ChatWidget.editbox:SetText(ChatWidget.editbox:GetText() .. content)
end