local KindomBattleReport = class("KindomBattleReport", require("src.app.common.view.UIDialogNew"))

function KindomBattleReport:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui
    self.ui:Hide()

    self.box_self = wolf.UnitUIMgr:GetUINode(self.ui, "panel_persion/box")
    self.box_nation = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation/box")
    self.box_self:Hide()
    self.box_nation:Hide()
    local function SetSelfBoxItem(event)
        self:SetSelfBoxItem(event)
    end
    local function HideSelfBoxItem(event)
        local index = event:GetData_int() + 1
        DownloadMgr.DeleteDownloadPic("KindomBattleReportSelf", index * 2)
        DownloadMgr.DeleteDownloadPic("KindomBattleReportSelf", index * 2 + 1)
    end
    self.box_self:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, SetSelfBoxItem)
    self.box_self:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, HideSelfBoxItem)
    local function Tail()
        if false == ThreeKindomBattleMgr.KindomReportCtrl:IsTail() then
            local function RefreshUI(reportNum)
                self:RefreshUI(0, reportNum)
            end
            DoEvent.RequestEvent(Evt.Evt_Kingdom_Battle_Report, RefreshUI, {type = 0})
        end
    end
    self.box_self:AddEventLua(Evt.Evt_Core_UI_Box_Tail, Tail)
    local function SetNationBoxItem(event)
        self:SetNationBoxItem(event)
    end
    local function HideNationBoxItem(event)
        local index = event:GetData_int() + 1
        DownloadMgr.DeleteDownloadPic("KindomBattleReportNation", index * 2)
        DownloadMgr.DeleteDownloadPic("KindomBattleReportNation", index * 2 + 1)
    end
    self.box_nation:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, SetNationBoxItem)
    self.box_nation:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, HideNationBoxItem)
    local function NationTail()
        if false == ThreeKindomBattleMgr.KindomReportCtrl:IsTailNation() then
            local function RefreshUI(reportNum)
                self:RefreshUI(1, reportNum)
            end
            DoEvent.RequestEvent(Evt.Evt_Kingdom_Battle_Report, RefreshUI, {type = 1})
        end
    end
    self.box_nation:AddEventLua(Evt.Evt_Core_UI_Box_Tail, NationTail)

    self.tab = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event) self:SwitchTab(event) end)
end

function KindomBattleReport:Start()
    self.super.Start(self, self.ui, "emperor_zhanbao", true, true, false)

    self.tab:InitTab(0)
end

function KindomBattleReport:Over()
    DownloadMgr.DeleteAllDownload("KindomBattleReportSelf")
    DownloadMgr.DeleteAllDownload("KindomBattleReportNation")

    self.ui:Hide()

    self.super.Over(self)
end

function KindomBattleReport:SwitchTab(event)
    local index = event:GetData_int()
    local type = index
    local function RefreshUI(reportNum)
        self:RefreshUI(type, reportNum)
    end
    --首先请求个人战报
    DoEvent.RequestEvent(Evt.Evt_Kingdom_Battle_Report, RefreshUI, {type = type})

    --改变切页字体
    local con_txt_self = wolf.UnitUIMgr:GetUINode(self.tab, "tbtn_self/con_txt")
    local con_txt_nation = wolf.UnitUIMgr:GetUINode(self.tab, "tbtn_nation/con_txt")
    if 0 == type then
        con_txt_self:SetIndex(0)
        con_txt_nation:SetIndex(1)
    elseif 1 == type then
        con_txt_self:SetIndex(1)
        con_txt_nation:SetIndex(0)
    end
end

function KindomBattleReport:RefreshUI(type, reportNum)
    if nil == reportNum then
        PageMgr.CloseView() --数据请求失败关闭页面
        return
    end

    self.ui:Show()
    self.box_self:Hide()
    self.box_nation:Hide()
    local box_ui = nil
    if 0 == type then
        box_ui = self.box_self
    elseif 1 == type then
        box_ui = self.box_nation
    end
    box_ui:Show()
    
    local curScroll = box_ui:GetCurScroll()
    box_ui:SetItemNum(reportNum)
    box_ui:SetCurScroll(curScroll, true)
end

function KindomBattleReport:SetSelfBoxItem(event)
    self:SetBoxItem(event, 0)
end

function KindomBattleReport:SetNationBoxItem(event)
    self:SetBoxItem(event, 1)
end

