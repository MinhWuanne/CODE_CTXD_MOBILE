ChatWidgetMini = ChatWidgetMini or {}

ChatWidgetMini.is_voice_to_cancel = false

function ChatWidgetMini.CreateUI()
    local function OnScroll(event)
        if ChatWidget.is_show then return end

        if ChatMgr.unread_message_count > 0 and ChatWidgetMini.page_messages:IsOnTail() then
            ChatMgr.ClearUnreadMessages()
        end
    end

    local function OnPressVoiceBtn()
        ChatPublicTrumpet.Over()

        ChatWidgetMini.is_voice_to_cancel = false
        ChatMgr.StartVoice()
        ChatMgr.SetSendVoiceTouchInOut(true)
    end

    local function OnMoveOutVoiceBtn()
        ChatWidgetMini.is_voice_to_cancel = true
        ChatMgr.SetSendVoiceTouchInOut(false)
    end

    local function OnMoveInVoicrBtn()
        ChatWidgetMini.is_voice_to_cancel = false
        ChatMgr.SetSendVoiceTouchInOut(true)
    end

    local function OnReleaseVoiceBtn()
        if ChatWidgetMini.is_voice_to_cancel then
            ChatMgr.CancelVoice()
        else
            ChatMgr.FinishVoice()
        end
    end

    ChatWidgetMini.layout = wolf.UnitUIMgr:CreateUITemplate("chat_widget_mini")
    ChatWidgetMini.layout:SetCreateRenderLayer(true)
    ChatWidgetMini.layout:NotReleaseByParent()

    ChatWidgetMini.panel_chat_widget_mini = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.layout, "Panel_chat_widget_mini")
    
    ChatWidgetMini.page_messages = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_chat_widget_mini, "Panel_messages/Page_messages")
    ChatWidgetMini.effi_page_messages = (require "src.app.common.utility.EfficientPage").new(ChatWidgetMini.page_messages, 0,
        ChatWidgetMini.CreateMessageInPage_, ChatWidgetMini.DestroyMessageInPage_, ChatWidgetMini.GetMessageHeightInPage_)

    ChatWidgetMini.scrollbar = ChatWidgetMini.page_messages:GetScroll()

    ChatWidgetMini.panel_new_message_hint = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_chat_widget_mini, "Panel_new_message_hint")
    ChatWidgetMini.label_new_message_hint = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_new_message_hint, "Label_new_message_hint")

    ChatWidgetMini.panel_open_chat_widget = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_chat_widget_mini, "Panel_open_chat_widget")
    ChatWidgetMini.panel_open_chat_widget.btn = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_open_chat_widget, "btn")
    ChatWidgetMini.panel_open_chat_widget.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ChatMgr.ShowWidget(true)
    end)

    ChatWidgetMini.panel_voice = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_chat_widget_mini, "Panel_voice")
    ChatWidgetMini.panel_voice.btn = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_voice, "btn")

    if ProductLine.UseMainland and not ProductLine.enableSendMsg then
        ChatWidgetMini.panel_voice.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() 
            MessageInfo.ShowMsgError("SendMsgTips2")
        end)
    else
        ChatWidgetMini.panel_voice.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Press, OnPressVoiceBtn)
        ChatWidgetMini.panel_voice.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Out, OnMoveOutVoiceBtn)
        ChatWidgetMini.panel_voice.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_In, OnMoveInVoicrBtn)
        ChatWidgetMini.panel_voice.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, OnReleaseVoiceBtn)
    end

    ChatWidgetMini.panel_public_trumpet = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_chat_widget_mini, "Panel_public_trumpet")
    ChatWidgetMini.panel_public_trumpet.btn = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_public_trumpet, "btn")
    ChatWidgetMini.panel_public_trumpet.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ChatVoice.CancelVoice()
        ChatPublicTrumpet.Start()
    end)

    ChatWidgetMini.panel_mail = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_chat_widget_mini, "Panel_mail")
    ChatWidgetMini.panel_mail.btn = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_mail, "btn")
    ChatWidgetMini.panel_mail.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ChatVoice.CancelVoice()
        ChatPublicTrumpet.Over()
        PageMgr.OpenMgr("MailMgr", Common.Pack(0))
    end)

    ChatWidgetMini.scrollbar:SendEvtWhenChange()
    ChatWidgetMini.scrollbar:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, OnScroll)

    ChatWidgetMini.RefreshMailUnRead()

    ChatWidgetMini.calc_size_template = wolf.UnitUIMgr:CreateUITemplate("chat_item_mini")
