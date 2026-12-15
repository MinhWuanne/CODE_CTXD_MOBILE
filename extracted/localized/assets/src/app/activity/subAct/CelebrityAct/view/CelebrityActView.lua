local CelebrityActView = class("CelebrityActView")

function CelebrityActView:ctor( owner )
	self.owner = owner
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/celebrity_activity.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_celebrity")
    self.rule = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_rule")
    local btn_help = wolf.UnitUIMgr:GetUINode(self.ui, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRule()
    end)
    self.timers = {}
end

function CelebrityActView:Over( )
    self:ClearTimers()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function CelebrityActView:Refresh( datas )
	local time          = datas.leftTime
	local rewards       = datas.rewardList
    local horse         = datas.horse
    local book          = datas.book
    local wine          = datas.wine
    local addrInfo      = datas.mingshiSeller
    local reputation    = datas.myReputation
    local max_reputation= datas.rewardList[#datas.rewardList].cost
    local statue        = datas.escortTroops

    ActivityMgr.SetTime(time)
    local label_pro = wolf.UnitUIMgr:GetUINode(self.ui, "label_pro")
    label_pro:SetTextStr(reputation)
    self:UpdateRewardsPro(datas)
    self:UpdateStatue({horse,book,wine})
    self:UpdateAddr(addrInfo)
end

function CelebrityActView:UpdateRewardsPro( datas )
    local list = datas.rewardList
    local panel_pro = wolf.UnitUIMgr:GetUINode(self.ui, "panel_pro")
    local max = 0
    for i=1,4 do
        local data = list[i]
        local reward = data.rewards
        local cost = data.cost
        local item = wolf.UnitUIMgr:GetUINode(panel_pro, "item"..i)
        local _item = nil
        local isBox = data.isBox

        local function btn_func(  )
            if data.isHas then
                
            elseif cost <= datas.myReputation then
                self.owner:TryToGetRewards(data.id)
            elseif isBox then
                local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("activity_celebrity_reward_hornor_tip"),cost)
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(reward, RewardsState.unavailable, "mission_reward_chest", texts, DialogSign.none))
            end
        end

        if not isBox then
            wolf.UnitUIMgr:GetUINode(item, "box"):Hide()
            item = wolf.UnitUIMgr:GetUINode(item, "item")
            _item = wolf.UnitUIMgr:GetUINode(item, "/item")
            local _data = UIicon.CelebrityItemData(reward[1])
            _data.num = reward[1].num
            _data.tip = true
            local func = nil
            if cost <= datas.myReputation and not data.isHas then
                
                _data.tip = false
                func = btn_func
            end

            UIicon.SetItem(_item,_data,func)
            -- item:Hide()
        else
            wolf.UnitUIMgr:GetUINode(item, "item"):Hide()
            item = wolf.UnitUIMgr:GetUINode(item, "box")
            _item = wolf.UnitUIMgr:GetUINode(item, "/item")
            max = data.cost
        end
        item:Show()
        local btn = wolf.UnitUIMgr:GetUINode(item, "btn")
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,btn_func)
        btn:Show()
        if not isBox and (cost > datas.myReputation or data.isHas) then
            btn:Hide()
        end
        
        local label = wolf.UnitUIMgr:GetUINode(item, "label")
        self:HideEffect(item)
        if data.isHas then
            label:SetTextStr("activity_turn_recharge_reward_status_1")
            label:SetTextTemplate("new_ts2")
        elseif cost <= datas.myReputation then
            label:SetTextStr("activity_turn_recharge_reward_status_2")
            label:SetTextTemplate("new_common")
            self:ShowEffect(item,isBox)
        else
            local text = string.format(wolf.TranslateMgr:GetInstance():GetText("activity_celebrity_honor_tip"),cost)
            label:SetTextStr(text)
            label:SetTextTemplate("new_ts4")
        end
    end

    local pro  = wolf.UnitUIMgr:GetUINode(panel_pro, "panel_pro_bar/pro")
    pro:SetMaxNum(max)
    pro:SetCurNum(datas.myReputation,true)
end

function CelebrityActView:ShowEffect( panel,isBox )
    local effect = wolf.UnitUIMgr:GetUINode(panel, "effect")
    effect:Show()
end

function CelebrityActView:HideEffect( panel )
    local effect = wolf.UnitUIMgr:GetUINode(panel, "effect")
    effect:Hide()
end

function CelebrityActView:UpdateAddr( datas )
    local panel_hero = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero")
    if not datas then
        panel_hero:Hide()
        return
    end
    panel_hero:Show()
    local area_id = datas.areaId
    local img_icon = wolf.UnitUIMgr:GetUINode(panel_hero, "img_icon")
    UIicon.SetIcon(img_icon, datas.loveItem.type, datas.loveItem.pic)
    local name = datas.loveItem.name
    local tip = Utils.CombinationRichText("activity_celebrity_addr_title",{temp = "new_ts1",size = 24},
        Utils.CombinationRichText(name,{temp = "new_common",size = 24})
        )
    local rich_title = wolf.UnitUIMgr:GetUINode(panel_hero, "rich_title")
    rich_title:SetTextStr(tip)
    local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
    local heroInfo = HeroConfig.GetHeroDataByID(datas.heroId)
	Utils.SetHeroFrameAction(img_hero, heroInfo.pic)

    local rich_addr = wolf.UnitUIMgr:GetUINode(panel_hero, "rich_addr")
    

    local btn = wolf.UnitUIMgr:GetUINode(panel_hero, "btn")
    if area_id and not datas.hasEnd and not datas.leftTime then
        local area_name = WCityMgr.GetCityName(area_id)
        tip = Utils.CombinationRichText("activity_celebrity_addr_tip",{temp = "new_ts1",size = 24},
            Utils.CombinationRichText(datas.heroName,{temp = "new_ts1",size = 24}),
            Utils.CombinationRichText(datas.areaName,{temp = "new_ts2",size = 24})
            )
        rich_addr:SetTextStr(tip)
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                if datas.areaId then
                    WorldMgr.JumpToCity(area_id)
                else
                    
                end
            end)
        btn:Show()
    elseif datas.hasEnd then
        tip =  Utils.CombinationRichText("activity_celebrity_end_tip",{temp = "new_common",size = 24})
        rich_addr:SetTextStr(tip)
        btn:Hide()
    else
        tip = Utils.CombinationRichText("activity_celebrity_addr_tip",{temp = "new_ts1",size = 24},
            Utils.CombinationRichText(datas.heroName,{temp = "new_ts1",size = 24}),
            Utils.CombinationRichText("%02d:%02d",{temp = "new_ts4",size = 24})
            )
        local idx = #self.timers + 1
        self.timers[idx] = Utils.SetTextTimerUI( rich_addr,datas.leftTime,function ( ... )
                    if self.timers[idx] then
                        self.timers[idx]:TimerOver()
                    end
                    self.timers[idx] = nil
                    self.owner:LoadViewDatas()
                end,{},tip)
        btn:Hide()
    end

