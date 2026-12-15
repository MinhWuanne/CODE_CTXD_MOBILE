local FestivalActView = class("FestivalActView")
function FestivalActView:ctor(owner)
	self.owner = owner

    self.curTaskInfo = nil
    self.task_type = 1
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/festival_activity.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_festival")

    self.panel_time    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time")
    self.panel_res     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_res")
    self.rich_day      = wolf.UnitUIMgr:GetUINode(self.ui, "rich_day")
    self.lbl_time_dis  = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time_dis")
    self.box           = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.tab           = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
    self.img_title_bg  = wolf.UnitUIMgr:GetUINode(self.ui, "img_title_bg")
    self.btn_intro     = wolf.UnitUIMgr:GetUINode(self.ui, "btn_intro")

    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
        self:SwitchTab(event)
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowBoxItem(event)
    end)
    UIbtn.MakeBtn(self.btn_intro, "activity_festival_activity_intro", function()
        ActivityMgr.topCtrl:ShowFestivalIntro(self.owner)
    end)
end

function FestivalActView:Start()
    --
    ActivityMgr.SetTime(-1)
    self:UpdateUI()
    ActivityMgr.view:SetTitleImageVisilbe(false)
    self.ui:Show()
end

function FestivalActView:Over()
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
    PageMgr.CloseStackViews()
    ActivityMgr.view:SetTitleImageVisilbe(true)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function FestivalActView:UpdateUI()
    self.baseInfo = self.owner:GetBaseInfo()
    self:UpdateTab()
    self:UpdateTitle()
    self.tab:InitTab(self.task_type-1)
end

function FestivalActView:UpdateTab()
    local baseInfo = self.owner:GetBaseInfo()
    for i = 1, 3 do
        local tbtn = wolf.UnitUIMgr:GetUINode(self.tab, "tbtn"..i)
        local icon_festival = wolf.UnitUIMgr:GetUINode(tbtn, "icon_festival")
        icon_festival:SetImageFileInfo("Data/Art/UI_new/icon_item.module")
        icon_festival:SetImageInfo(baseInfo.tabPic .. i)
        for j = 0, 1 do
            local label = wolf.UnitUIMgr:GetUINode(tbtn, string.format("con_text/%d/label", j))
            label:SetTextStr("town_hall_info_8")
        end
        local con_text = wolf.UnitUIMgr:GetUINode(tbtn, "con_text")
        tbtn:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_0, function() con_text:SetIndex(0) end)
        tbtn:AddEventLuaMult(Evt.Evt_Core_UI_ToggleButton_1, function() con_text:SetIndex(1) end)
    end
end

function FestivalActView:UpdateTitle()
    local baseInfo = self.owner:GetBaseInfo()
    local _tStart = os.date("*t", Utils.TimeToGMT(baseInfo.beginTime/1000))
    local _tEnd   = os.date("*t", Utils.TimeToGMT(baseInfo.endTime/1000))
    self.lbl_time_dis:SetTextStr(
        string.format(Utils.GetString("activity_festival_activity_time"),
            _tStart.month, _tStart.day, _tStart.hour, _tEnd.month, _tEnd.day, _tEnd.hour))
    --
    local timeStr = math.floor(baseInfo.leftTime/(1000*3600*24))
    self.rich_day:SetTextStr(string.format(Utils.GetString("activity_festival_activity_title_time"), timeStr))
    --
    local propRes = self.owner:GetCostPropInfo()
    for i = 1, 2 do
        local icon_prop = wolf.UnitUIMgr:GetUINode(self.panel_res, "res"..i)
        UIicon.SetItem(icon_prop, UIicon.ActivityFestivalPropData(propRes[i]))
    end
    --
    wolf.UnitUIMgr:GetUINode(self.ui, "img_name_bg"):SetImageInfo(baseInfo.background)
    wolf.UnitUIMgr:GetUINode(self.ui, "img_name_bg/label"):SetTextStr(baseInfo.title)
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_decorate/deco_left"):SetImageInfo(baseInfo.leftPic)
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_decorate/deco_right"):SetImageInfo(baseInfo.rightPic)
    --
    local leftTime = math.floor(baseInfo.leftTime/1000)
    local timeName = {["day"] = 0, ["hour"] = 0, ["min"] = 0, ["sec"] = 0}
    local function RunTimer()
        if leftTime <= 0 then
            wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
            self.timer = nil
        end
        timeName.day = math.floor(leftTime/(3600*24))
        timeName.hour = math.floor((leftTime-timeName.day*24*3600)/3600)
        timeName.min = math.floor((leftTime-timeName.day*24*3600-timeName.hour*3600)/60)
        timeName.sec = leftTime-timeName.day*24*3600-timeName.hour*3600-timeName.min*60
        for k, v in pairs(timeName) do
            local time = wolf.UnitUIMgr:GetUINode(self.panel_time, k)
            if time then
                time:SetTextStr(Utils.GenerateHtmlStr({v, "new_special_hd_tongyong", 35, 2}, {"", "new_special_hd_tongyong", 35}))
            end
        end
        leftTime = leftTime - 1
    end
    if not self.timer then
        self.timer = wolf.TimerMgr:GetInstance():CreateTimer(RunTimer, 1, false)
    end