end

function ChatWidgetMini.RefreshMailUnRead()
    local mail_red_pt = wolf.UnitUIMgr:GetUINode(ChatWidgetMini.panel_mail.btn, "red_point")
    local unreadMailCount = ValueModify.GetValue(ValueModify.type.unreadMailCount) or 0
    mail_red_pt:SetVisible(unreadMailCount > 0 or MailMgr.hasUnreadPrivateMail)
end

function ChatWidgetMini.DisposeUI()
    ChatWidgetMini.layout:LeaveParent()
    ChatWidgetMini.layout:UnActive()
    ChatWidgetMini.layout = nil

    ChatWidgetMini.panel_chat_widget_mini = nil
    ChatWidgetMini.effi_page_messages:Dispose()
    ChatWidgetMini.effi_page_messages = nil
    ChatWidgetMini.page_messages = nil
    ChatWidgetMini.scrollbar = nil
    ChatWidgetMini.panel_new_message_hint = nil
    ChatWidgetMini.label_new_message_hint = nil
    ChatWidgetMini.btn_open_chat_widget = nil
    ChatWidgetMini.btn_send_voice = nil

    ChatWidgetMini.calc_size_template:UnActive()
    ChatWidgetMini.calc_size_template = nil

    -- ValueModify.RemoveEventListen(ValueModify.type.unreadMailCount, ChatWidgetMini.unreadMailCount)
end

function ChatWidgetMini.Show(anim)
    ChatWidgetMini.layout:Show()

    if true == anim then
        ChatWidgetMini.panel_chat_widget_mini:PlayShow()
    else
        ChatWidgetMini.panel_chat_widget_mini:Show()
    end

--    ChatWidgetMini.page_messages:SetCurScroll(ChatWidgetMini.page_messages:GetScrollLength(), true);
--    ChatMgr.ClearUnreadMessages()

    ChatWidgetMini.is_show = true
end

function ChatWidgetMini.Hide(anim)
    if true == anim then
        ChatWidgetMini.panel_chat_widget_mini:PlayHide()
    else
        ChatWidgetMini.panel_chat_widget_mini:Hide()
    end

    ChatWidgetMini.is_show = false
end

function ChatWidgetMini.SetVoiceEnabled(enable)
    ChatWidgetMini.panel_voice:SetVisible(enable)
    ChatWidgetMini.ReArrangeBtns()
end

function ChatWidgetMini.SetPublicTrumpetEnabled(enable)
    ChatWidgetMini.panel_public_trumpet:SetVisible(enable)
    ChatWidgetMini.ReArrangeBtns()
end

function ChatWidgetMini.SetMailEnabled(enable)
    ChatWidgetMini.panel_mail:SetVisible(enable)
    ChatWidgetMini.ReArrangeBtns()
end

