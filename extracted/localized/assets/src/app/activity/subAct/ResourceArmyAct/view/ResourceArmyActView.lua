local ResourceArmyActView = class("ResourceArmyActView")

function ResourceArmyActView:ctor( owner )
	self.owner = owner

    self.taskInfo = nil

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/resourceArmy_activity.layout")        
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    self.panel_armys = wolf.UnitUIMgr:GetUINode(self.ui, "panel_armys")
    self.lbl_time    = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time")
    self.rich_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_intro")

    self.ui:Hide()
end

function ResourceArmyActView:Start()
    local function Callback(taskInfo)
        self.taskInfo = taskInfo
        self:UpdateUI()
        self.ui:Show()
    end
    self.owner:LoadViewDatas(Callback)
end

function ResourceArmyActView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/resourceArmy_activity.layout")
end

function ResourceArmyActView:UpdateUI()
    self.lbl_time:SetTextStr(string.format(Utils.GetString("activity_resource_force_info_2"),
        Utils.TimeToGMT(os.date("%Y/%m/%d", self.taskInfo.beginTime/1000)),
        Utils.TimeToGMT(os.date("%Y/%m/%d", self.taskInfo.endTime/1000)),
        self.taskInfo.dayBeginTime,
        self.taskInfo.dayEndTime))
    --
    for i = 1, 3 do
        local armyItem = wolf.UnitUIMgr:GetUINode(self.panel_armys, tostring(i))
        local icon     = wolf.UnitUIMgr:GetUINode(armyItem, "resouce/icon")
        local num      = wolf.UnitUIMgr:GetUINode(armyItem, "resouce/num")
        local img_army = wolf.UnitUIMgr:GetUINode(armyItem, "img_army")
        local lbl_name = wolf.UnitUIMgr:GetUINode(armyItem, "name_bg/name")
        --
        local info = self.taskInfo.resArmyInfo[i]
        UIicon.SetIcon(icon, info.reward[1].type, info.reward[1].pic)
        Utils.SetSoldierFrameAction(img_army, info.armyName)
        num:SetTextStr("x"..info.reward[1].num)
        lbl_name:SetTextStr(info.soldierName)
        lbl_name:SetTextTemplate("new_" .. Utils.GetQuality(info.reward[1].quality))
    end
end

return ResourceArmyActView