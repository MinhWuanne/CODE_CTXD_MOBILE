local EmperorCityReport = class("EmperorCityReport", require("src.app.common.view.UIDialogNew"))

--report
function EmperorCityReport:ctor()
    self.super.ctor(self, DialogType.tishi)

    --战报
    self.report = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.shop_ui_root, "Layout_report/Panel_report")
    self.report:Show()

    self.report_box = wolf.UnitUIMgr:GetUINode(self.report, "Box")
    self.report_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetReportItem(event) end)
    self.report_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(event) self:HideReportItem(event) end)
end

function EmperorCityReport:Start()
    self.super.Start(self, self.report, "emperor_report", true, true, false)
    
    self:ShowReport()
end

function EmperorCityReport:Over()
    DownloadMgr.DeleteAllDownload("EmperorCityReportSelf")
    DownloadMgr.DeleteAllDownload("EmperorCityReportOther")

    self.report:Hide()

    self.super.Over(self)
end

function EmperorCityReport:ShowReport()
    self.report_box:SetItemNum(#EmperorCityMgr.report_list)
end

function EmperorCityReport:SetReportItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    index = index + 1
    local reportInfo = EmperorCityMgr.report_list[index]

    --播放战报
    local function ReplayPress()
        EmperorCityMgr.WatchReplay(reportInfo.recordId)
    end
    local replayButton = wolf.UnitUIMgr:GetUINode(ui, "PushButton_replay")
    replayButton:Hide()
    UIbtn.MakeBtn(replayButton,"emperor_report_replay", ReplayPress)

    --分享
    local function SharePress()

    end
    local shareButton = wolf.UnitUIMgr:GetUINode(ui, "PushButton_share")
    shareButton:Hide()
    UIbtn.MakeBtn(shareButton,"emperor_report_share", SharePress)

    --
    local CC_battle = wolf.UnitUIMgr:GetUINode(ui, "CC_battle")
    if reportInfo.passive == 0 then
        -- 主动挑战
        CC_battle:SetIndex(0)
    else
        -- 被动挑战
        CC_battle:SetIndex(1)
    end

    local time = math.abs(reportInfo.time) / 1000 / 60 / 60
    time = math.floor(time)
    if 0 == time then
        time = wolf.TranslateMgr:GetInstance():GetText("emperor_report_time_1")
    else
        time = time .. wolf.TranslateMgr:GetInstance():GetText("emperor_report_time_2")
    end
    wolf.UnitUIMgr:GetUINode(CC_battle:GetCurControl(), "label_time"):SetTextStr(time)

    --

    local self_data = {
        pic = ValueModify.GetValue(ValueModify.type.player_pic),
        headframe = ValueModify.GetValue(ValueModify.type.headframe)
    }

    UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "photo_self"), UIicon.RolePics(self_data), nil)
    DownloadMgr.AddDownloadPic("EmperorCityReportSelf", ValueModify.GetValue(ValueModify.type.player_pic), wolf.UnitUIMgr:GetUINode(ui, "photo_self"), index)

    UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "photo_other"), UIicon.RolePics(reportInfo), nil)
    DownloadMgr.AddDownloadPic("EmperorCityReportOther", reportInfo.pic, wolf.UnitUIMgr:GetUINode(ui, "photo_other"), index)
    wolf.UnitUIMgr:GetUINode(ui, "label_name_other"):SetTextStr(reportInfo.rivalName)

    --
    local CC_image = wolf.UnitUIMgr:GetUINode(ui, "CC_image")
    if reportInfo.win then
        CC_image:SetIndex(0)
    else 
        CC_image:SetIndex(1)
    end
    CC_image = CC_image:GetCurControl()

    if reportInfo.oldLv ~= reportInfo.newLv then
        wolf.UnitUIMgr:GetUINode(CC_image, "label_before"):Show()
        wolf.UnitUIMgr:GetUINode(CC_image, "label_before"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. reportInfo.oldLv))
        wolf.UnitUIMgr:GetUINode(CC_image, "image_rank"):Show()
        wolf.UnitUIMgr:GetUINode(CC_image, "label_after"):Show()
        wolf.UnitUIMgr:GetUINode(CC_image, "label_after"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. reportInfo.newLv))
    else
        wolf.UnitUIMgr:GetUINode(CC_image, "label_before"):Hide()
        wolf.UnitUIMgr:GetUINode(CC_image, "image_rank"):Hide()
        wolf.UnitUIMgr:GetUINode(CC_image, "label_after"):Hide()
    end

    
end

function EmperorCityReport:HideReportItem(evt)
    DownloadMgr.DeleteDownloadPic("EmperorCityReportSelf", evt:GetData_int() + 1)
    DownloadMgr.DeleteDownloadPic("EmperorCityReportOther", evt:GetData_int() + 1)
end

return EmperorCityReport