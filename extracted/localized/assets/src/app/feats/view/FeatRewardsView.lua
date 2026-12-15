
local FeatRewardsView = class("FeatRewardsView",require("src.app.common.view.UIDialogNew"))

function FeatRewardsView:ctor( panel_reward )
    UpgradeMgr.SetLevelUpState(false)
    self.root = panel_reward
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "box_rewards")
    self.super.ctor(self,DialogType.huode)
end

function FeatRewardsView:Start(datas, footIcon, closeCallback,treasureAnm,chariotAnm)
    local rewards = datas.rewards
    self.Btn_show_effects = wolf.UnitUIMgr:GetUINode(self.root, "Btn_show_effects")
    self.Btn_show_effects:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowTreasureEffects()
    end)

    if type(treasureAnm) == "nil" then
        treasureAnm = true
    end

    self.Btn_show_effects:Hide()
    if type(treasureAnm) == "nil" then
        treasureAnm = true
    end

    if type(chariotAnm) == "nil" then
        chariotAnm = true
    end

    self.effects_items = {}
    self.items = {}
    self.img_effects = wolf.UnitUIMgr:GetUINode(self.root, "img_rewards/img_effects")
    self.img_effects:Hide()
    for _, itemData in pairs(rewards) do
        itemData.point = false
        itemData.usename = true
        itemData.tip = true
        itemData.btn = false
    end

    local boxRewards = wolf.UnitUIMgr:GetUINode(self.root, "img_rewards/Box_rewards")
    local function SetRewardItem(event)
        local item = event:GetData_object()
        local index = item:GetIndex()
        local ui = item:GetUIControl()
        UIicon.SetItem(ui, rewards[index + 1])
        if self.items[index + 1] then
            ui:Show()
        else
            ui:Hide()
        end
    end
    
    if treasureAnm then
        self.idx_treasure = 1
        local lv = PlayerData.player_lv
        lv = 1
        for i=1,#rewards do
            local reward = rewards[i]
            
            if reward.type == SanItemType.TYPE_TREASURE and reward.quality > 3 and (reward.id < 2027 or reward.id > 2031) then
                if (lv > 45 and lv <= 55 and reward.quality > 4) or (lv > 55  and reward.quality > 5) or lv <= 45 then
                    local item = {}
                    item.type = "treasures"
                    item.id  = reward.id
                    self.effects_items[i] = item
                    reward.tip = false
                    reward.usename = false
                end
            end
        end        
    end

    for i=1,#rewards do
        local reward = rewards[i]
        if reward.type == SanItemType.TYPE_HERO then
            local item = {}
            item.type = "hero"
            item.id  = reward.champId
            self.effects_items[i] = item
        end
    end

    if chariotAnm then
        local lv = PlayerData.player_lv
        for i=1,#rewards do
            local reward = rewards[i]
            if reward.type == SanItemType.TYPE_CHARIOT and reward.quality > 3 then
                if lv > 1 and reward.quality > 4 then
                    local item = {}
                    item.type = "chariot"
                    item.id  = reward.id
                    self.effects_items[i] = item
                    reward.tip = false
                    reward.usename = false
                end
            end
        end        
    end

    boxRewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, SetRewardItem)
    boxRewards:SetItemNum(#rewards)
    -- print("self.heros")
    -- print(self.heros)
    -- UIbtn.MakeBtnLarge(BtnOK, 2, "san_slg_common_ok", )

    self.super.Start(self, self.root, "sacrifice_reward_tip_title", false, nil, true, nil,closeCallback)
    -- self.super.Start(self, self.root, false, true, closeCallback, true, false, self.bg)
    -- if #self.treasures < 1 then
    --     -- self:SetBtn("san_slg_common_ok",function()
    --     --     PageMgr.CloseView()
    --     --     GuideMgr.CheckShow()
    --     --     --显示奖励页面
    --     --     UIReward.ShowGetResourceEffect(rewards)
    --     --     AudioMgr.PlaySound(AudioMgr.UISound.Award)
    --     -- end)
    -- end
    
    AudioMgr.PlaySound(AudioMgr.UISound.Award)

    -- self:_StartAnim(#rewards)

    -- if #self.treasures > 0 then
    --     self.Btn_show_effects:Show()
    -- else
    --     self.Btn_show_effects:Hide()
    -- end

    self:SetActionStep(function (  )
        self:_StopAnim()
    end, function (  )
        self:_StartAnim()
    end)
end


function FeatRewardsView:Over()
    if self.isPlaying then
        self:_StopAnim()
    end
    self.super.Over(self)
end

function FeatRewardsView:OnOverShowed()
end

function FeatRewardsView:OnHideOver()
    self.super.OnHideOver(self)
    UpgradeMgr.SetLevelUpState(true)
end

function FeatRewardsView:ShowOver()
    self.super.ShowOver(self)
    GuideMgr.CheckShow()
end

function FeatRewardsView:_StartAnim(rewardNum)
    local function PlayBeforeBox(callback)
        if callback then callback() end
    end
    self.delayTime = 0.25
    local function PlayBox(callback)

        local function ShowItemEffects( ... )
            self.timerPlayRewardItem = wolf.TimerMgr:GetInstance():CreateTimer(function()
                self:_PlayOneRewards()
            end, self.delayTime, false)
            local item = self.box:GetItemControl(0)
            local pos = item:GetWorldPos()
            pos.x = pos.x + item:GetSize().x * item:GetWorldScale().x / 2 - self.img_effects:GetSize().x * self.img_effects:GetWorldScale().x / 2
            pos.y = pos.y + item:GetSize().y * item:GetWorldScale().y / 2 - self.img_effects:GetSize().y * self.img_effects:GetWorldScale().y / 2
            self.img_effects:SetWorldPos(pos)
            UIHelper.RunImageAction(self.img_effects)
            self.items[1] = true
            item:Show()
            self.box:LockScroll()
        end
        local id = self.effects_items[idx]
        if id then
            self:ShowEffects(idx,ShowItemEffects)
        else
            ShowItemEffects()
        end
    end

    local function PlayAfterBox(callback)
    end

    PlayBeforeBox(PlayBox(PlayAfterBox(function()
        self.isPlaying = false
    end)))

    self.isPlaying = true
end

function FeatRewardsView:_StopAnim()
    self.img_effects:Hide()
    local num = self.box:GetItemNum()
    for i=1,num do
        self.items[i] = true
    end
    self.box:SetItemNum(num)
    if self.timerPlayRewardItem then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlayRewardItem)
        self.timerPlayRewardItem = nil
    end

    self.isPlaying = false
end

function FeatRewardsView:_PlayOneRewards()
    self.img_effects:Hide()
    local num = self.box:GetItemNum()
    -- print("_PlayOneRewards  "..num..","..#self.items)
    if #self.items >= num then
        -- print("UnlockScroll")
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlayRewardItem)
        self.timerPlayRewardItem = nil
        self.box:UnlockScroll()
        self:DoAfterAction()
        return false
    end
    local idx = #self.items + 1
    self.items[idx] = true
    local item = self.box:GetItemControl(idx - 1)
    if idx > 5 then
        self.box:SetCurScroll(self.box:GetCurScroll() + 200, true)
    end
    local pos = item:GetWorldPos()
    pos.x = pos.x + item:GetSize().x * item:GetWorldScale().x / 2 - self.img_effects:GetSize().x * self.img_effects:GetWorldScale().x / 2
    pos.y = pos.y + item:GetSize().y * item:GetWorldScale().y / 2 - self.img_effects:GetSize().y * self.img_effects:GetWorldScale().y / 2
    self.img_effects:SetWorldPos(pos)
    UIHelper.RunImageAction(self.img_effects)
    item:Show()
    return true
end

--获取确认以电脑的按钮
function FeatRewardsView:GetConfirmBtn()
    return self.super.GetConfirmBtn(self)
end

function UIDialogPlayRewards:ShowEffects( idx,cb )
    local item = self.effects_items[idx]
    local id = item.id
    local type = item.type
    self.Btn_show_effects:Hide()
    if type == "treasures" then
        PageMgr.OpenView("src.app.obtain_treasure.ObtainTreasureView", Common.Pack(id,cb))
    elseif type == "hero" then
        PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(id,cb))
    elseif type == "chariot" then
        PageMgr.OpenView("src.app.obtain_chairot.ObtainChairotView", Common.Pack(id,cb))
    end
end


return FeatRewardsView
