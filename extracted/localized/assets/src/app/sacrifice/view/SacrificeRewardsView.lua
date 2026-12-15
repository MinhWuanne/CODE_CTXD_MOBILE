
local SacrificeRewardsView = class("SacrificeRewardsView")

function SacrificeRewardsView:ctor( ui )
    self.panel_reward = ui
    self.panel_reward:Show()
    self.items = {}
    self.names = {}
    local panel_item = nil
    local label_name = nil
    for i=1,5 do
        panel_item = wolf.UnitUIMgr:GetUINode(self.panel_reward , "sacrifice_reward_item"..i)
        -- item = wolf.UnitUIMgr:GetUINode(panal_item, "panal_item")
        self.items[#self.items + 1] = panel_item
        label_name = wolf.UnitUIMgr:GetUINode(self.panel_reward , "name_"..i)
        self.names[#self.names + 1] = label_name
    end
    -- local can_close = false
    -- local btn_close = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_close")
    -- btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    --     Utils.Delay(function ( ... )
    --         if not can_close then
    --             PageMgr.CloseView()
    --         end
    --         can_close = true
    --     end,0.5)
    -- end)
    local panel_super = wolf.UnitUIMgr:GetUINode(self.panel_reward, "panel_lucky/panel_super")

    local anc = panel_super:GetAnchorPoint()

    if anc.x ~= 0.5 then
        panel_super:SetAnchorPoint(cc.p(0.5,0.5))
        panel_super:SetLocalPos(cc.p(panel_super:GetLocalPos().x + panel_super:GetSize().x / 2, panel_super:GetLocalPos().y + panel_super:GetSize().y / 2))

        local img_wing1 = wolf.UnitUIMgr:GetUINode(panel_super, "img_wing1")
        img_wing1:SetLocalPos(cc.p(img_wing1:GetLocalPos().x - panel_super:GetSize().x / 2, img_wing1:GetLocalPos().y - panel_super:GetSize().y / 2))

        local img_wing2 = wolf.UnitUIMgr:GetUINode(panel_super, "img_wing2")
        img_wing2:SetLocalPos(cc.p(img_wing2:GetLocalPos().x - panel_super:GetSize().x / 2, img_wing2:GetLocalPos().y - panel_super:GetSize().y / 2))

        local img_center = wolf.UnitUIMgr:GetUINode(panel_super, "img_center")
        img_center:SetLocalPos(cc.p(img_center:GetLocalPos().x - panel_super:GetSize().x / 2, img_center:GetLocalPos().y - panel_super:GetSize().y / 2)) 
    end

    self.lucky_effects = wolf.UnitUIMgr:GetUINode(self.panel_reward, "panel_lucky/img_effects")
    self.lucky_effects:Hide()
end

function SacrificeRewardsView:Start( datas , btn_func, left_times , cost_func )
    self.img_effects = wolf.UnitUIMgr:GetUINode(self.panel_reward , "img_effects")
    self.img_effects:Hide()
    self.times = left_times
    self.btn_func = btn_func
    self.cost_func = cost_func
    self.Btn_show_effects = wolf.UnitUIMgr:GetUINode(self.panel_reward, "Btn_show_effects")
    self.Btn_show_effects:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowEffects()
    end)

    self:ShowRewards(datas)
    UpgradeMgr.ToTopView()
    --
    GuideMgr.CheckShow()
end

function SacrificeRewardsView:OnShowOver()
    UpgradeMgr.ToTopView()
    --
    GuideMgr.CheckShow()
end

function SacrificeRewardsView:Over(  )
    print("SacrificeRewardsView:Over")
    if SacrificeMgr.view then
        SacrificeMgr.view:ChangeCostTip()
    end
    self:OnHideOver()
end

function SacrificeRewardsView:Intent(  )
    self:SetBtnVisible(true)
end

function SacrificeRewardsView:OnHideOver(  )
    self.panel_reward:Hide()
    if self.calFunc then
        Utils.Delay(self.calFunc,0.3)
    end
end

function SacrificeRewardsView:SetCalFunc( calFunc )
    self.calFunc = calFunc
end