end

function CelebrityActView:ClearTimers(  )
    for i=1,#self.timers do
        local timer = self.timers[i]
        if timer then
            timer:TimerOver()
        end
    end
    self.timers = {}
end

function CelebrityActView:UpdateStatue( datas )
    local panel_statue = wolf.UnitUIMgr:GetUINode(self.ui, "panel_statue")
    local count = #datas
    local item = nil
    local keys = {"myHorse","myBook","myWine"}
    self:ClearTimers()
    for i=1,3 do
        item = wolf.UnitUIMgr:GetUINode(panel_statue, "item"..i)
        if i > count then
            item:Hide()
        else
            local data = datas[i]
            local key = keys[i]
            local rich_have = wolf.UnitUIMgr:GetUINode(item, "rich_have")
            local have_tip = Utils.CombinationRichText("activity_celebrity_statue_title",{temp = "new_common2",size = 24},
                    Utils.CombinationRichText(data[key].num,{temp = "new_common",size = 24})
                )
            rich_have:SetTextStr(have_tip)
            local rich_addr = wolf.UnitUIMgr:GetUINode(item, "rich_addr")
            if data.leftTime then
                local addr_tip = Utils.CombinationRichText("activity_celebrity_statue_tip",{temp = "new_common2",size = 24},
                    Utils.CombinationRichText("%02d:%02d",{temp = "new_ts4",size = 24})
                )
                self.timers[i] = Utils.SetTextTimerUI( rich_addr,data.leftTime,function ( ... )
                    self.timers[i]:TimerOver()
                    self.timers[i] = nil
                end,{},addr_tip,true)

            elseif data.areaName and data.leftNum ~= 0 then
                local addr_tip = Utils.CombinationRichText("activity_celebrity_statue_tip",{temp = "new_common2",size = 24},
                    Utils.CombinationRichText(data.areaName,{temp = "new_ts2",size = 24})
                )
                rich_addr:SetTextStr(addr_tip)
            else
                local addr_tip = Utils.CombinationRichText("activity_celebrity_statue_tip",{temp = "new_common2",size = 24},
                    Utils.CombinationRichText("activity_celebrity_statue_none_tip",{temp = "new_ts4",size = 24})
                )
                rich_addr:SetTextStr(addr_tip)
            end
            local _item = wolf.UnitUIMgr:GetUINode(item, "item")
            UIicon.SetItem(_item,UIicon.CelebrityItemData(data[key]))
            local btn = wolf.UnitUIMgr:GetUINode(item, "btn")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                if data.areaId then
                    WorldMgr.JumpToCity(data.areaId)
                else

                end
            end)
        end
    end
end

function CelebrityActView:ShowRule( )
    PageMgr.OpenView("src.app.activity.subAct.CelebrityAct.view.CelebrityActRule",nil,Common.Pack(self.rule))
end

function CelebrityActView:AddButtonEvent( button,data,click_func,tip_fuc )
   --UIInfoTip.ShowItemTip(UIInfoTip.ItemData2TipData(data, button))
   local time_start = nil
   local jump_time = 0.4
   local is_need_check = true
   local is_release = false
   -- local function StartTime(  )
   --      Utils.DebugLog("Activity","StartTime")
   --      time_start = os.clock()
   --      is_release = false
   -- end
   local count = 2

   if tip_fuc then
    count = 1
   end

   local function CheckTime( )
    Utils.DebugLog("Activity","CheckTime")
        if not is_need_check then
            return
        end
        if tip_fuc then
            tip_fuc()
        else
            UIInfoTip.ShowItemTip(UIInfoTip.ItemData2TipData(data, button))
        end
        is_need_check = false
   end
   
   local function ReleaseTouch(  )
        Utils.DebugLog("Activity","ReleaseTouch")
        count = count - 1
        if count > 0 then
            return
        end
        Utils.DebugLog("Activity","do")
        if not is_need_check then
            Utils.DebugLog("Activity","1")
            UIInfoTip.HideItemTip()
            is_need_check = true
        else
            Utils.DebugLog("Activity","2")
            click_func()
        end
        is_release = true
        count = 2
        if tip_fuc then
            count = 1
        end
   end

    -- button:AddEventLua(Evt.Evt_Core_UI_PushButton_Press,StartTime)
    button:AddEventLua(Evt.Evt_Core_UI_PushButton_Hold,CheckTime)
    button:AddEventLua(Evt.Evt_Core_UI_PushButton_Release,ReleaseTouch)
end

return CelebrityActView