function ChatWidgetMini.ReArrangeBtns()
    local btns = {ChatWidgetMini.panel_open_chat_widget, ChatWidgetMini.panel_voice, ChatWidgetMini.panel_public_trumpet, ChatWidgetMini.panel_mail}
    for i = #btns, 1, -1 do
        if not btns[i]:IsVisible() then
            table.remove(btns, i)
        end
    end

    for i, btn in pairs(btns) do
        btn:SetLocalPos(cc.p(4 + (64 + 11) * (i - 1), 125))
    end

    MainUI.SetLevelBtnPos(#btns)
end

function ChatWidgetMini.InitMessagePage(num)
    ChatWidgetMini.effi_page_messages:SetInitItemNum(num)
end

-- 返回是否被添加到了可见的地方
function ChatWidgetMini.AppendMessage(chat_message_def)
    return ChatWidgetMini.effi_page_messages:Push(chat_message_def.from_id == PlayerData.id)
end

function ChatWidgetMini.GetMessageHeightInPage_(idx)
    local chat_message_def = ChatMgr.message_showing[idx]

    if nil == chat_message_def.node_in_widget_mini_height then
        local node = ChatWidgetMini.calc_size_template

        local label_msg = wolf.UnitUIMgr:GetUINode(node, "Label_msg")
        local html_string = chat_message_def:GenerateHTMLString("new_talk", 20, false)
        if iskindof(chat_message_def, "ChatVoiceDef") then
            html_string = html_string .. Utils.GenerateHtmlStr({chat_message_def.recognize_results or "", "new_talk", 20})
        end
        label_msg:SetTextStr(html_string)
        ChatWidgetMini.AddCustomNode_(label_msg:GetRichText())

        local delta_height = label_msg:GetRichText():GetContentSize().y - label_msg:GetSize().y

        local node_height
        if delta_height > 0 then
            node_height = node:GetSize().y + delta_height
        else
            node_height = node:GetSize().y
        end

        chat_message_def.node_in_widget_mini_height = node_height
    end

    return chat_message_def.node_in_widget_mini_height
end

function ChatWidgetMini.CreateMessageInPage_(idx)
    local chat_message_def = ChatMgr.message_showing[idx]

    local node = wolf.UnitUIMgr:CreateUITemplate("chat_item_mini")

    ChatWidgetMini.SetMsgAndExpandNode_(node, chat_message_def)

    if ChatTalkerType.SYSTEM ~= chat_message_def.from_type and ChatChannelType.PUBLIC == chat_message_def.channel_type then
        node:SetImageInfo("liaotian_guojia_bg" .. chat_message_def.from_force)
        print("liaotian_guojia_bg" .. chat_message_def.from_force)
    else
        node:SetImageInfo("")
        print("liaotian_guojia_bg" .. "")
    end

    chat_message_def.node_in_widget_mini = node
    chat_message_def.node_in_widget_mini_height = node:GetSize().y

    return node
end

function ChatWidgetMini.DestroyMessageInPage_(idx)
    local chat_message_def = ChatMgr.message_showing[idx]

    chat_message_def.node_in_widget_mini:UnActive()
    chat_message_def.node_in_widget_mini = nil
end

function ChatWidgetMini.SetMsgAndExpandNode_(node, chat_message_def)
    local label_msg = wolf.UnitUIMgr:GetUINode(node, "Label_msg")
    local html_string = chat_message_def:GenerateHTMLString("new_talk", 20, false)
    if iskindof(chat_message_def, "ChatVoiceDef") then
        html_string = html_string .. Utils.GenerateHtmlStr({chat_message_def.recognize_results, "new_talk", 20})
    end
    label_msg:SetTextStr(html_string)
    ChatWidgetMini.AddCustomNode_(label_msg:GetRichText())

    local content_size = label_msg:GetRichText():GetContentSize()
    local label_size = label_msg:GetSize()

    UIHelper.HintLableSize(label_msg)
    ChatWidgetMini.AddCustomNode_(label_msg:GetRichText())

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

function ChatWidgetMini.ClearMessages(releaseNode)
    ChatWidgetMini.effi_page_messages:Clear()
end

function ChatWidgetMini.AddCustomNode_(rich_text)
    local custom_element_count = rich_text:GetCustomElementCount()
    local custom_element = nil
    local custom_element_data = nil
    for i = 0, custom_element_count - 1 do
        custom_element = rich_text:GetCustomElementAt(i)
        custom_element_data = custom_element:GetData()
    
        if CustomTag.SENDER == custom_element_data.Tag or CustomTag.SENDER_SYSTEM == custom_element_data.Tag then
            custom_element:SetNode(ChatWidgetMini.CreateSenderNode_(custom_element_data))
        elseif CustomTag.PLAYER == custom_element_data.Tag then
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
        elseif CustomTag.VOICE == custom_element_data.Tag then
            custom_element:SetNode(ChatWidgetMini.CreateVoiceNode_(custom_element_data))
        end
    end

    if custom_element_count > 0 then
        rich_text:Format()
    end
end

function ChatWidgetMini.UpdateUnreadMessageHint()
    if ChatMgr.unread_message_count > 0 then
        ChatWidgetMini.panel_new_message_hint:Show()
        ChatWidgetMini.label_new_message_hint:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("chat_new_message_1") .. ChatMgr.unread_message_count .. wolf.TranslateMgr:GetInstance():GetText("chat_new_message_2"))
    else
        ChatWidgetMini.panel_new_message_hint:Hide()
    end
end

