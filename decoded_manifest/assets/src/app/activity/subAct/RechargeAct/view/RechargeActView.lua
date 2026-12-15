local RechargeActView = class("RechargeActView")
function RechargeActView:ctor(owner)
    self.owner = owner

    self.taskStatus = {UNREACH = 1, REACH = 2, COMPLETE = 3, OVERDUE = 4}
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/recharge_activity.layout")
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_recharges")

    self.rich_reward    = wolf.UnitUIMgr:GetUINode(self.ui, "rich_reward")
    self.rich_days      = wolf.UnitUIMgr:GetUINode(self.ui, "rich_days")
    self.panel_rewards  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rewards")
    self.panel_time     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time")
    self.lbl_time_dis   = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time_dis")
    self.box            = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.hero_pic       = wolf.UnitUIMgr:GetUINode(self.ui, "clip/hero_pic")

    self.lbl_day        = wolf.UnitUIMgr:GetUINode(self.panel_time, "lbl_day")
    self.prog_time      = wolf.UnitUIMgr:GetUINode(self.panel_time, "prog_time")

    self.img_recv = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "img_recv")
    self.btn_recv = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "btn_recv")
    UIbtn.MakeBtn(self.btn_recv, "san_slg_ui_btn_lingqu", function()
        self:RecvReward()
    end)
    --
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowBoxItem(event)
    end)
end

function RechargeActView:Start()
    self:UpdateUI()
    ActivityMgr.SetTime(-1)

    self.ui:Show()
end