function SacrificeRewardsView:ShowRewards( datas )
    
    local item = nil
    local label = nil
    local data = nil
    local imag = nil
    local imageName = nil
    local count = math.min(#datas,#self.items)
    local dis = #datas - count
    local level_lucky = datas.level_lucky
    local confirmFuc = function ( ... )
        PageMgr.CloseView()
        --
        GuideMgr.CheckShow()
    end
    self.count = count
    self.treasures = {}
    self.idx_effect = 1
    local hero_datas = nil
    local lv = PlayerData.player_lv
    self.effects_items = {}
    for idx=1,count do
        data = datas[idx]
        item = self.items[idx]
        local reward = UIicon.ItemDataWithTips(data)

        if data.heroInfo then
            reward.pic = data.heroInfo.pic
            if not hero_datas then
                hero_datas = Config.GetDataWithId("hero", "champ_id")
            end
            reward.quality = tonumber(hero_datas[tostring(data.heroInfo.champId)].aptitude)
        end

        if reward.type == SanItemType.TYPE_TREASURE and reward.quality > 3 and (reward.id < 2027 or reward.id > 2031) then
            if (lv > 1 and lv <= 100 and reward.quality > 4) or (lv > 1  and reward.quality > 5) or lv <= 450 then
                local item = {}
                item.type = "treasures"
                item.id  = reward.id
                self.effects_items[#self.effects_items + 1] = item
                reward.tip = false
                reward.usename = false
            end
        elseif reward.type == SanItemType.TYPE_HERO then
            local item = {}
            item.type = "hero"
            item.id  = reward.champId
            self.effects_items[#self.effects_items + 1] = item
        elseif reward.type == SanItemType.TYPE_CHARIOT and reward.quality > 4 then
            if lv > 1 and reward.quality > 4 then
                local item = {}
                item.type = "chariot"
                item.id  = reward.id
                self.effects_items[idx] = item
                reward.tip = false
                reward.usename = false
            end
        end

        UIicon.SetItem(item, reward)
        local name = self.names[idx]
        name:SetTextStr(reward.name)
        name:SetTextTemplate("new_" .. Utils.GetQuality(reward.quality).."2")
        --
        local on_btn = UIicon.GetNodeUserInBtnTop(item, false)
        local top_node = on_btn:GetChildByName("TOPNODE")
        if not top_node then
            top_node = wolf.UnitUIMgr:CreateUITemplate("ui_richtext")
            on_btn:AddChild(top_node)
            top_node:SetLocalPos(cc.p(90, 105))
            -- top_node:GetRichText():SetHorAligment(0)
            top_node:SetNodeName("TOPNODE")
        end
        -- 是否急需
        if data.isMust then
            top_node:SetTextStr(Utils.GenerateHtmlStr({"store_mystery_urgent_tip", "new_chengchi_caozuo2", 24}))
        else
            top_node:SetTextStr(Utils.GenerateHtmlStr({"", "new_chengchi_caozuo2", 24}))
        end
    end

    Utils.DebugLog("Sacrifice","WILLCHAGESS")
    Utils.DebugLog("Sacrifice",#self.treasures)
    if #self.effects_items > 0 then
        Utils.DebugLog("Sacrifice","Have!!!!!!!!!!!")
        self.Btn_show_effects:Show()
    else
        self.Btn_show_effects:Hide()
    end

    local btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
    if dis > 0 then
        confirmFuc = function (  )
            local temp = {}
            for i=1,dis do
                temp[i] = datas[ #self.items + i]
            end
            datas = nil
            self:ShowRewards(temp)
        end
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
    end

    self:SetBtnVisible(false)
    if #self.treasures < 1 then
        self:SetBtnVisible(true)
    end

    self:LayoutRewardItems(count,level_lucky)

    local panal = self.panel_reward

    local btn_left = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_left")
    btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,confirmFuc)
    local label = wolf.UnitUIMgr:GetUINode(btn_left , "label")
    label:SetTextStr(btnStr)

    local img_bg = nil
    local vip_level = ValueModify.GetValue(ValueModify.type.player_vip)

    local times = math.min(5,self.times) 
    if vip_level > 5 and times > 1 then
        img_bg = wolf.UnitUIMgr:GetUINode(panal,"img_diamond_mid_bg")
        self:SetCostUI(img_bg)
        img_bg = wolf.UnitUIMgr:GetUINode(panal,"img_diamond_right_bg")
        self:SetCostUI(img_bg,5)
        local btn_mid = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_mid")
        btn_mid:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            self:SetCalFunc(function ( ... )
                self.btn_func(1,true)
                -- SacrificeMgr.TryToPray(1,true)
            end)
            PageMgr.CloseView()
        end)
        label = wolf.UnitUIMgr:GetUINode(btn_mid , "label")
        label:SetTextStr("sacrifice_pray_again")

        local btn_right = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_right")
        btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            self:SetCalFunc(function ( ... )
                self.btn_func(times,true)
                -- SacrificeMgr.TryToPray(times,true)
            end)
            PageMgr.CloseView()
        end)

        local btn_str = string.format(wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_five_again"),Utils.GetNumTexts( times ))

        label = wolf.UnitUIMgr:GetUINode(btn_right , "label")
        label:SetTextStr(btn_str)
    else
        img_bg = wolf.UnitUIMgr:GetUINode(panal,"img_diamond_right_bg")
        self:SetCostUI(img_bg)
        local btn_right = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_right")
        btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            self:SetCalFunc(function ( ... )
                self.btn_func(1,true)
                -- SacrificeMgr.TryToPray(1,true)
            end)
            PageMgr.CloseView()
        end)
        label = wolf.UnitUIMgr:GetUINode(btn_right , "label")
        label:SetTextStr("sacrifice_pray_again")
    end
    
    self:ShowLucky(level_lucky)
end

function SacrificeRewardsView:SetCostUI( img_bg,times )
    -- img_bg:SetLocalAlpha(0)
    -- Utils.Delay(function ( ... )
    --     img_bg:RunAction(wolf.DoFadeIn:Create(0.3))
    -- end,0.9)
    times = times or 1
    local cost,freeNum = self.cost_func(nil,times) --SacrificeMgr.GetCostByIdx(nil,times)
    local label = nil
    local img_diamond = wolf.UnitUIMgr:GetUINode(img_bg,"img_diamond")
    Utils.DebugLog("Sacrifice","costs")
    Utils.DebugLog("Sacrifice",cost)
    if cost == 0 then
        label = wolf.UnitUIMgr:GetUINode(img_bg,"label_free")
        label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1").."  "..tostring(freeNum))
        label:Show()
        img_diamond:Hide()
    else
        label = wolf.UnitUIMgr:GetUINode(img_bg,"img_diamond/label_value")
        label:SetTextStr(tostring(cost))
        img_diamond:Show()

        if cost > ValueModify.GetValue(ValueModify.type.diamond) then
            label:SetTextColor(cc.c4b(255, 10, 10, 255))
        else
            label:SetTextColor(cc.c4b(255, 255, 255, 255))
        end

        label = wolf.UnitUIMgr:GetUINode(img_bg,"label_free")
        label:Hide()
    end

    if false then
        img_bg:Hide()
    else
        img_bg:Show()
    end
end

function SacrificeRewardsView:LayoutRewardItems( count,level_lucky )
    self.count = count
    local panal = self.panel_reward
    local item = self.items[1]
    local img_effects = nil
    local availableWidth = panal:GetSize().x
    local itemSize = item:GetSize()
    local interval = itemSize.x / 2
    local totalWidth = itemSize.x * count + interval * (count - 1)
    local posX = availableWidth / 2 - totalWidth / 2
    local pos = item:GetLocalPos()
    local label_name = nil
    for idx=1,#self.items do
        item = self.items[idx]
        label_name = self.names[idx]
        img_effects = wolf.UnitUIMgr:GetUINode(self.panel_reward,"img_item_effects"..idx)
        if idx <= count then
            posX = posX
            item:SetLocalPos(cc.p(posX,pos.y))
            item:Show()
            img_effects:Show()
            img_effects:SetLocalPos(cc.p(posX + itemSize.x / 2 - img_effects:GetSize().x / 2,pos.y + itemSize.y / 2 - img_effects:GetSize().y / 2))
            label_name:SetLocalPos(cc.p(posX + itemSize.x / 2 - label_name:GetSize().x / 2,label_name:GetLocalPos().y))
            label_name:Show()
            posX = posX + itemSize.x + interval
            if level_lucky == 4 then
                item:Hide()
                label_name:Hide()
                img_effects:Hide()
            end
        else
            item:Hide()
            img_effects:Hide()
            label_name:Hide()
        end
    end

end

local LUCKYLEVEL = {NONE = 1,SAMLL = 2,GREAT = 3,SUPPER = 4}

function SacrificeRewardsView:ShowLucky( level_lucky )
    
    local panel_lucky = wolf.UnitUIMgr:GetUINode(self.panel_reward, "panel_lucky")
    if not level_lucky or level_lucky == LUCKYLEVEL.NONE then
        panel_lucky:Hide()
        return
    end
    local text_lucky = nil
    local lucky_img_name = nil
    local label = wolf.UnitUIMgr:GetUINode(panel_lucky, "label")
    -- local size = 171
    local visible = false
    local panel_super = wolf.UnitUIMgr:GetUINode(panel_lucky, "panel_super")
    panel_super:SetLocalScale(cc.p(1.0,1.0))
    local offset = 0.15
    local text = ""
    if level_lucky == LUCKYLEVEL.SAMLL then
        text_lucky = "jisi_wenzi_xiaoxin"
        -- size = 121
        text = "san_slg_lucky_small"
    elseif level_lucky == LUCKYLEVEL.GREAT then
        text_lucky = "jisi_wenzi_daxin" 
        offset = 0.25
        text = "san_slg_lucky_big"
    elseif level_lucky == LUCKYLEVEL.SUPPER then
        text_lucky = "jisi_wenzi_chaoxin3"
        visible = true
        offset = 0
        text = "san_slg_lucky_supper"
    end
    label:SetTextStr(text)
    label:Show()
    panel_lucky:SetLocalPos(cc.p(427, 320))
    local img_lucky = wolf.UnitUIMgr:GetUINode(panel_lucky, "img_lucky")
    img_lucky:SetImageInfo(text_lucky)
    img_lucky:SetAnchorPoint(cc.p(0.5,0.5))
    img_lucky:SetLocalPos(cc.p(140 + img_lucky:GetSize().x * (0.5 - offset), 0 + img_lucky:GetSize().y * (0.5 - offset)))
    img_lucky:SetLocalScale(cc.p(1.0,1.0))
    img_lucky:Show()
    panel_lucky:Show()
    panel_super:Hide()
    label:SetLocalPos(cc.p(img_lucky:GetLocalPos().x - label:GetSize().x / 2 - 5,img_lucky:GetLocalPos().y - img_lucky:GetSize().y * 0.25 ))
    if not visible then
        return
    end
    label:Hide()
    panel_lucky:SetLocalPos(cc.p(427,143))
    img_lucky:Hide()
    local img_wing1 = wolf.UnitUIMgr:GetUINode(panel_super, "img_wing1")
    local img_wing2 = wolf.UnitUIMgr:GetUINode(panel_super, "img_wing2")
    local label = wolf.UnitUIMgr:GetUINode(panel_super, "img_center/label")
    local anc = img_wing1:GetAnchorPoint()

    if anc.y ~= 0.5 then
        img_wing1:SetAnchorPoint(cc.p(1,0.5))
        img_wing1:SetLocalPos(cc.p(img_wing1:GetLocalPos().x + img_wing1:GetSize().x,img_wing1:GetLocalPos().y + img_wing1:GetSize().y / 2))

        label:SetAnchorPoint(cc.p(0.5,0.5))
        label:SetLocalPos(cc.p(label:GetLocalPos().x + label:GetSize().x / 2,label:GetLocalPos().y + label:GetSize().y / 2))

        img_wing2:SetAnchorPoint(cc.p(0,0.5))
        img_wing2:SetLocalPos(cc.p(img_wing2:GetLocalPos().x,img_wing2:GetLocalPos().y + img_wing2:GetSize().y / 2))
    end

    img_wing1:SetLocalRotate(-120)
    img_wing2:SetLocalRotate(120)
    
    local function ScaleDown( )
        local actions = {}
        local scale = wolf.DoScaleTo:Create(0.1, 0.8)
        local easeScaleAction = wolf.DoEaseInOut:Create(scale, 1)
        actions[#actions + 1] = easeScaleAction
        local scale = wolf.DoScaleTo:Create(0.05, 1)
        local easeScaleAction = wolf.DoEaseInOut:Create(scale, 1)
        actions[#actions + 1] = easeScaleAction
        -- local calFunc = wolf.DoCallFunc:Create(function ( ... )
        --     self:ShowItems()
        -- end)
        -- actions[#actions + 1] = calFunc
        local action = wolf.DoSequence:Create(unpack(actions))
        panel_super:RunAction(action)

        local actions = {}
        local scale = wolf.DoScaleTo:Create(0.1, 0.8)
        local easeScaleAction = wolf.DoEaseInOut:Create(scale, 1)
        actions[#actions + 1] = easeScaleAction
        local scale = wolf.DoScaleTo:Create(0.05, 1)
        local easeScaleAction = wolf.DoEaseInOut:Create(scale, 1)
        actions[#actions + 1] = easeScaleAction
        local action = wolf.DoSequence:Create(unpack(actions))
        label:RunAction(scale)

        MainUI.MoveTo(panel_lucky,cc.p(427,320),0.1,function ( ... )
            self:SetBtnVisible(true)
        end) 
    end
    
    label:SetLocalScale(cc.p(1.3,1.3))
    panel_super:SetLocalScale(cc.p(1.5,1.5))
    local function ShowWing(  )
        local actions = {}
        local rotate = wolf.DoRotateTo:Create(0.2, 20)
        local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
        actions[#actions + 1] = easeRotateAction
        local rotate = wolf.DoRotateTo:Create(0.1, 0)
        local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
        actions[#actions + 1] = easeRotateAction
        local action = wolf.DoSequence:Create(unpack(actions))
        img_wing1:RunAction(action)

        local actions = {}
        local rotate = wolf.DoRotateTo:Create(0.2, -20)
        local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
        actions[#actions + 1] = easeRotateAction
        local rotate = wolf.DoRotateTo:Create(0.1, 0)
        local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
        actions[#actions + 1] = easeRotateAction
        local action = wolf.DoSequence:Create(unpack(actions))
        img_wing2:RunAction(action)

        Utils.Delay(ScaleDown,0.6)
    end
    UIHelper.RunImageDB(self.lucky_effects)
    Utils.Delay(ShowWing,0)
    panel_super:Show()
    -- img_lucky:Show()
    self:SetBtnVisible(false)
end

function SacrificeRewardsView:ShowItems( )
    for idx=1,self.count do
        local item = self.items[idx]
        item:Show()
        local label_name = self.names[idx]
        label_name:Show()
        local img_effects = wolf.UnitUIMgr:GetUINode(self.panel_reward,"img_item_effects"..idx)
        img_effects:Show()
    end
end

--特殊物品
function SacrificeRewardsView:ShowEffects(  )
    if self.idx_effect > #self.effects_items then
        self.Btn_show_effects:Hide()
        return
    end

    local item = self.effects_items[self.idx_effect]
    local id = item.id
    local type = item.type
    if type == "treasures" then
        PageMgr.OpenView("src.app.obtain_treasure.ObtainTreasureView", Common.Pack(id,cb))
    elseif type == "hero" then
        PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(id,cb))
    elseif type == "chariot" then
        PageMgr.OpenView("src.app.obtain_chairot.ObtainChairotView", Common.Pack(id,cb))
    end

    self.idx_effect = self.idx_effect + 1
end


function SacrificeRewardsView:SetBtnVisible( visible )
    local btn_left = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_left")
    local btn_mid = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_mid")
    local btn_right = wolf.UnitUIMgr:GetUINode(self.panel_reward , "btn_right")
    local img_diamond_right_bg = wolf.UnitUIMgr:GetUINode(self.panel_reward,"img_diamond_right_bg")
    local img_diamond_mid_bg = wolf.UnitUIMgr:GetUINode(self.panel_reward,"img_diamond_mid_bg")
    local vip_level = ValueModify.GetValue(ValueModify.type.player_vip)
    local times = math.min(5,self.times)

    if visible then
        btn_left:Show()
        btn_right:Show()
        img_diamond_right_bg:Show()

        if vip_level > 5 and times > 1 then
            btn_mid:Show()
            img_diamond_mid_bg:Show()
        end
        self:ShowItems()
    else
        btn_left:Hide()
        btn_mid:Hide()
        btn_right:Hide()
        img_diamond_right_bg:Hide()
        img_diamond_mid_bg:Hide()
    end
end


return SacrificeRewardsView
