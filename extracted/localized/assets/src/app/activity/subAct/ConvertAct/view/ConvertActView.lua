local ConvertActView = class("ConvertActView")

function ConvertActView:ctor(owner)
	self.owner = owner
    --
    self.actInfo = nil
    self.taskStatus = {UNREACH = 1, REACH = 2, COMPLETE = 3}
    self.currPageId = 1
    self.currEventList = {}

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
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/convert_activity.layout")        
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    self.rich_reward   = wolf.UnitUIMgr:GetUINode(self.ui, "rich_reward")
    self.rich_target   = wolf.UnitUIMgr:GetUINode(self.ui, "rich_target")
    self.lbl_time_dis = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time_dis")
    self.panel_time   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time")
    self.hero_pic     = wolf.UnitUIMgr:GetUINode(self.ui, "clip/hero_pic")
    self.img_title_bg = wolf.UnitUIMgr:GetUINode(self.ui, "img_title_bg")
	self.box          = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.lbl_num      = wolf.UnitUIMgr:GetUINode(self.panel_time, "panel_day/lbl_num")
    self.prog_time    = wolf.UnitUIMgr:GetUINode(self.panel_time, "prog_time")
    self.box_tag      = wolf.UnitUIMgr:GetUINode(self.ui, "box_tag")
    --
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetBoxItem(event)
    end)
    --

    self.box_tag:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetTagBoxItem(event)
    end)


    self.ui:Hide()
end

function ConvertActView:Start()
    ActivityMgr.SetTime(-1)
    self.owner:LoadActivityDatas(function()
        self.actInfo = self.owner:GetTaskDatas()
        self:UpdateUI()
        self:SetCurrEventList(1)
        self.ui:Show()
    end)
end