function RechargeActView:Over()
    -- UICreature.Release("UINewHeroView")
    self.hero_pic:SetImageInfo("")
    wolf.CreatureMgr:GetInstance():RemoveFileImage(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", self.baseInfo.background, self.baseInfo.background))
    self.ui:Hide()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function RechargeActView:UpdateUI()
    self.baseInfo = self.owner:GetBaseInfo()
    self.taskList = self.owner:GetTaskList()
    --
    self:UpdateTitle()
    self.box:SetItemNum(#self.taskList)
end

function RechargeActView:UpdateTitle()
    self.rich_reward:SetTextStr(self.baseInfo.rewardDec)
    local lbl_prog = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "lbl_prog")
    lbl_prog:SetTextStr(self.baseInfo.hasDays..'/'.. self.baseInfo.keepDays)
    if self.baseInfo.hasDays < self.baseInfo.keepDays then
        UIbtn.ForbidBtn(self.btn_recv)
        lbl_prog:Show()
        self.img_recv:Hide()
    elseif self.baseInfo.isReceived then
        self.img_recv:Show()
        self.btn_recv:Hide()
        lbl_prog:Hide()
    else
        UIbtn.ActiveBtn(self.btn_recv)
        lbl_prog:Show()
        self.img_recv:Hide()
    end
    --
    local champ_id = HeroConfig.GetHeroInfoByName(self.baseInfo.background)
    local pos = HeroConfig.GetPos(champ_id, HeroConfig.TARGET.Recharge)
    local flipX = HeroConfig.GetFlipX(champ_id, HeroConfig.TARGET.Recharge)
    local scale = HeroConfig.GetScale(champ_id, HeroConfig.TARGET.Recharge)
    -- UIPic.SetPic(self.hero_pic, PicType.hero, self.baseInfo.background, pos, flipX)
    -- UICreature.Set("RechargeActView", self.hero_pic, false, champ_id, flipX, true, offset, true)
    if self.baseInfo.background then
        self.hero_pic:SetImageFileInfo(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", self.baseInfo.background, self.baseInfo.background))
        self.hero_pic:SetImageInfo("default")
        self.hero_pic:SetLocalScale(cc.p(flipX and -1 or 1, 1))
        self.hero_pic:SetImageScale(scale)
        self.hero_pic:SetLocalPos(pos)
    end
    --
    local str = string.format(Utils.GetString("activity_recharge_activity_rewards"),
                    self.baseInfo.keepDays, self.baseInfo.hasDays)
    self.rich_days:SetTextStr(Utils.GenerateOtherHtmlStr(str,
                        {temp = "new_common", size = 24},
                        {temp = "new_zhanli2", size = 24},
                        {temp = "new_common", size = 24},
                        {temp = "new_green", size = 24},
                        {temp = "new_common", size = 24}))
    --
    self.lbl_time_dis:SetTextStr(
        os.date("%Y/%m/%d", Utils.TimeToGMT(self.baseInfo.beginTime/1000)) .. "--" .. os.date("%Y/%m/%d", Utils.TimeToGMT(self.baseInfo.endTime/1000)))
    self:UpdateTimer()
    self:UpdateRewards()
end

function RechargeActView:UpdateRewards()
    local cnt = #self.baseInfo.keepReward
    if cnt > 3 then cnt = 3 end
    for i = 1, 3 do
        local reward = self.baseInfo.keepReward[i]
        local item = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "item_"..i)
        if reward then
            if reward.type == 9 then
                reward.lv = reward.heroInfo.lv
                reward.itemId = reward.heroInfo.heroId
                reward.pic = reward.heroInfo.pic
                reward.name = reward.heroInfo.name
                reward.num = -1
                reward.quality = tonumber(Config.tHERO_ID[tostring(reward.heroInfo.heroId)].aptitude)
            end
            UIicon.SetItem(item, UIicon.SacrificeRwdData(reward))
        end
        item:SetVisible(i <= cnt)
    end
end

function RechargeActView:UpdateTimer()
    local day = math.floor(self.baseInfo.leftTime / (3600*24*1000))
    local leftTime = self.baseInfo.leftTime - day*3600*24*1000
    if leftTime == 0 and day >= 1 then
        leftTime = 3600*24*1000
        day = day - 1
    end

    if leftTime > 0 then
        self.lbl_day:SetTextStr(string.format(Utils.GetString("activity_recharge_activity_day"), day))

        self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        self.prog_time:SetProgressTime(3600*24)
        self.prog_time:SetMaxNum(3600*24*1000)
        self.prog_time:SetCurNum(leftTime, true)
        self.prog_time:SetCurNum(0, false)
        --
        local function TimerOver()
            self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.baseInfo.leftTime = self.baseInfo.leftTime - leftTime
            self:UpdateTimer()
        end
        self.prog_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
    end
end

function RechargeActView:ShowBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.taskList[idx]
    if not data then return end

    local panel_btns    = wolf.UnitUIMgr:GetUINode(ui, "panel_btns")
    local panel_rewards = wolf.UnitUIMgr:GetUINode(ui, "panel_rewards")
    -- local img_huawen    = wolf.UnitUIMgr:GetUINode(ui, "img_huawen")
    local lbl_prog      = wolf.UnitUIMgr:GetUINode(ui, "lbl_prog")
    local btn_reach     = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_reach")
    local panel_unreach = wolf.UnitUIMgr:GetUINode(panel_btns, "panel_unreach")
    local btn_unreach   = wolf.UnitUIMgr:GetUINode(panel_btns, "panel_unreach/btn_unreach")
    local lbl_num       = wolf.UnitUIMgr:GetUINode(panel_btns, "panel_unreach/lbl_prog")
    local img_recv      = wolf.UnitUIMgr:GetUINode(panel_btns, "img_recv")
    local img_overdue   = wolf.UnitUIMgr:GetUINode(panel_btns, "img_overdue")
    --
    img_recv:Hide()
    panel_unreach:Hide()
    btn_reach:Hide()
    img_overdue:Hide()
    --
    -- img_huawen:SetImageInfo(self.baseInfo.smallIcon)
    local str = string.format(Utils.GetString("activity_recharge_activity_charge"),
                    data.day, data.requestList[1].needVal)
    local html_str = Utils.GenerateOtherHtmlStr(str,
                        {temp = "new_common", size = 20},
                        {temp = "new_zhanli2", size = 20})
    lbl_prog:SetTextStr(html_str)

    local taskStatus = self:GetTaskStatus(data)
    if taskStatus == self.taskStatus.COMPLETE then
        img_recv:Show()
    elseif taskStatus == self.taskStatus.REACH then
        btn_reach:Show()
        UIbtn.MakeBtn(btn_reach, "san_slg_ui_btn_lingqu", function() self:RecvReward(idx) end)
    elseif taskStatus == self.taskStatus.UNREACH then
        panel_unreach:Show()
        lbl_num:SetVisible(data.isProcessing)
        if data.isProcessing then
            lbl_num:SetTextStr(data.requestList[1].currVal..'/'..data.requestList[1].needVal)
        end
        UIbtn.MakeBtn(btn_unreach, "item_access_jump", function()
            PageMgr.OpenMgr("ChargeMgr")
        end)
    elseif taskStatus == self.taskStatus.OVERDUE then
        img_overdue:Show()
    end

    local cnt = #data.rewardList > 4 and 4 or #data.rewardList
    local _tObj = {}
    for i = 1, 4 do
        local icon = wolf.UnitUIMgr:GetUINode(panel_rewards, "reward"..i)
        icon:SetVisible(i <= cnt)
        if i <= cnt then
            local reward = data.rewardList[i]
            if reward.type == 9 then
                reward.lv = reward.heroInfo.lv
                reward.itemId = reward.heroInfo.heroId
                reward.pic = reward.heroInfo.pic
                reward.name = reward.heroInfo.name
                reward.num = -1
                reward.quality = tonumber(Config.tHERO_ID[tostring(reward.heroInfo.heroId)].aptitude)
            end
            UIicon.SetItem(icon, UIicon.ActivityFestivalPropData(reward))
        end
    end
end

function RechargeActView:GetTaskStatus(taskInfo)
    if taskInfo.completed then
        if taskInfo.state == 3 then
            return self.taskStatus.COMPLETE
        else
            return self.taskStatus.REACH
        end
    else
        if taskInfo.state == 4 then
            return self.taskStatus.OVERDUE
        else
            return self.taskStatus.UNREACH
        end
    end
end

function RechargeActView:RecvReward(idx)
    self.owner:TryToGetRewards(idx)
end

return RechargeActView