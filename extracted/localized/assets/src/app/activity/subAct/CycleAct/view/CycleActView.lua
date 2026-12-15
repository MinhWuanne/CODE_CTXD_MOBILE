local CycleActView = class("CycleActView")

function CycleActView:ctor(owner)
	self.owner = owner
    --
    self.baseInfo = {}
    self.taskStatus = {UNREACH = 1, REACH = 2, COMPLETE = 3, OVERDUE = 4}

    self.CONFIG = {
                ["zhenji"] = {["pos"] = cc.p(-54, -336), ["scale"] = 60},
                ["zhaoyun"] = {["pos"] = cc.p(-329, -292), ["scale"] = 60},
                ["caocao"] = {["pos"] = cc.p(-379, -523), ["scale"] = 80},
                ["luxun"] = {["pos"] = cc.p(-175, -402), ["scale"] = 80},
                ["daqiao"] = {["pos"] = cc.p(-362, -561), ["scale"] = 80},
                ["lvbu"] = {["pos"] = cc.p(-90, -208), ["scale"] = 40} 
            }
    if ProductLine.UseNation == "Japan" then
        self.CONFIG["daqiao"] = {["pos"] = cc.p(-302, -426), ["scale"] = 70}
    end

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/cycle_activity.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_cycle")

    self.rich_reward   = wolf.UnitUIMgr:GetUINode(self.ui, "rich_reward")
    self.rich_target   = wolf.UnitUIMgr:GetUINode(self.ui, "rich_target")
    self.lbl_time_dis = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time_dis")
    self.panel_time   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time")
    self.hero_pic     = wolf.UnitUIMgr:GetUINode(self.ui, "clip/hero_pic")
    self.img_title_bg = wolf.UnitUIMgr:GetUINode(self.ui, "img_title_bg")
	self.box          = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.lbl_num      = wolf.UnitUIMgr:GetUINode(self.panel_time, "panel_day/lbl_num")
    self.prog_time    = wolf.UnitUIMgr:GetUINode(self.panel_time, "prog_time")
    --
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowBoxItem(event)
    end)
    --
    self.ui:Hide()
end

function CycleActView:Start()
    self.baseInfo = self.owner:GetBaseInfo()
    self.taskList = self.owner:GetTaskList()
    --
    ActivityMgr.SetTime(-1)
    self:UpdateUI()
    self.box:SetItemNum(#(self.taskList))
    self.ui:Show()
end

function CycleActView:Over()
    self.hero_pic:SetImageInfo("")
    wolf.CreatureMgr:GetInstance():RemoveFileImage(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", self.baseInfo.bigIcon, self.baseInfo.bigIcon))
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function CycleActView:UpdateUI()
    self.rich_target:SetTextStr(self.baseInfo.title)
    self.rich_reward:SetTextStr(self.baseInfo.desc)
    self.hero_pic:SetVisible(self.baseInfo.bigIcon~=nil)
    if self.baseInfo.bigIcon then
        self.hero_pic:SetImageFileInfo(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", self.baseInfo.bigIcon, self.baseInfo.bigIcon))
        self.hero_pic:SetImageInfo("default")
        self.hero_pic:SetImageScale(self.CONFIG[self.baseInfo.bigIcon]["scale"])
        self.hero_pic:SetLocalPos(self.CONFIG[self.baseInfo.bigIcon]["pos"])
    end
    if self.baseInfo.background then
        self.img_title_bg:SetImageInfo(self.baseInfo.background)
    end

    self.lbl_time_dis:SetTextStr(
        os.date("%Y/%m/%d", Utils.TimeToGMT(self.baseInfo.beginTime/1000)) .. "--" .. os.date("%Y/%m/%d", Utils.TimeToGMT(self.baseInfo.endTime/1000)))
    self:UpdateTimer()

end

function CycleActView:UpdateTimer()
    local day = math.floor(self.baseInfo.leftTime / (3600*24*1000))
    local leftTime = self.baseInfo.leftTime - day*3600*24*1000
    if leftTime == 0 and day >= 1 then
        leftTime = 3600*24*1000
        day = day - 1
    end

    if leftTime > 0 then
        self.lbl_num:SetTextStr(day)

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

function CycleActView:ShowBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.taskList[idx]
    if not data then return end

    local panel_btns    = wolf.UnitUIMgr:GetUINode(ui, "panel_btns")
    local panel_rewards = wolf.UnitUIMgr:GetUINode(ui, "panel_rewards")
    local img_huawen    = wolf.UnitUIMgr:GetUINode(ui, "img_huawen")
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
    img_huawen:SetImageInfo(self.baseInfo.smallIcon)
    lbl_prog:SetTextStr(data.requestList[1].requestName)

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
        UIbtn.MakeBtn(btn_unreach, "seven_fail_tip", function()
            MessageInfo.ShowMsgError("seven_fail_tip")
        end)
        UIbtn.ForbidBtn(btn_unreach)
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

function CycleActView:RecvReward(idx)
    self.owner:TryToGetRewards(idx)
end

function CycleActView:GetTaskStatus(taskInfo)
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

return CycleActView