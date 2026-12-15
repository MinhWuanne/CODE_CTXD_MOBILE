local KfgzInfoView = class("KfgzInfoView")

function KfgzInfoView:ctor(ui)
    self.ui = ui

    self.netNTID = nil
    self.taskId = nil
    self.taskInfo = nil

    self.ruleIntro = nil -- 规则说明
    self.curIntro = nil
    self.INTRO_NAME = {
        NationTask = 1,
        NationReward = 2,
        PersonReward = 3,
    }
    self.cityInfo = Config.GetDataWithId("world_city", "id")

    self.panel_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
    self.panel_reward = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward")
    self.prog_timer   = wolf.UnitUIMgr:GetUINode(self.ui, "prog_timer")
    self.lbl_prog     = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_prog")
    self.panel_city   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_city")
    self.rich_status  = wolf.UnitUIMgr:GetUINode(self.panel_reward, "rich_status")
    --
    self.btn_intro    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_intro")
    self.btn_nation   = wolf.UnitUIMgr:GetUINode(self.panel_reward, "btn_nation")
    self.btn_person   = wolf.UnitUIMgr:GetUINode(self.panel_reward, "btn_person")
    --
    self.btn_intro:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.ruleIntro and self.curIntro and self.INTRO_NAME.NationTask == self.curIntro then
            self.ruleIntro:SetVisible(false)
            self.curIntro = nil
        else
            self:ShowRuleIntro("world_kfgz_task_sbl_intro_title", "world_kfgz_task_rule_", 2, "right", cc.p(254, 220), cc.p(434, 199))
            self.curIntro = self.INTRO_NAME.NationTask
        end
    end)
    self.btn_nation:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.ruleIntro and self.curIntro and self.INTRO_NAME.NationReward == self.curIntro then
            self.ruleIntro:SetVisible(false)
            self.curIntro = nil
        else
            self:ShowRuleIntro("world_kfgz_task_nt_intro_title", "world_kfgz_task_nt_intro_", 5, "down", cc.p(182, 220), cc.p(196, 25))
            self.curIntro = self.INTRO_NAME.NationReward
        end
    end)
    self.btn_person:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.ruleIntro and self.curIntro and self.INTRO_NAME.PersonReward == self.curIntro then
            self.ruleIntro:SetVisible(false)
            self.curIntro = nil
        else
            self:ShowRuleIntro("world_kfgz_task_person_intro_title", "world_kfgz_task_person_intro_", 4, "down", cc.p(344, 220), cc.p(334, 25))
            self.curIntro = self.INTRO_NAME.PersonReward
        end
    end)
end

function KfgzInfoView:Start()
    self:RequestNationInfo(function(data)
        self.taskId = data.taskId
        self.taskInfo = data["taskData"..self.taskId]
        --
        self:UpdateUI()
        self.ui:Show()
    end)
    --
    TouchEffect.AddTouchFunc(Touch.release, "hideRuleIntro", function()
        if self.ruleIntro then
            self.ruleIntro:SetVisible(false)
            self.curIntro = nil
        end
    end)
end

function KfgzInfoView:Over()
    if self.netNTID then
        Network.Remove_B(self.netNTID)
        self.netNTID = nil
    end
    if self.taskInfo then
        self.taskInfo.leftMilsec = -1
    end
    TouchEffect.RemoveTouchFunc(Touch.release, "hideRuleIntro")
    self.ui:Hide()
end

function KfgzInfoView:UpdateUI()
    self:UpdateCitys()
    self:UpdateRankReward()
    self:UpdateProgress()
end

