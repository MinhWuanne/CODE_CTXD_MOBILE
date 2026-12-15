local ArenaCelebrateTips = class("ArenaCelebrateTips")

function ArenaCelebrateTips:ctor()
    self.isRunning = false
    self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_arenaCelebrate_tips")
    self.rich_tishi = wolf.UnitUIMgr:GetUINode(self.ui, "rich_tishi")
    self.ui:Hide()
end

function ArenaCelebrateTips:Start(data, isMine)
    self.isRunning = true
    if isMine then
        if data.otherRewards[1] then
            self.rich_tishi:SetTextStr(string.format(Utils.GetString("arenaCelebrate_player_info"), data.toastName1, data.num, data.popularValue, data.otherRewards[1].name, data.otherRewards[1].num))
        else
            self.rich_tishi:SetTextStr(string.format(Utils.GetString("arenaCelebrate_player_info_1"), data.toastName1, data.num, data.popularValue))
        end
    else
        self.rich_tishi:SetTextStr(string.format(Utils.GetString("arenaCelebrate_player_info_other"), data.toastName, data.num, data.popularValue))
    end
    local function OnShowOver()
        self.ui:Hide()
        self.isRunning = false
    end
    self.ui:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
    self.ui:PlayShow()
end

function ArenaCelebrateTips:Over()
    self.ui:UnActive()
    self.ui = nil
end

function ArenaCelebrateTips:IsRunning()
    return self.isRunning
end

function ArenaCelebrateTips:SetParent(parent)
    parent:AddChild(self.ui)
end

function ArenaCelebrateTips:SetPos(pos)
    self.ui:SetLocalPos(pos)
end

return ArenaCelebrateTips