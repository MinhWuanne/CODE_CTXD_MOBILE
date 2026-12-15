local ArenaCelebrateDetailView = class("ArenaCelebrateDetailView")

function ArenaCelebrateDetailView:ctor(ui)
    self.ui = ArenaCelebrateMgr.ui_detail

    self.requestID = nil
    self.uniqueId = nil
    self.celebrateInfo = nil
    self.rankList = {}
    self.ruleCnt = 3
    self.pre_buzz = 0
    self.toastEnd = true

    self.btn_rank     = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rank")
    self.btn_reward   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_reward")
    self.btn_shop     = wolf.UnitUIMgr:GetUINode(self.ui, "btn_shop")
    self.panel_heros  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_heros")
    self.lbl_buzz     = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_buzz")
    self.lbl_rank     = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_rank")
    self.panel_mine   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_mine")
    self.panel_other  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_other")
    self.panel_wunv   = wolf.UnitUIMgr:GetUINode(self.ui, "wunv")
    self.btn_rule     = wolf.UnitUIMgr:GetUINode(self.ui,"btn_rule")

    self.lbl_title    = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
    --
    self.btn_one      = wolf.UnitUIMgr:GetUINode(self.panel_other,"btn_one")
    self.btn_more     = wolf.UnitUIMgr:GetUINode(self.panel_other,"btn_more")
    --
    self.btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenView("src.app.areanCelebrate.view.ArenaBuzzRank", Common.Pack(nil), Common.Pack(ArenaCelebrateMgr.ui_rank))
    end)
    self.btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenView("src.app.areanCelebrate.view.ArenaBuzzReward", Common.Pack(nil), Common.Pack(ArenaCelebrateMgr.ui_reward))
    end)
    self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        -- PageMgr.CloseView()
        PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().CrossServiceArena,nil,nil,2}))
    end)
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local first, second = self:GetRule()
        PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    end)
    UIbtn.MakeBtn(self.btn_one, string.format(Utils.GetString("arenaCelebrate_detail_info_7"), Utils.GetString("san_slg_num_1")), function()
        self:ConfirmCelebrate(1)
    end)
    UIbtn.MakeBtn(self.btn_more, string.format(Utils.GetString("arenaCelebrate_detail_info_7"), Utils.GetString("san_slg_num_10")), function()
        self:ConfirmCelebrate(10)
    end)
    --
    self:UpdateWunv(false)
    for i = 0, 4 do
        wolf.UnitUIMgr:GetUINode(self.panel_heros, string.format("hero_%d/talk", i)):Hide()
    end
end

function ArenaCelebrateDetailView:Start(uniqueId, backFunc)
    local function RefreshUI(info)
        if not info then
            print("--- server error ---")
        else
            self.uniqueId = uniqueId
            self.celebrateInfo = info
            self:UpdateUI()
            --
            self:UpdateOneHero(0)
            self.ui:Show()
            --
            CrossShot.Activity(1, 9)
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Cross_Arena_Celebrate, RefreshUI, uniqueId)

    ArenaCelebrateMgr.GetBuzzRank(uniqueId, 1, 4, function(rankList)
        self:UpdateHeros(rankList)
    end)
    --
    self.celebrateTips = require("src.app.areanCelebrate.view.ArenaCelebrateTips").new()
    self.celebrateTips:SetParent(self.ui)
    self.celebrateTips:SetPos(cc.p(-563, 258))

    self.ui:Show()
    --
    AppUser.AddPush("cross@push@toast", "ArenaCelebrateDetailView", function(pushData) self:PushFunc(pushData, "TOASTWINE") end)
    AppUser.AddPush("cross@push@wineChange", "ArenaCelebrateDetailView", function(pushData) self:PushFunc(pushData, "WINECHANGE") end)
    --
    AppUser.AddUpdate("ArenaCelebrateDetailView", function() self:Update() end)
    --
    UITitle.SetTitle("ArenaCelebrateDetailView", "arenaCelebrate.layout", 0, "title_arenaCelebrate", backFunc, {"diamond","celeration","banquet"})
end

function ArenaCelebrateDetailView:Over()
    CrossShot.Clear()
    self.celebrateTips:Over()
    PageMgr.SetViewStartArags("ArenaCelebrateDetailView", Common.Pack(self.uniqueId, nil))
    --
    AppUser.RemoveUpdate("ArenaCelebrateDetailView")
    AppUser.RemovePush("cross@push@toast", "ArenaCelebrateDetailView")
    AppUser.RemovePush("cross@push@wineChange", "ArenaCelebrateDetailView")
    DoEvent.RemoveEvent(Evt.Evt_Cross_Arena_Celebrate, self.requestID)
    self.ui:Hide()
end

