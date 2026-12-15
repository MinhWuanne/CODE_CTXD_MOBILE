local UpgradeView = class("UpgradeView")

function UpgradeView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/upgrade.layout")
    wolf.UnitUIMgr:GetInstance():ToTop(self.layout)
    --
    UpgradeMgr.SetLevelUpState(false)
    FunctionNewMgr.SetLevelUpState(false)
    --
    self.ui             = wolf.UnitUIMgr:GetUINode(self.layout, "layout_upgrade/panel")
    self.btn_close      = wolf.UnitUIMgr:GetUINode(self.layout, "screen/btn")
    self.lbl_lv         = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_lv")
    self.lbl_close_tip  = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_close_tip")

    local function Close()
        PageMgr.CloseView()
        --PageMgr.CloseStackView("UpgradeView")
        -- 检查引导
        GuideMgr.CheckGuideCondition()
        -- 检查活动广告
        if PlayerData.player_lv == 5 then
            UIActiveMgr.CheckShow()
        end
    end
    self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
    self.btn_close:Hide()
    self.lbl_close_tip:Hide()

    self.layout:UseDeleteEvent()
    self.layout:AddEventLua(Evt.Evt_Core_Entity_Delete,function ()
        self.layout = nil
    end)
end

function UpgradeView:Start(playerData, rewardList, futureList, callback)
    --
    self.callback = callback
    --
    self:ShowView(playerData, rewardList, futureList)
    self.ui:PlayShow()
end

function UpgradeView:Over()
    if self.layout then
        local function HideOver()
            if self.callback then
                self.callback()
            end
            wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
            FunctionNewMgr.CheckFunctionNew()
            UpgradeMgr.SetLevelUpState(true)
            --
            EventMgr.Dispatch(Evt.Evt_UpgradeView_Over, PlayerData.player_lv)
            self.layout = nil
        end
        self.ui:AddEventLua(Evt.Evt_Core_UI_Hide_Over, HideOver)
        self.ui:PlayHide()
    end
end

function UpgradeView:ShowView(playerData, rewardList, futureList)
    self.lbl_lv:SetTextStr(playerData.curLv)

    --功能item
    local opened_item = {}
    local next_opened_item = {}

    for i = 1, #rewardList do
        local item = wolf.UnitUIMgr:GetUINode(self.ui, "upgrade_item/upgrade_item_" .. i)
        local data = rewardList[i]
        wolf.UnitUIMgr:GetUINode(item, "icon/icon"):SetImageInfo(data.pic)
        wolf.UnitUIMgr:GetUINode(item, "icon/icon"):UIActive()
        wolf.UnitUIMgr:GetUINode(item, "icon/label"):SetTextStr(data.name or "")
        wolf.UnitUIMgr:GetUINode(item, "desc"):SetTextStr(data.desc or "")
        wolf.UnitUIMgr:GetUINode(item, "desc"):SetTextTemplate("new_common")
        wolf.UnitUIMgr:GetUINode(item, "open_info"):SetIndex(0)
        table.insert(opened_item, item)
    end

    for i = 1, #futureList do
        local item = wolf.UnitUIMgr:GetUINode(self.ui, "upgrade_item/upgrade_item_" .. (i + #rewardList))
        local data = futureList[i]
        wolf.UnitUIMgr:GetUINode(item, "icon/icon"):SetImageInfo(data.pic)
        wolf.UnitUIMgr:GetUINode(item, "icon/icon"):UIForbid()
        wolf.UnitUIMgr:GetUINode(item, "icon/label"):SetTextStr(data.name)
        wolf.UnitUIMgr:GetUINode(item, "desc"):SetTextStr(data.desc)
        wolf.UnitUIMgr:GetUINode(item, "desc"):SetTextTemplate("new_common2")
        wolf.UnitUIMgr:GetUINode(item, "open_info"):SetIndex(1)
        -- wolf.UnitUIMgr:GetUINode(item, "open_info/lock"):SetTextStr(data.needLv .. wolf.TranslateMgr:GetInstance():GetText("upgrade_info_2"))
        wolf.UnitUIMgr:GetUINode(item, "open_info/lock"):SetTextStr(string.format(Utils.GetString("upgrade_info_2"), data.needLv))
        table.insert(next_opened_item, item)
    end

    local allItems = self:TableUnion(opened_item, next_opened_item)
    
    if 0 ~= #allItems then
        UIReward.LayoutRewardItem(wolf.UnitUIMgr:GetUINode(self.ui, "upgrade_item"), allItems, 20, nil)
    end


    local function ClosePress()
        self.btn_close:Show()
        self.lbl_close_tip:Show()
        local guide = GuideMgr.gsearch:GetCurGuide(GuideMgr.curpid)
        if guide ~= nil and guide.page == "UpgradeView" then
            GuideMgr.CheckShow()
        end
    end

    local function UpgradeEffectEnd()
        local allItem = allItems
        if 0 ~= #allItem then
            for i = 1, #allItem do
                local function Callback()
                    if i <= #rewardList then
                        local eff = wolf.UnitUIMgr:GetUINode(allItem[i], "effect")
                        UIHelper.RunImageDB(eff)
                    end
                end
                DoAction.RunAction(allItem[i], DoActionConfig.UpgradeItemShow, nil, {Callback, ClosePress})
            end
        else
            ClosePress()
        end
    end
    DoAction.RunAction(self.ui, DoActionConfig.TeamUpgrade, nil, {UpgradeEffectEnd})
    AudioMgr.PlaySound(AudioMgr.UISound.TeamUpgrade)
end

function UpgradeView:TableUnion(tab1, tab2)
    local tab = {}
    for i, v in ipairs(tab1) do
        table.insert(tab, v)
    end
    for i, v in ipairs(tab2) do
        table.insert(tab, v)
    end
    return tab
end

function UpgradeView:GetScreenBtn()
    return self.btn_close
end

return UpgradeView
