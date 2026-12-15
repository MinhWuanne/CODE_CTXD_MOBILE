local UIDialogPlayRewards = class("UIDialogPlayRewards", require "src.app.common.view.UIDialogNew")

function UIDialogPlayRewards:ctor()
    self.super.ctor(self, DialogType.huode)

    UpgradeMgr.SetLevelUpState(false)

    self.isPlaying = false
end

function UIDialogPlayRewards:Start(rewards, footIcon, closeCallback,treasureAnm,chariotAnm, overCallback)
    -- print("UIDialogPlayRewards:Start")
    -- print(rewards)
    self.overCallback = overCallback
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_dialog_play_rewards.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_play_rewards/Panel_play_rewards")
    self.bg = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_play_rewards/Image_halo")
    self.Btn_show_effects = wolf.UnitUIMgr:GetUINode(self.root, "Btn_show_effects")
    self.Btn_show_effects:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowTreasureEffects()
    end)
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

    for i=1,#rewards do
        local reward = rewards[i]
        if reward.type == SanItemType.TYPE_SUIT then
            local item = {}
            item.type = "deco"
            item.id  = reward.id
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


function UIDialogPlayRewards:Over()
    if self.isPlaying then
        self:_StopAnim()
    end
    self.super.Over(self)
end

function UIDialogPlayRewards:OnOverShowed()
end

function UIDialogPlayRewards:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
    if self.overCallback then
        self.overCallback()
    end

    UpgradeMgr.SetLevelUpState(true)
end

function UIDialogPlayRewards:ShowOver()
    UpgradeMgr.ToTopView()
    self.super.ShowOver(self)
    GuideMgr.CheckShow()
end

function UIDialogPlayRewards:_StartAnim(rewardNum)
    --物品显示的间隔时间
    self.delayTime = 0.2
    local function PlayBeforeBox(callback)
        if callback then callback() end
    end

    local function PlayBox(callback)
        -- self.timerPlayRewardItem = wolf.TimerMgr:GetInstance():CreateTimer(function()
        --     self:_PlayOneRewards()
        -- end, self.delayTime, false)
        local boxRewards = wolf.UnitUIMgr:GetUINode(self.root, "img_rewards/Box_rewards")
        -- local item = boxRewards:GetItemControl(0)
        -- local pos = item:GetWorldPos()
        -- pos.x = pos.x + item:GetSize().x * item:GetWorldScale().x / 2 - self.img_effects:GetSize().x * self.img_effects:GetWorldScale().x / 2
        -- pos.y = pos.y + item:GetSize().y * item:GetWorldScale().y / 2 - self.img_effects:GetSize().y * self.img_effects:GetWorldScale().y / 2
        -- self.img_effects:SetWorldPos(pos)
        -- UIHelper.RunImageAction(self.img_effects,function ( ... )
        --     self:_PlayOneRewards()
        -- end)
        -- self.items[1] = true
        -- item:Show()
        boxRewards:LockScroll()
        self:_PlayOneRewards()
    end

    local function PlayAfterBox(callback)
    end

    PlayBeforeBox(PlayBox(PlayAfterBox(function()
        self.isPlaying = false
    end)))

    self.isPlaying = true
end

function UIDialogPlayRewards:_StopAnim()
    self.img_effects:Hide()
    local boxRewards = wolf.UnitUIMgr:GetUINode(self.root, "img_rewards/Box_rewards")
    local num = boxRewards:GetItemNum()
    for i=1,num do
        self.items[i] = true
    end
    boxRewards:SetItemNum(num)
    if self.timerPlayRewardItem then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlayRewardItem)
        self.timerPlayRewardItem = nil
    end

    self.isPlaying = false
end

function UIDialogPlayRewards:_PlayOneRewards()
    self.img_effects:Hide()
    local boxRewards = wolf.UnitUIMgr:GetUINode(self.root, "img_rewards/Box_rewards")
    local num = boxRewards:GetItemNum()
    -- print("_PlayOneRewards  "..num..","..#self.items)
    if #self.items >= num then
        -- print("UnlockScroll")
        -- wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlayRewardItem)
        -- self.timerPlayRewardItem = nil
        boxRewards:UnlockScroll()
        self:DoAfterAction()
        return false
    end
    local idx = #self.items + 1

    local function ShowItemEffects( )
        self.items[idx] = true
        local item = boxRewards:GetItemControl(idx - 1)
        if idx > 5 then
            boxRewards:SetCurScroll(boxRewards:GetCurScroll() + item:GetSize().x + 35, true)
        end
        local pos = item:GetWorldPos()
        pos.x = pos.x + item:GetSize().x * item:GetWorldScale().x / 2 - self.img_effects:GetSize().x * self.img_effects:GetWorldScale().x / 2
        pos.y = pos.y + item:GetSize().y * item:GetWorldScale().y / 2 - self.img_effects:GetSize().y * self.img_effects:GetWorldScale().y / 2
        self.img_effects:SetWorldPos(pos)
        UIHelper.RunImageAction(self.img_effects)
        local delay = wolf.DoDelayTime:Create(self.delayTime)
        local calfuc = wolf.DoCallFunc:Create(function (  )
            self:_PlayOneRewards()
        end)
        item:Show()
        local actions = {delay,calfuc}
        local action = wolf.DoSequence:Create(unpack(actions))
        self.root:RunAction(action)
    end

    local id = self.effects_items[idx]
    if id then
        self:ShowEffects(idx,ShowItemEffects)
    else
        ShowItemEffects()
    end
    
    return true
end

--获取确认以电脑的按钮
function UIDialogPlayRewards:GetConfirmBtn()
    return self.super.GetConfirmBtn(self)
end

--获取确认以电脑的按钮
function UIDialogPlayRewards:GetScreenBtn()
    return self._screen_btn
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
    elseif type == "deco" then
        PageMgr.OpenView("src.app.obtain_treasure.ObtainDecoView", Common.Pack(id,cb))
    end
end

return UIDialogPlayRewards