function ArenaCelebrateDetailView:Update()
    if not self.celebrateTips:IsRunning() and #ArenaCelebrateMgr.TOASTLIST > 0 and self.toastEnd then
        local data = table.remove(ArenaCelebrateMgr.TOASTLIST, 1)
        if data then
            local isMine = self:IsMine()
            self.celebrateTips:Start(data, isMine)
        end
    end
    --

end

function ArenaCelebrateDetailView:UpdateUI()
    self:UpdateCelebrateInfo()
    self:UpdateRewardIntroInfo()
    self:UpdateWines()
end

function ArenaCelebrateDetailView:UpdateHeros(rankList)
    self.rankList = rankList
    for i = 1, 4 do
        self:UpdateOneHero(i, rankList[i])
    end
end

function ArenaCelebrateDetailView:UpdateOneHero(idx, rankInfo)
    local panel_hero = wolf.UnitUIMgr:GetUINode(self.panel_heros, "hero_"..idx)
    local lbl_name   = wolf.UnitUIMgr:GetUINode(panel_hero, "lbl_name")
    local img_hero   = wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
    local talk       = wolf.UnitUIMgr:GetUINode(panel_hero, "talk")
    talk:Hide()
    --
    if 0 == idx then
        lbl_name:SetTextStr(self.celebrateInfo.name)
        Utils.SetHeroFrameAction(img_hero, self.celebrateInfo.heroPic)
    else
        if rankInfo then
            panel_hero:SetVisible(true)
            lbl_name:SetTextStr(rankInfo.serverId .. ' ' .. rankInfo.playerName)
            img_hero:SetImageFileInfo(string.format("Data/Art/Action/role/hero/%s.action", rankInfo.heroPic))
            img_hero:SetImageInfo("idle_5")
            if idx == 2 or idx == 4 then
                img_hero:GetImage():GetAction():SetLocalScale(cc.p(-1, 1))
            else
                img_hero:GetImage():GetAction():SetLocalScale(cc.p(1, 1))
            end
        else
            panel_hero:SetVisible(false)
        end
    end
end

function ArenaCelebrateDetailView:UpdateCelebrateInfo()
    self.lbl_title:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_1"), self.celebrateInfo.name))
    self.lbl_buzz:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_4"), self.celebrateInfo.popularValue))
    self.lbl_rank:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_5"), self.celebrateInfo.popularRank))
end

function ArenaCelebrateDetailView:UpdateRewardIntroInfo()
    self.panel_mine:SetVisible(self:IsMine())
    self.panel_other:SetVisible(not self:IsMine())
    if not self:IsMine() then
        local lbl_cost1     = wolf.UnitUIMgr:GetUINode(self.panel_other, "lbl_cost1")
        local lbl_cost2     = wolf.UnitUIMgr:GetUINode(self.panel_other, "lbl_cost2")
        local panel_rewards = wolf.UnitUIMgr:GetUINode(self.panel_other, "panel_rewards")
        --
        local wineInfo = ArenaCelebrateMgr.celebrateCtrl:GetValidWine(self.uniqueId)
        self:UpdateCosts()
        local rewardCnt = #wineInfo.dropRewards
        for i = 1, 4 do
            local child = wolf.UnitUIMgr:GetUINode(panel_rewards, "reward"..i)
            child:SetVisible(i<=rewardCnt)
            if i<=rewardCnt then
                UIicon.SetItem(child, UIicon.ActivityFestivalPropData(wineInfo.dropRewards[i]))
            end
        end
        panel_rewards:SetLocalPos(cc.p(291+(4-rewardCnt)*(72-20), -219))
    else
        local wineList = ArenaCelebrateMgr.celebrateCtrl:GetWineList(self.uniqueId)
        local idx = 3
        for i = 1, 3 do
            local rich_result = wolf.UnitUIMgr:GetUINode(self.panel_mine, "rich_result"..i)
            local wineInfo = wineList[idx]
            if 1 ~= i then
                rich_result:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_3"), "new_"..Utils.GetQuality(wineInfo.quality), wineInfo.name, "yanhuibi", wineInfo.rewards[1].num, wineInfo.addPopularValue))
            else
                rich_result:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_8"), wineInfo.addPopularValue))
            end
            idx = idx - 1
        end
    end
end

function ArenaCelebrateDetailView:UpdateCosts()
    local lbl_cost1 = wolf.UnitUIMgr:GetUINode(self.panel_other, "lbl_cost1")
    local lbl_cost2 = wolf.UnitUIMgr:GetUINode(self.panel_other, "lbl_cost2")
    lbl_cost1:SetTextStr(self.celebrateInfo.costItem.num)
    lbl_cost2:SetTextStr(self.celebrateInfo.costItem.num*10)
    if self.celebrateInfo.costItem.num > self.celebrateInfo.chapterNum then
        lbl_cost1:SetTextTemplate("new_red")
    else
        lbl_cost1:SetTextTemplate("new_common")
    end
    if self.celebrateInfo.costItem.num*10 > self.celebrateInfo.chapterNum then
        lbl_cost2:SetTextTemplate("new_red")
    else
        lbl_cost2:SetTextTemplate("new_common")
    end
