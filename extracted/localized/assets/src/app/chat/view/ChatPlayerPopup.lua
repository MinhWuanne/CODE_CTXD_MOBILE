local ChatPlayerPopup = class("ChatPlayerPopup")

function ChatPlayerPopup:Init()
    self.ui = wolf.UnitUIMgr:CreateUITemplate("chat_player_popup")
    self.ui:SetLocalScale(wolf.SystemData:GetScaleMin())
    self.ui:NotReleaseByParent()

    self.btnCopy = wolf.UnitUIMgr:GetUINode(self.ui, "btn_copy")
    self.btnMail = wolf.UnitUIMgr:GetUINode(self.ui, "btn_mail")
    self.btnPlayerViewer = wolf.UnitUIMgr:GetUINode(self.ui, "btn_view_formation")
    self.btnShield = wolf.UnitUIMgr:GetUINode(self.ui, "btn_shield")

    self.btnCopy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        
    end)

    self.btnMail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenView("src.app.mail.view.MailWriteView", Common.Pack(self.playerName))
    end)

    self.btnPlayerViewer:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        -- if self.serverId then
        if PlayerHeroInfoType.CROSS_ARENA == self.chatType then
            UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.CROSS_ARENA, self.uniqueId, self.serverId)
        elseif PlayerHeroInfoType.SECRET_ARENA == self.chatType then
            UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.SECRET_ARENA, self.uniqueId, self.serverId)
        else
            UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, self.playerId)
        end
    end)

    self.btnShield:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local playerName = self.playerName
        ChatMgr.ShieldPlayer(self.playerId, function()
            MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("chat_shield_success"), playerName))
        end)
    end)
end

function ChatPlayerPopup:Free()
    self.ui:LeaveParent()
    self.ui:UnActive()
    self.ui = nil
end

function ChatPlayerPopup:Start(playerId, playerName, node, msg, serverId, uniqueId, type)
    self.serverId = serverId
    self.uniqueId = uniqueId
    self.playerId = playerId
    self.playerName = playerName
    self.chatType = type
    self.msg = msg

    self.btnCopy:Hide()
    self.btnMail:Hide()
    self.btnPlayerViewer:Hide()
    self.btnShield:Hide()

    local btns = {}

    if nil ~= self.msg then
        table.insert(btns, self.btnCopy)
    end
    if 0 ~= playerId and PlayerData.id ~= playerId then
        table.insert(btns, self.btnMail)
    end
    table.insert(btns, self.btnPlayerViewer)
    if 0 ~= playerId and PlayerData.id ~= playerId then
        table.insert(btns, self.btnShield)
    end

    local btn
    for i, btn in ipairs(btns) do
        btn:SetLocalPos(cc.p(125 * (i - 1), 3))
        btn:Show()
    end

    display.getRootTop():AddChild(self.ui)

    local uiSize = cc.p(125 * #btns + 5, self.ui:GetSize().y)
    UIHelper.SetUISize(self.ui, uiSize.x)

    local pos = node:GetWorldPos()
    pos.x = pos.x + node:GetSize().x / 2 - uiSize.x / 2
    pos.y = pos.y + node:GetSize().y + 5

    if pos.x < 2 then
        pos.x = 2
    elseif pos.x + uiSize.x > wolf.SystemData:GetScreenW() - 2 then
        pos.x = wolf.SystemData:GetScreenW() - 2 - uiSize.x
    end

    if pos.y < 2 then
        pos.y = 2
    elseif pos.y + uiSize.y > wolf.SystemData:GetScreenH() - 2 then
        pos.y = wolf.SystemData:GetScreenH() - 2 - uiSize.y
    end

    self.ui:SetWorldPos(pos)

    TouchEffect.AddTouchFunc(Touch.release, "ChatPlayerPopup", function() self:Over() end)
end

function ChatPlayerPopup:Over()
    TouchEffect.RemoveTouchFunc(Touch.release, "ChatPlayerPopup")

    self.ui:LeaveParent()
    
--    self.playerId = nil
--    self.playerName = nil
--    self.msg = nil
end

return ChatPlayerPopup