function KindomBattleReport:SetBoxItem(event, type)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()
    index = index + 1 --需要+1和c++的首位不一样

    --获得index对应的数据
    local reportInfo = nil
    local function GetInfo(args)
        reportInfo = args
    end
    DoEvent.RequestEvent(Evt.Evt_Kingdom_Battle_Report_Item, GetInfo, {type = type, index = index})

    if nil ~= reportInfo then
        --设置国家
        local selfForce = reportInfo.attForce
        local vsForce = reportInfo.defForce
        wolf.UnitUIMgr:GetUINode(ui, "nation_self"):SetIndex(selfForce - 1)
        wolf.UnitUIMgr:GetUINode(ui, "nation_vs"):SetIndex(vsForce - 1)
        --设置名字
        local selfName = wolf.UnitUIMgr:GetUINode(ui, "name_self")
        local vsName = wolf.UnitUIMgr:GetUINode(ui, "name_vs")
        selfName:SetTextStr(reportInfo.attName)
        vsName:SetTextStr(reportInfo.defName)
--        if SanNation.WEI == selfForce then
--            selfName:SetTextTemplate("ui_country_wei")
--        elseif SanNation.SHU == selfForce then
--            selfName:SetTextTemplate("ui_country_shu")
--        elseif SanNation.WU == selfForce then
--            selfName:SetTextTemplate("ui_country_wu")
--        end
--        if SanNation.WEI == vsForce then
--            vsName:SetTextTemplate("ui_country_wei")
--        elseif SanNation.SHU == vsForce then
--            vsName:SetTextTemplate("ui_country_shu")
--        elseif SanNation.WU == vsForce then
--            vsName:SetTextTemplate("ui_country_wu")
--        end
        --设置图片
        UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "icon_self"), UIicon.RolePics({ pic = reportInfo.attPic, headframe = reportInfo.attHeadframe}))
        UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "icon_vs"), UIicon.RolePics({ pic = reportInfo.defPic, headframe = reportInfo.defHeadframe}))
        if type == 1 then
            DownloadMgr.AddDownloadPic("KindomBattleReportNation", reportInfo.attPic, wolf.UnitUIMgr:GetUINode(ui, "icon_self"), index * 2)
            DownloadMgr.AddDownloadPic("KindomBattleReportNation", reportInfo.defPic, wolf.UnitUIMgr:GetUINode(ui, "icon_vs"), index * 2 + 1)
        else
            DownloadMgr.AddDownloadPic("KindomBattleReportSelf", reportInfo.attPic, wolf.UnitUIMgr:GetUINode(ui, "icon_self"), index * 2)
            DownloadMgr.AddDownloadPic("KindomBattleReportSelf", reportInfo.defPic, wolf.UnitUIMgr:GetUINode(ui, "icon_vs"), index * 2 + 1)
        end
        --胜利失败
        wolf.UnitUIMgr:GetUINode(ui, "win_lose"):SetIndex(reportInfo.attWin)
        wolf.UnitUIMgr:GetUINode(ui, "bg"):SetIndex(reportInfo.attWin)
        --时间
        local time = reportInfo.time
        time = os.date("*t", Utils.TimeToGMT(time/1000))
        local time_str = string.format("%02d:%02d", time.hour, time.min)
        wolf.UnitUIMgr:GetUINode(ui, "time"):SetTextStr(time_str)
        --积分
        wolf.UnitUIMgr:GetUINode(ui, "score"):Hide()
        if PlayerData.id == reportInfo.attId and 1 == reportInfo.attWin then --我是攻方，并且胜利
            wolf.UnitUIMgr:GetUINode(ui, "score"):Show()
            wolf.UnitUIMgr:GetUINode(ui, "score"):SetIndex(0)
            for i = 1, 2 do
                local rich_score = wolf.UnitUIMgr:GetUINode(ui, "score/score_add/rich_score"..i)
                rich_score:SetTextStr(Utils.GenerateHtmlStr(
                    {"kindom_battle_report_info_"..i, "new_common2", 18},
                    {"+"..reportInfo.diff, "new_ts2", 18}))
            end
        elseif PlayerData.id == reportInfo.defId and 1 == reportInfo.attWin then --我是守方，并且输
            wolf.UnitUIMgr:GetUINode(ui, "score"):Show()
            wolf.UnitUIMgr:GetUINode(ui, "score"):SetIndex(1)
            local rich_score = wolf.UnitUIMgr:GetUINode(ui, "score/rich_sub_score")
            rich_score:SetTextStr(Utils.GenerateHtmlStr(
                {"kindom_battle_report_info_2", "new_common2", 18},
                {"-"..reportInfo.diff, "new_ts4", 18}))
        end
    end
end

return KindomBattleReport