function KfgzInfoView:UpdateCitys()
    local requestList = self.taskInfo.requestList
    for i = 1, 5 do
        local btn        = wolf.UnitUIMgr:GetUINode(self.panel_city, tostring(i))
        local img_nation = wolf.UnitUIMgr:GetUINode(btn, "img_nation")
        local name       = wolf.UnitUIMgr:GetUINode(btn, "name")
        local city       = wolf.UnitUIMgr:GetUINode(btn, "city")
        --
        local requestInfo = requestList[i]
        btn:SetVisible(requestInfo~=nil)
        if requestInfo then
            img_nation:SetImageInfo(Utils.GetForceIcon(requestInfo.currVal))
            local cityName = Utils.GetString(self.cityInfo[tostring(requestInfo.areaId)].name)
            name:SetTextStr(Utils.GetString(string.format(Utils.GetString("nation_task_tjxr_city_point"), cityName, self.taskInfo.basePoint)))
            city:SetImageInfo(WCityMgr.GetCityTerrain(requestInfo.areaId))
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:MoveToCity(requestInfo.areaId) end)
    end
end

function KfgzInfoView:MoveToCity(areaId)
    if not areaId then return end
    PageMgr.CloseMgr()
    
    local function ShowArrow()
        local pos = WRoadMgr.GetCityPos(areaId)
        WViewMgr.MoveTo(pos, true, function()
            WArrowMgr.Show(cc.pAdd(WViewMgr.GetNodePos(pos),cc.p(0,100)))
        end)
        --
        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 120)), 5)
    end

    if PageMgr.IsInCrossScene() then
        ShowArrow()
    else
        PageMgr.EnterScene("CrossScene",nil,function ()
            ShowArrow()
        end)
    end
end

