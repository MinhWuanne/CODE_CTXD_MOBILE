local UIDialogCheckRewards = class("UIDialogCheckRewards", require "src.app.common.view.UIDialogNew")

function UIDialogCheckRewards:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_dialog_check_rewards.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_check_rewards/root")

    self.btn_txt = {"san_slg_ui_btn_lingqu"}

    -- self.super.ctor(self, DialogType.huode)
end

local function _IsItemChip(type)
    local chip_type = {
                        SanItemType.TYPE_CHIP,
                        SanItemType.TYPE_CHIP_CHARIOT,
                        SanItemType.TYPE_TREASURE_CHIP,
                        SanItemType.TYPE_EQUIPMENT_MATERIAL,
                        SanItemType.TYPE_CHIP_HEROSTAR,
                        SanItemType.TYPE_DECO_CHIP,
                    }
    if table.indexof(chip_type, type) == false then
        return 0
    else
        return 1
    end
end

function UIDialogCheckRewards:Start(rewards, state, title, intro, footIcon, claimFunc,state_visible)
    AudioMgr.PlaySound(AudioMgr.UISound.NewTask)

    if RewardsState.unavailable == state then
        self.super.ctor(self, DialogType.tishi)
    else
        self.super.ctor(self, DialogType.huode)
    end
    
    if not intro then
        if ConstantConfig.isDebug then
            MessageInfo.ShowMsgError("掉落奖励描述配置为空！该字段不能为空！")
        end
        intro = " "
    end

    if not string.find(intro, "<FONT") then
        intro = Utils.GenerateHtmlStr({intro, "new_common", 24})
    end
    local lblIntro = wolf.UnitUIMgr:GetUINode(self.root, "rich_intro")
    lblIntro:SetTextStr(intro)

    for _, itemData in pairs(rewards) do
        itemData.id  = itemData.id or itemData.itemId
        itemData.mode = 0
        itemData.star = itemData.star or 0
        itemData.quality = itemData.quality or 1
        itemData.point = false
        itemData.usename = true
        itemData.tip = true
        itemData.btn = false
        itemData.sign = _IsItemChip(itemData.type)
        itemData.level = itemData.level or -1
        itemData.need = itemData.need or -1
        itemData.num = itemData.num or -1
    end

    local boxRewards = wolf.UnitUIMgr:GetUINode(self.root, "box")
    local function SetRewardItem(event)
        local item = event:GetData_object()
        local index = item:GetIndex()
        local ui = item:GetUIControl()

        UIicon.SetItem(ui, rewards[index + 1])
    end
    boxRewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, SetRewardItem)
    boxRewards:SetItemNum(#rewards)

    self:SetPlayShow(RewardsState.available == state)
    local con_state = wolf.UnitUIMgr:GetUINode(self.root, "con_state")
    con_state:SetIndex(state)
    if RewardsState.available == state then
        local btnClaim = con_state:GetCurControl()
        UIbtn.MakeBtn(btnClaim, "san_slg_ui_btn_lingqu", function()
            if claimFunc and "function" == type(claimFunc) then
                claimFunc()
            end
            PageMgr.CloseView()
        end)
    elseif RewardsState.unavailable == state then
        -- local btnClaim = con_state:GetCurControl()
        -- UIbtn.MakeBtn(btnClaim, "tech_show_tech_close", function()
        --     PageMgr.CloseView()
        -- end)
    end

    if type(state_visible) ~= nil and state_visible == false then
        con_state:Hide()
    end

    self.super.Start(self, self.root, title or "check_chest_title", true, nil, true)
end

function UIDialogCheckRewards:Over()
    self.super.Over(self)
end

function UIDialogCheckRewards:OnOverHided()
    self.super.OnOverHided(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

return UIDialogCheckRewards