end

function FestivalActView:SwitchTab(event)
    local index = event:GetData_int()+1
    self.task_type = index
    self.curTaskInfo = self.owner:GetTaskInfoByType(index)
    self.box:SetItemNum(#self.curTaskInfo)
end

function FestivalActView:ShowBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.curTaskInfo[idx]
    if not data then return end

    local panel_cost    = wolf.UnitUIMgr:GetUINode(ui, "panel_cost")
    local item_reward   = wolf.UnitUIMgr:GetUINode(ui, "item_reward")
    local panel_btns    = wolf.UnitUIMgr:GetUINode(ui, "panel_btns")
    local img_plus      = wolf.UnitUIMgr:GetUINode(ui, "img_plus")
    local img_hw        = wolf.UnitUIMgr:GetUINode(ui, "img_hw")
    local lbl_prog      = wolf.UnitUIMgr:GetUINode(panel_btns, "lbl_prog")
    local btn_reach     = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_reach")
    local btn_unreach   = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_unreach")
    local btn_recv      = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_recv")
    --
    img_hw:SetImageInfo(self.baseInfo.smallIcon)
    local str = string.format(Utils.GetString("activity_festival_activity_cost_request"),
                    data.leftTryCount, data.canTryCount)
    local template = "new_common"
    if data.leftTryCount <= 0 then
        template = "new_ts4"
    end
    local html_str = Utils.GenerateOtherHtmlStr(str, 
                        {temp = "new_common", size = 20},
                        {temp = template, size = 20}, 
                        {temp = "new_common", size = 20})
    lbl_prog:SetTextStr(html_str)
    --
    local lessCost = {} -- 第一个数量不足的道具
    if data.canTryCount <= 0 then
        btn_reach:Hide()
        btn_unreach:Hide()
        btn_recv:Show()
        UIbtn.ForbidBtn(btn_recv)
    elseif data.canTryCount > 0 then
        local bRet = true
        for _, cost in ipairs(data.cost) do
            if cost.needNum > cost.num then
                lessCost = cost
                bRet = false
                break
            end
        end
        btn_recv:Hide()
        btn_reach:SetVisible(false)
        btn_unreach:SetVisible(false)
        if not bRet or data.leftTryCount <= 0 then
            btn_unreach:SetVisible(true)
            UIbtn.MakeBtn(btn_unreach, "town_hall_info_8")
            UIbtn.ForbidBtn(btn_unreach)
        else
            btn_reach:SetVisible(true)
            UIbtn.ActiveBtn(btn_reach)
            UIbtn.MakeBtn(btn_reach, "town_hall_info_8", function()
                ActivityMgr.topCtrl:ShowFestivalExchange(self.owner, self.task_type, idx)
            end)
        end
    end
    --
    local costCnt = #data.cost
    img_plus:SetVisible(costCnt ~= 1)
    wolf.UnitUIMgr:GetUINode(panel_cost, "cost1"):SetVisible(costCnt ~= 1)
    for i = 1, costCnt do
        local cost = data.cost[i]
        if cost then
            local costItem = wolf.UnitUIMgr:GetUINode(panel_cost, "cost"..(i-costCnt+2))
            UIicon.SetItem(costItem, UIicon.ActivityFestivalData(cost))
        end
    end
    --
    UIicon.SetItem(item_reward, UIicon.ActivityFestivalPropData(data.rewards[1]))
end

function FestivalActView:RecvReward(idx)
end


return FestivalActView