end

function ArenaCelebrateDetailView:UpdateWines()
    local wineList = ArenaCelebrateMgr.celebrateCtrl:GetWineList(self.uniqueId)
    local _, bestIdx = ArenaCelebrateMgr.celebrateCtrl:GetValidWine(self.uniqueId)
    local idx = 3
    for i = 1, 3 do
        local wine = wolf.UnitUIMgr:GetUINode(self.panel_mine, "wine_"..i)
        if not self:IsMine() then
            wine = wolf.UnitUIMgr:GetUINode(self.panel_other, "wine/wine_"..i)
        end
        local lbl_cnt  = wolf.UnitUIMgr:GetUINode(wine, "lbl_cnt")
        local lbl_name = wolf.UnitUIMgr:GetUINode(wine, "lbl_name")
        local img_cup  = wolf.UnitUIMgr:GetUINode(wine, "img_cup")
        local img_hw   = wolf.UnitUIMgr:GetUINode(wine, "hw")
        local btn_buy  = wolf.UnitUIMgr:GetUINode(wine, "btn_buy")
        --
        btn_buy:SetVisible(i~=1 and self:IsMine())
        --
        local wineInfo = wineList[idx]
        lbl_name:SetTextStr(wineInfo.name)
        if 1 == i then
            lbl_cnt:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_9"), Utils.GetString("arenaCelebrate_detail_info_10")))
        else
            lbl_cnt:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_9"), wineInfo.num))
        end
        lbl_cnt:SetTextTemplate("new_"..Utils.GetQuality(wineInfo.quality))
        img_cup:SetImageInfo(wineInfo.pic)
        img_hw:SetVisible(idx == bestIdx)
        UIbtn.MakeBtn(btn_buy, "san_slg_common_buy", function()
            self:BuyItem(wineInfo)
        end)
        --
        idx = idx - 1
    end
end

function ArenaCelebrateDetailView:BuyItem(info)
    local function ConfirmBuyFunc(item_type, special_item_type, item_id, num)
        ArenaCelebrateMgr.buyTimes = nil
        if 73 == item_id or 72 == item_id then
            ArenaCelebrateMgr.celebrateCtrl:AddWineNumById(self.uniqueId, item_id, num)
            self:UpdateWines()
            self:UpdateWunv(true)
            self:UpdateHeroTalks()
        else
            ArenaCelebrateMgr.celebrateCtrl:AddQGXZNum(self.uniqueId, num)
            self:UpdateCosts()
        end
    end
    local function GetPriceFunc(itemId, cnt)
        if 73 == itemId then
            local total_price = 0
            for i = 1, cnt, 1 do
                total_price = total_price + 10+math.floor((ArenaCelebrateMgr.buyTimes+i)/1000)*5
            end
            return total_price
        elseif 72 == itemId then
            local total_price = 0
            for i = 1, cnt, 1 do
                total_price = total_price + 5+math.floor((ArenaCelebrateMgr.buyTimes+i)/1000)*2
            end
            return total_price
        elseif 70 == itemId then
            local total_price = 0
            for i = 1, cnt, 1 do
                total_price = total_price + 20+math.floor((ArenaCelebrateMgr.buyTimes+i)/5)*10
            end
            return total_price
        end
    end
    ArenaCelebrateMgr.GetBuyTimes(info.itemId, function(buyTimes)
        PageMgr.OpenView("src.app.common.view.UIItemBuyView", Common.Pack(info, 3, 1,
            ConfirmBuyFunc,
            10,
            GetPriceFunc))
    end)
end

function ArenaCelebrateDetailView:UpdateWunv(play)
    for i = 1, 7 do
        local wunv = wolf.UnitUIMgr:GetUINode(self.panel_wunv, "wunv_"..i)
        if play then
            if i >= 1 and i <= 4 then
                wunv:SetImageInfo("attack_1")
            else
                wunv:SetImageInfo("skill_1")
            end
            --
            local function OnOver()
                if i >= 1 and i <= 5 then
                    wunv:SetImageInfo("idle_1")
                else
                    wunv:SetImageInfo("idle_5")
                end
            end
            wunv:GetImage():GetAction():AddEventLua(Evt.Evt_Core_Action_Over, OnOver)
            --
            if not wunv:GetImage():GetAction():IsPlay() then
                wunv:GetImage():GetAction():Replay()
            end
        else
            if i >= 1 and i <= 5 then
                wunv:SetImageInfo("idle_1")
            else
                wunv:SetImageInfo("idle_5")
            end
        end
    end
