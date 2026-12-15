local DynastyRewardView =  class("DynastyRewardView", require "src.app.common.view.UIDialogNew")

function DynastyRewardView:ctor(ui,owner)
    self.ui = ui

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowRewardItem(event)
    end)

    -- local btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    -- local btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    -- UIHelper.SetBoxLRBtnActive(btn_left, btn_right, self.box, 257)
    self.super.ctor(self, DialogType.tishi)
    self.owner = owner
    owner.reward_view = self
end

--[[
    data+dynastyRewardList+1+getRewardTag [0]
     |                 | +star [1]
     |                 | +section [1]
     |                 | +rewardList+1+num [100]
     |                 |              +tag [0]
     |                 |              +type [2]
     |                 |              +name [铜币]
     |                 |              +itemId [0]
     |                 +2+getRewardTag [0]
     |                 | +star [2]
     |                 | +section [1]
     |                 | +rewardList+1+num [200]
     |                 |              +tag [0]
     |                 |              +type [2]
     |                 |              +name [铜币]
     |                 |              +itemId [0]
     +star [2]
     +section [1]  
]]

function DynastyRewardView:Start( datas )
    self.super.Start(self, self.ui, "nation_dynasty_reward_list", nil, nil, nil)
    self:UpdateUI(datas)
end

function DynastyRewardView:Over( )
    self.super.Over(self)
    self.owner.reward_view = nil
    self.owner = nil
end

function DynastyRewardView:OnHideOver( )
    self.super.OnHideOver(self)
    self.ui:Hide()
end

function DynastyRewardView:UpdateUI( datas )
    self.datas = datas
    local section = datas.section
    local star    = datas.star

    self.box:SetItemNum(#datas.dynastyRewardList)
    local label_level = wolf.UnitUIMgr:GetUINode(self.ui, "label_level")
    label_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_reward_list_level"),Utils.GetNumTexts( section ),tostring(star)))
end

function DynastyRewardView:ShowRewardItem( evt )
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    local data = self.datas.dynastyRewardList[index]
    local section = data.section
    local star = data.star
    local can_reward = data.getRewardTag == 0
    local received = data.getRewardTag == 1
    local rewards = data.rewardList

    local label_level = wolf.UnitUIMgr:GetUINode(ui, "label_level")
    label_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("suits_deco_select_info_3"),Utils.GetNumTexts( section )))

    local label_star = wolf.UnitUIMgr:GetUINode(ui, "label_star")
    label_star:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_reward_list_value2"),star))

    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")

    for i=1,2 do
        local item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        if i > #data.rewardList then
            item:Hide()
        else
            local rwd = data.rewardList[i]
            local rwd_info = UIicon.SacrificeRwdData(rwd)
            rwd_info.usename = false
            UIicon.SetItem(item, rwd_info)
            item:Show()
        end
    end

    local state = false
    local panel_receved = wolf.UnitUIMgr:GetUINode(ui, "panel_receved")
    local btn_reward = wolf.UnitUIMgr:GetUINode(ui, "btn_reward")
    UIbtn.MakeBtn(btn_reward, "activity_share_btn_got", function ( ... )
        if not can_reward then
            return
        end
        DynastyMgr.RequestReward( section, star)
    end)

    if not can_reward and not received then
        btn_reward:Show()
        panel_receved:Hide()
    elseif not received then
        btn_reward:Show()
        state = true
        panel_receved:Hide()
    else
        btn_reward:Hide()
        panel_receved:Show()
    end
    wolf.UnitUIMgr:GetUINode(btn_reward, "btn"):SetUIState(state)  
end

function DynastyRewardView:Select( idx )
    local result = false
    if self.select_idx == idx then
        self.select_idx = -1
    else
        self.select_idx = idx
        if self.img_yes then
            self.img_yes:Hide()
        end
        result = true
    end
    self.img_yes = nil
    return result
end

return DynastyRewardView