function ChatWidgetMini.UpdateVoiceNodeState(voice_id)
    local chat_voice_def = ChatMgr.voice_map[voice_id]
    if nil == chat_voice_def then return end
    if nil == chat_voice_def.node_in_widget_mini then return end

    local rich_text = wolf.UnitUIMgr:GetUINode(chat_voice_def.node_in_widget_mini, "Label_msg"):GetRichText()
    local custom_element_count = rich_text:GetCustomElementCount()
    local custom_element = nil
    local custom_element_data = nil
    for i = 0, custom_element_count - 1 do
        custom_element = rich_text:GetCustomElementAt(i)
        custom_element_data = custom_element:GetData()
    
        if CustomTag.VOICE == custom_element_data.Tag then
            local bubble = custom_element:GetNode()

            local image_hint = wolf.UnitUIMgr:GetUINode(bubble, "Panel_info/Image_hint")
            image_hint:SetVisible(not chat_voice_def.played)

            break
        end
    end
end

function ChatWidgetMini.CreateSenderNode_(sender_element_data)
    local string = ""
    
    if CustomTag.SENDER == sender_element_data.Tag then
        local official_str = ""
        local official_template = "new_common"
        if ChatChannelType.TEAM ~= tonumber(sender_element_data["channel"]) then
            if wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_1") == sender_element_data["official"]
            then
                official_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), sender_element_data["official"])
                official_template = "new_zhanli"
            elseif  wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_2") == sender_element_data["official"] or
                    wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_3") == sender_element_data["official"]
            then
                official_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), sender_element_data["official"])
                official_template = "new_ts1"
            end
        end

        local counsellor_str = ""
        if ChatChannelType.TEAM ~= tonumber(sender_element_data["channel"]) then
            if "true" == sender_element_data["isCounsellor"] and NationMgr.IsCounsellorEnable() then
                counsellor_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), wolf.TranslateMgr:GetInstance():GetText("chat_counsellor"))
            end
        end

        local force_str = ""
        local force_template = "new_common"
        if ChatChannelType.PUBLIC == tonumber(sender_element_data["channel"]) then
            force_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), wolf.TranslateMgr:GetInstance():GetText(Utils.GetAreaName(tonumber(sender_element_data["force"]))))
            force_template = "new_" .. Utils.GetAreaType(sender_element_data["force"])
        end

        local team_str = ""
        if ChatChannelType.TEAM == tonumber(sender_element_data["channel"]) then
            team_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), wolf.TranslateMgr:GetInstance():GetText("chat_team"))
        end

        local player_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chat_name"), sender_element_data["Content"])
        local button = ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr(
            {team_str, "new_ts2", 20},
            {force_str, force_template, 20},
            {official_str, official_template, 20},
            {counsellor_str, "new_zhanli", 20},
            {player_str, "new_common", 20}
        ))
        button:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            ChatMgr.ShowPlayerPopup(tonumber(sender_element_data["id"]), sender_element_data["Content"], button)
        end)
        return button

    elseif CustomTag.SENDER_SYSTEM == sender_element_data.Tag then
        return ChatMgr.CreateRichTextLinkNode(Utils.GenerateHtmlStr({"chat_system_notice_2", "new_talk_system", 20}))
    end

    return nil
end

function ChatWidgetMini.CreateVoiceNode_(sender_element_data)
    local chat_voice_def = ChatMgr.voice_map[sender_element_data["Content"]]
    if nil == chat_voice_def then return nil end

    local bubble = wolf.UnitUIMgr:CreateUITemplate("chat_voice_bubble_other")
    ChatWidgetMini.InitVoiceBubble_(bubble, chat_voice_def, 200)

    return bubble
end

function ChatWidgetMini.InitVoiceBubble_(bubble, chat_voice_def, max_width)
    local bubble_width = math.ceil(chat_voice_def.voice_length / 1000) * 30 + 20
    if max_width and bubble_width > max_width then
        bubble_width = max_width
    end

    local btn_bubble = wolf.UnitUIMgr:GetUINode(bubble, "btn_bubble")
    local panel_info = wolf.UnitUIMgr:GetUINode(bubble, "Panel_info")
    UIHelper.SetUISize(btn_bubble, bubble_width, nil)
    UIHelper.SetUISize(bubble, panel_info:GetSize().x + bubble_width, nil)

    panel_info:SetLocalPos(cc.p(bubble_width, panel_info:GetLocalPos().y))

    local label_voice_length = wolf.UnitUIMgr:GetUINode(panel_info, "Label_voice_length")
    label_voice_length:SetTextStr(math.ceil(chat_voice_def.voice_length / 1000) .. "''")

    btn_bubble:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ChatVoice.PlayRecord(chat_voice_def, true)
    end)

    local image_hint = wolf.UnitUIMgr:GetUINode(panel_info, "Image_hint")
    image_hint:SetVisible(not chat_voice_def.played)
end


