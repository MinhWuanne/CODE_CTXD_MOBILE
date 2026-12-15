ChatPublicTrumpet = ChatPublicTrumpet or {}

local VIP_CONDITION = 1
local LV_CONDITION = 30

local _ui = nil

function ChatPublicTrumpet.CreateUI()
    _ui = wolf.UnitUIMgr:CreateUITemplate("chat_public_trumpet")
    display.getRootTop():AddChild(_ui)

    _ui.panel = wolf.UnitUIMgr:GetUINode(_ui, "Panel_public_trumpet")
    _ui.panel.input = wolf.UnitUIMgr:GetUINode(_ui.panel, "Panel_input/EditBox_input")
    _ui.panel.btnSend = wolf.UnitUIMgr:GetUINode(_ui.panel, "Btn_send")
    _ui.panel.lblCondition = wolf.UnitUIMgr:GetUINode(_ui.panel, "Panel_condition/Label_condition")
    _ui.panel.btnClose = wolf.UnitUIMgr:GetUINode(_ui.panel, "Btn_close")
    _ui.panel:Hide()

    UIbtn.MakeBtn(_ui.panel.btnSend, "chat_send", ChatPublicTrumpet.Send_)
    _ui.panel.btnClose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChatPublicTrumpet.Over)
end

function ChatPublicTrumpet.DisposeUI()
    _ui:LeaveParent()
    _ui:UnActive()
    _ui = nil
end

function ChatPublicTrumpet.Start()
    _ui.panel.input:SetText("")

    if WNTaskMgr.GetNTaskState() and PlayerData.player_vip >= VIP_CONDITION and PlayerData.player_lv >= LV_CONDITION then
        UIbtn.ActiveBtn(_ui.panel.btnSend)
    else
        UIbtn.ForbidBtn(_ui.panel.btnSend)
    end

    _ui.panel.lblCondition:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("chat_public_trumpet_tip"), LV_CONDITION, VIP_CONDITION))

    _ui.panel:PlayShow()
end

function ChatPublicTrumpet.Over()
    _ui.panel.input:CloseKeyboard()
    _ui.panel:PlayHide()
end

function ChatPublicTrumpet.Send_()
    
    local content = _ui.panel.input:GetText()
    if "" ~= content then

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips1")
        end

        ChatMgr.SendTextContent(content, ChatChannelType.PUBLIC)
        MessageInfo.ShowMsgError("chat_send_ok")
        ChatPublicTrumpet.Over()
    end
end