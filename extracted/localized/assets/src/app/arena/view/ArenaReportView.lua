local ArenaReportView = class("ArenaReportView", require("src.app.common.view.UIDialogNew"))

function ArenaReportView:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui
    self.isCross = false
    self.ui:Hide()

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetBoxItem(event)
    end)
end

function ArenaReportView:Start(isCross)
    self.isCross = isCross or false
    local arenaInfo = ArenaMgr.arenaInfoCtrl:GetScoreInfo()
    self.reportList = arenaInfo.records
    self.super.Start(self, self.ui, "emperor_zhanbao", true, true, false)
    self.box:SetItemNum(#self.reportList)
end

function ArenaReportView:Over()
    DownloadMgr.DeleteAllDownload("ArenaReportView")

    self.ui:Hide()
    self.super.Over(self)
end

function ArenaReportView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local lbl_time    = wolf.UnitUIMgr:GetUINode(ui, "time")
    local rich_score  = wolf.UnitUIMgr:GetUINode(ui, "rich_score")
    local rich_pt     = wolf.UnitUIMgr:GetUINode(ui, "score/rich_pt")
    local rich_glory  = wolf.UnitUIMgr:GetUINode(ui, "score/rich_glory")
    local lbl_name    = wolf.UnitUIMgr:GetUINode(ui, "name_vs")
    local icon_nation = wolf.UnitUIMgr:GetUINode(ui, "icon_nation")
    local lbl_turn    = wolf.UnitUIMgr:GetUINode(ui, "lbl_turn")
    local icon_vs     = wolf.UnitUIMgr:GetUINode(ui, "icon_vs")
    local win_lose    = wolf.UnitUIMgr:GetUINode(ui, "win_lose")
    local bg          = wolf.UnitUIMgr:GetUINode(ui, "bg")

    local reportInfo = self.reportList[index]

    local isTurn = false
    if 0 == reportInfo.otherPlayerId or "" == reportInfo.otherUniqueId then
        isTurn = true
    end
    local fightTime = reportInfo.fightTime < 0 and 0 or reportInfo.fightTime
    lbl_time:SetTextStr(self:GetFightTimeStr(fightTime))
    lbl_time:SetLocalPos(isTurn and cc.p(394, 34) or cc.p(394, 51))
    win_lose:SetIndex(reportInfo.result)
    bg:SetIndex(reportInfo.result)
    local str = reportInfo.myWin..":"..reportInfo.otherWin
    local template = reportInfo.result==0 and "new_ts2" or "new_ts4"
    rich_score:SetTextStr(Utils.GenerateHtmlStr({str, template, 28}))
    lbl_turn:SetVisible(isTurn)
    icon_vs:SetVisible(not isTurn)
    lbl_name:SetVisible(not isTurn)
    lbl_name:SetTextStr(reportInfo.otherName)
    Utils.GetNationAlias(icon_nation, reportInfo.otherForce)
    icon_nation:SetVisible(not isTurn)
    local pt_str = string.format(Utils.GetString("arena_fight_point_add"), reportInfo.rewarScore)
    local glory_str = ""
    if self.isCross then
        glory_str = string.format(Utils.GetString("arena_kf_fight_glory_add"), reportInfo.rewardGlory)
    else
        glory_str = string.format(Utils.GetString("arena_fight_glory_add"), reportInfo.rewardGlory)
    end
    rich_pt:SetTextStr(Utils.GenerateOtherHtmlStr(pt_str, 
        {temp="new_common2", size = 18},
        {temp="new_ts2", size = 18}
    ))
    rich_glory:SetTextStr(Utils.GenerateOtherHtmlStr(glory_str, 
        {temp="new_common2", size = 18},
        {temp="new_ts2", size = 18}
    ))
    UIicon.SetItem(icon_vs, UIicon.ArenaReportAvatar(reportInfo))
    DownloadMgr.AddDownloadPic("ArenaReportView", reportInfo.otherPic, icon_vs, index)
end

function ArenaReportView:GetFightTimeStr(fightTime)
    local day = math.floor(fightTime/60/60/24)
    local hour = math.floor(fightTime/60/60)
    local min = math.floor(fightTime/60)
    local sec = fightTime
    if day > 0 then
        return string.format(Utils.GetString("arena_fight_report_day"), day)
    elseif hour > 0 then
        return string.format(Utils.GetString("arena_fight_report_hour"), hour)
    elseif min > 0 then
        return string.format(Utils.GetString("arena_fight_report_min"), min)
    else
        return string.format(Utils.GetString("arena_fight_report_sec"), sec)
    end
end

return ArenaReportView