end

function ArenaCelebrateDetailView:UpdateHeroTalks()
    self:UpdateOneHeroTalk(0)
    local cnt = #self.rankList
    if cnt > 0 then
        local idx = math.floor(math.random(10, cnt*10-1)/10)
        self:UpdateOneHeroTalk(idx)
    end
end

function ArenaCelebrateDetailView:UpdateOneHeroTalk(idx)
    local panel_hero = wolf.UnitUIMgr:GetUINode(self.panel_heros, "hero_"..idx)
    local talk = wolf.UnitUIMgr:GetUINode(panel_hero, "talk")
    local lbl_talk = wolf.UnitUIMgr:GetUINode(talk, "dialog")
    local left = wolf.UnitUIMgr:GetUINode(talk, "left")
    local right = wolf.UnitUIMgr:GetUINode(talk, "right")

    if 2 == idx or 4 == idx or 0 == idx then
        right:Hide()
        left:Show()
    else
        left:Hide()
        right:Show()
    end
    --
    local randTalk = ""
    if 0 == idx then
        randTalk = Utils.GetString("arenaCelebrate_talk_master_info_"..math.floor(math.random(100, 1099)/100))
    else
        randTalk = Utils.GetString("arenaCelebrate_talk_other_info_"..math.floor(math.random(100, 1099)/100))
    end
    lbl_talk:SetTextStr(randTalk)

    local function OnShowOver()
        talk:PlayHide()
    end
    talk:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
    talk:Hide()
    talk:PlayShow()
end

function ArenaCelebrateDetailView:ConfirmCelebrate(num)
    if self.celebrateInfo.costItem.num*num > self.celebrateInfo.chapterNum then
        self.celebrateInfo.costItem.itemId = 70
        self:BuyItem(self.celebrateInfo.costItem)
    else
        self.toastEnd = false
        local function Callback(rewards)
            ArenaCelebrateMgr.celebrateCtrl:AddQGXZNum(self.uniqueId, num*(-1))
            Utils.ShowRewards(rewards, function()
                self:UpdateWunv(true)
                self:UpdateHeroTalks()
                self:PlayValueChange(self.pre_buzz, self.celebrateInfo.popularValue, callback)
                self:UpdateUI()
                self.toastEnd = true
            end)
        end
        ArenaCelebrateMgr.ToastWine(self.uniqueId, num, Callback)
    end
end

function ArenaCelebrateDetailView:PlayValueChange(before, after, callback)
    local dis = after - before
    local lbl_add = UIHelper.CreateText("+"..dis, "new_ts2", 30, {w = 128, h = 32})
    self.ui:AddChild(lbl_add)
    lbl_add:SetAnchorPoint(cc.p(0, 0))
    local size = self.lbl_buzz:GetContentSize()
    local pos = self.lbl_buzz:GetLocalPos()
    lbl_add:SetLocalPos(cc.pAdd(pos, cc.p(size.x, 0)))
    local move = wolf.DoMoveBy:Create(1.4, cc.p(0, 40))
    local fadeout = wolf.DoFadeOut:Create(1.4)
    local sp = wolf.DoSpawn:Create(move, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        lbl_add:LeaveParent()
        lbl_add:UnActive()
        lbl_add = nil
    end)
    lbl_add:RunAction(wolf.DoSequence:Create(sp, callback))
end

function ArenaCelebrateDetailView:GetRule()
    local firstSection = {}
    local secondSection = {}
    local pre_fix = "arenaCelebrate_rule_info_"
    local rule_cnt = 11
    for i = 1, self.ruleCnt do  
        local str_rule = Utils.GetString(pre_fix .. i)  
        local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), "new_common_24", 24})
        local second = Utils.GenerateHtmlStr({str_rule, "new_common_24", 24})
        table.insert(firstSection, first)
        table.insert(secondSection, second)
    end
    return firstSection, secondSection
end

function ArenaCelebrateDetailView:IsMine()
    return PlayerData.uniqueId == self.uniqueId
end

-------------------------

function ArenaCelebrateDetailView:PushFunc(pushData, tag)
    if "WINECHANGE" == tag then
        if self.uniqueId == pushData.data.beToastedUid then
            self.pre_buzz = self.celebrateInfo.popularValue
            ArenaCelebrateMgr.celebrateCtrl:SetWineChange(self.uniqueId, pushData.data)
            self.celebrateInfo = ArenaCelebrateMgr.celebrateCtrl:GetCelebrateInfoById(self.uniqueId)
            self:UpdateUI()
        end
    elseif "TOASTWINE" == tag then
        -- self:UpdateWunv(true)
        -- self:UpdateHeroTalks()
    end
end

return ArenaCelebrateDetailView