function KfgzInfoView:UpdateRankReward()
    local nationRank = self.taskInfo.nationRank
    table.sort(nationRank, function(a, b) return a.rank < b.rank end)
    for i = 1, 3 do
        local item          = wolf.UnitUIMgr:GetUINode(self.panel_reward, tostring(i))
        local img_select    = wolf.UnitUIMgr:GetUINode(item, "img_select")
        local panel_reward  = wolf.UnitUIMgr:GetUINode(item, "panel_reward")
        local lbl_task_pt   = wolf.UnitUIMgr:GetUINode(item, "lbl_task_pt")
        local lbl_rank_pt   = wolf.UnitUIMgr:GetUINode(item, "lbl_rank_pt")
        local lbl_total     = wolf.UnitUIMgr:GetUINode(item, "lbl_total")
        local lbl_rank      = wolf.UnitUIMgr:GetUINode(item, "lbl_rank")
        local img_rank      = wolf.UnitUIMgr:GetUINode(item, "img_rank")
        local lbl_force     = wolf.UnitUIMgr:GetUINode(item, "lbl_force")
        local lbl_nation    = wolf.UnitUIMgr:GetUINode(item, "lbl_nation")
        local flag          = wolf.UnitUIMgr:GetUINode(item, "flag")
        local btn           = wolf.UnitUIMgr:GetUINode(item, "btn")
        --
        local rankInfo = nationRank[i]
        if rankInfo then
            for j = 1, 2 do
                local reward = rankInfo.taskReward[j]
                local icon_reward = wolf.UnitUIMgr:GetUINode(panel_reward, tostring(j))
                icon_reward:SetVisible(reward~=nil)
                if reward then
                    UIicon.SetItem(icon_reward, UIicon.ActivityFestivalPropData(reward))
                end
            end
            panel_reward:SetLocalPos(cc.p(854+(2-#rankInfo.taskReward)*(72-21), 0))
            --
            if rankInfo.rank ~= 0 then
                img_rank:SetImageInfo("icon_paihang_"..rankInfo.rank)
            end
            -- img_rank:SetVisible(rankInfo.rank ~= 0)
            -- lbl_rank:SetVisible(rankInfo.rank == 0)
            if rankInfo.rankScore == 0 then
                lbl_rank_pt:SetTextStr("arena_kf_fight_finals_undetermined")
            else
                lbl_rank_pt:SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"), rankInfo.rankScore))
            end
            lbl_rank:SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"), rankInfo.taskScore))
            lbl_task_pt:SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"), rankInfo.point))
            lbl_total:SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"), rankInfo.taskScore+rankInfo.rankScore))
            img_select:SetVisible(CrossMgr.GetForce() == rankInfo.forceId)
            flag:SetVisible(CrossMgr.GetForce() == rankInfo.forceId and self.taskInfo.canReward)
            --
            local _t = string.split(rankInfo.nationUid, "#")
            local o_serverId, o_forceId = tonumber(_t[1]), tonumber(_t[2])
            lbl_nation:SetTextStr(rankInfo.serverName..'-'..Utils.GetString(Utils.GetNationName(o_forceId)))
            lbl_nation:SetTextTemplate(Utils.GetForceFontTemplate(rankInfo.forceId))
            lbl_force:SetTextStr(
                string.format(Utils.GetString("world_kfgz_task_nation_capital"), "", Utils.GetString(Utils.GetNationCapital(rankInfo.forceId))))
            lbl_force:SetTextTemplate(Utils.GetForceFontTemplate(rankInfo.forceId))
            --
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                if CrossMgr.GetForce() == rankInfo.forceId then
                    if not self.taskInfo.canReward then
                        if -1 ~= self.taskInfo.failState then
                            MessageInfo.ShowMsgError("world_task_reward_failState_"..self.taskInfo.failState)
                        else
                            MessageInfo.ShowMsgError("activity_turn_recharge_info_6")
                        end
                    else
                        self:RecvReward()
                    end
                end
            end)
        end
    end
end

function KfgzInfoView:UpdateProgress()
    if self.taskInfo.leftMilsec ~= -1 then
        local leftTime = self.taskInfo.leftMilsec
        if leftTime >= 0 then
            self.prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_timer:SetProgressTime(3600*24)
            self.prog_timer:SetMaxNum(3600*24*1000)
            self.prog_timer:SetCurNum(leftTime, true)
            self.prog_timer:SetCurNum(0, false)
            --
            local function TimerOver()
                self.prog_timer:Hide()
            end
            self.prog_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
        else
            self.prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_timer:SetPercentage(0, true)
        end
        self.taskInfo.leftMilsec = -1
    end
    --
    self.lbl_prog:SetTextStr(string.format(Utils.GetString("nation_task_turn_tip"), Utils.GetString("san_slg_num_"..self.taskInfo.turn)))
end

function KfgzInfoView:RequestNationInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data)
            end
        end
    end
    self.netNTID = Network.Send_B("cross@getNationTaskInfo", {}, Recv)
end

function KfgzInfoView:RecvReward(target)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.taskInfo.canReward = false
            Utils.ShowRewards(recv_data.data.basicReward)
            self:UpdateRankReward()
            --
            -- self:RequestNationInfo(function(data)
            --  self.taskId = data.taskId
            --  self.taskInfo = data["taskData"..self.taskId]
            --  --
            --  self:UpdateUI()
            --  self.ui:Show()
            -- end)
        end
    end
    target = target or 0
    Network.Send_A("cross@getNationTaskReward", {target = target}, Recv)
end

---
function KfgzInfoView:ShowRuleIntro(title, pre_fix, cnt, dir, ui_pos, dir_pos)
    local first, second = self:GetRule(pre_fix, cnt)
    if not self.ruleIntro then
        self.ruleIntro = require("src.app.kfgzInfo.view.KfgzRuleIntro").new()
    end
    self.ruleIntro:Start(title, first, second)
    self.ruleIntro:SetArrowDir(dir, dir_pos)
    self.ruleIntro:SetParent(KfgzTaskMgr.panel_intro, ui_pos)
end

function KfgzInfoView:GetRule(pre_fix, cnt)
    local firstSection = {}
    local secondSection = {}
    for i = 1, cnt do    
        local str_rule = Utils.GetString(pre_fix .. i)  
        local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), "new_common2", 20})
        local second = Utils.GenerateHtmlStr({str_rule, "new_common2", 20})
        table.insert(firstSection, first)
        table.insert(secondSection, second)
    end
    return firstSection, secondSection
end

return KfgzInfoView