function ConvertActView:Over()
    self.hero_pic:SetImageInfo("")
    wolf.CreatureMgr:GetInstance():RemoveFileImage(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", self.actInfo.bigIcon, self.actInfo.bigIcon))
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function ConvertActView:UpdateUI()
    self.rich_target:SetTextStr(self.actInfo.smallTitle)
    self.rich_reward:SetTextStr(self.actInfo.smallDesc)
    self.hero_pic:SetVisible(self.actInfo.bigIcon~=nil)
    if self.actInfo.bigIcon and ""~=self.actInfo.bigIcon then
        self.hero_pic:SetImageFileInfo(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", self.actInfo.bigIcon, self.actInfo.bigIcon))
        self.hero_pic:SetImageInfo("default")
        self.hero_pic:SetImageScale(self.CONFIG[self.actInfo.bigIcon]["scale"])
        self.hero_pic:SetLocalPos(self.CONFIG[self.actInfo.bigIcon]["pos"])
    end
    if self.actInfo.background then
        self.img_title_bg:SetImageInfo(self.actInfo.background)
    end

    self.lbl_time_dis:SetTextStr(
        os.date("%Y/%m/%d", Utils.TimeToGMT(self.actInfo.beginTime/1000)) .. "--" .. os.date("%Y/%m/%d", Utils.TimeToGMT(self.actInfo.endTime/1000)))
    self:UpdateTimer()

end

function ConvertActView:UpdateTimer()
    local day = math.floor(self.actInfo.leftTime / (3600*24*1000))
    local leftTime = self.actInfo.leftTime - day*3600*24*1000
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
            self.actInfo.leftTime = self.actInfo.leftTime - leftTime
            self:UpdateTimer()
        end
        self.prog_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
    end
end

function ConvertActView:SetCurrEventList(type)
    --1. 初始化 2. 点击页面标签 3. 兑换
    local reset = false
    if type == 3 then
        reset = true
    end

    print("currPageIdcurrPageIdcurrPageIdcurrPageIdcurrPageId")
    print(self.currPageId)
    self.owner:GetCurrPageEventList(self.currPageId, reset, function (list)
        self.currEventList = list
        if type == 1 then
            self.box:SetItemNum(#self.currEventList)
            self.box_tag:SetItemNum(#self.actInfo.page)
        elseif type == 2 then
            self.box:SetItemNum(#self.currEventList)
            self.box_tag:RefreshItem()
        elseif type == 3 then
            self.box:RefreshItem()
        end
    end)
end

function ConvertActView:SetBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.currEventList[idx]
    if not data then return end

    local lbl_prog      = wolf.UnitUIMgr:GetUINode(ui, "lbl_prog")
    local before        = wolf.UnitUIMgr:GetUINode(ui, "before")
    local after         = wolf.UnitUIMgr:GetUINode(ui, "after")
    local lbl_select    = wolf.UnitUIMgr:GetUINode(ui, "lbl_select")
    local img_huawen    = wolf.UnitUIMgr:GetUINode(ui, "img_huawen")
    local btn_convert   = wolf.UnitUIMgr:GetUINode(ui, "btn_convert")
    --
    img_huawen:SetImageInfo(self.actInfo.smallIcon)
    lbl_prog:SetTextStr(string.format(Utils.GetString("activity_convert_info_2"), data.maxTimes-data.finishTimes..'/'..data.maxTimes))
    lbl_select:SetVisible(data.type~=1)
    lbl_select:SetTextStr(string.format(Utils.GetString("activity_convert_info_1"), Utils.GetString("san_slg_num_"..data.type)))

    local rewardList = {}
    for _, info in ipairs(data.exchangeItems) do
        table.insert(rewardList, info.exchangeItem[1])
    end

    UIbtn.MakeBtn(btn_convert, "activity_convert_info_4", function()
        if data.type == 1 then
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.ActivityExchange, data.costDiamond, function()
                local function request_func( type,id,num,calBack )
                    self.owner:ConvertMultipleItems(data.eventId, 1, num,function(rewards)
                        Utils.ShowRewards(rewards)
                        self:SetCurrEventList(3)
                        -- self.box:RefreshItem()
                    end)
                    PageMgr.CloseView()
                end
                local item_data = clone(data.exchangeItems[1].exchangeItem[1])
                local cost_data = clone(data.requestItems[1].requestItem[1])
                item_data.prices = {cost_data.num}
                item_data.limit = data.maxTimes - data.finishTimes
                cost_data.num = data.requestItems[1].ownNum
                PageMgr.OpenView("src.app.activity.subAct.ConvertAct.view.ConvertMultBuyView",{item_data,{cost_data},calBack,nil,request_func})
            end)
        else
            PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(rewardList, 1, nil, function(selects)
                if #selects > 0 then
                    CostLimitMgr.CostDiamond(CostLimitMgr.Type.ActivityExchange, data.costDiamond, function()
                        self.owner:ConvertItems(data.eventId, data.exchangeItems[selects[1]+1].id, function(rewards)
                            Utils.ShowRewards(rewards)
                            self:SetCurrEventList(3)
                            -- self.box:RefreshItem()
                        end)
                    end)
                end
            end))
        end
    end)
    if data.canExchange == "true" then
        UIbtn.ActiveBtn(btn_convert)
    else
        UIbtn.ForbidBtn(btn_convert)
    end
    --
    self:UpdateRewardItems(data.requestItems, 2, "requestItem", before)
    self:UpdateRewardItems(data.exchangeItems, 4, "exchangeItem", after)
end

function ConvertActView:UpdateRewardItems(rewards, cnt, tag, parent)
    for i = 1, cnt do
        local rewardItem = wolf.UnitUIMgr:GetUINode(parent, "reward"..i)
        rewardItem:SetVisible(rewards[i]~=nil)
        if rewards[i] then
            local reward = rewards[i][tag][1]
            -- local ownNum = rewards[i]["ownNum"] or -1
            if reward.type == 9 then
                reward.lv = reward.heroInfo.lv
                reward.itemId = reward.heroInfo.heroId
                reward.pic = reward.heroInfo.pic
                reward.name = reward.heroInfo.name
                reward.num = -1
                reward.quality = tonumber(Config.tHERO_ID[tostring(reward.heroInfo.heroId)].aptitude)
            end
            -- if ownNum == -1 then
            --     reward.needNum = -1
            -- else
            --     reward.needNum = reward.num
            --     reward.num = ownNum
            -- end
            --
            local discount = rewards[i]["discount"]
            if discount then
                local panel_discount = wolf.UnitUIMgr:GetUINode(rewardItem, "panel_discount")
                local lbl_discount = wolf.UnitUIMgr:GetUINode(panel_discount,"discount/discount")
                local icon = wolf.UnitUIMgr:GetUINode(rewardItem, "reward")
                UIicon.SetItem(icon, UIicon.ItemDataWithTipsANeed(reward))
                panel_discount:SetVisible(discount~=0)
                lbl_discount:SetTextStr(string.format(Utils.GetString("activity_convert_info_3"), Utils.GetString("san_slg_num_"..discount)))
            else
                UIicon.SetItem(rewardItem, UIicon.ItemDataWithTipsANeed(reward))
            end
        end
    end
end

function ConvertActView:SetTagBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = nil
    for i=1,#self.actInfo.page do
        if self.actInfo.page[i].pageId == idx then
            data = self.actInfo.page[i]
            break
        end
    end

    local btn_tag = wolf.UnitUIMgr:GetUINode(ui, "btn_tag")
    btn_tag:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        if self.currPageId ~= idx then
            self.currPageId = idx
            self:SetCurrEventList(2)
        end
    end)
    local con_text = wolf.UnitUIMgr:GetUINode(btn_tag, "con_text")
    if idx == self.currPageId then
        con_text:SetIndex(1)
    else
        con_text:SetIndex(0)
    end

    local ui_text_0 = wolf.UnitUIMgr:GetUINode(con_text, "0/label")
    ui_text_0:SetTextStr(data.name)
    local ui_text_1 = wolf.UnitUIMgr:GetUINode(con_text, "1/label")
    ui_text_1:SetTextStr(data.name)
end

return ConvertActView