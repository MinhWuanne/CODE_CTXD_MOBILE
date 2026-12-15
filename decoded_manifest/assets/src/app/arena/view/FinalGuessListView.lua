local FinalGuessListView = class("FinalGuessListView", require("src.app.common.view.UIDialogNew"))

function FinalGuessListView:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

	self.ui = ui

    self.finalStakeID = nil
    self.finalStakeInfo = nil
    self.finalInfo = nil

    self.prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "prog_timer")
    self.lbl_time = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time")
    self.lbl_not_start = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_not_start")
    self.btn_rule = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    --
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local first, second = self:GetRule()
        PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    end)
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetBoxItem(evt) end)
end

function FinalGuessListView:Start(callback)
    self.super.Start(self, self.ui, "arena_kf_fight_finals_guess", true, true, false)
    self.callback = callback
    --
    self.finalInfo = ArenaMgr.finalInfoCtrl:GetFinalInfo()    
    self.lbl_not_start:SetVisible(0==self.finalInfo.stage)
    self.lbl_time:SetVisible(0~=self.finalInfo.stage)
    self.prog_timer:SetVisible(0~=self.finalInfo.stage)
    if self.finalInfo.stage > 0 and self.finalInfo.isStopStake then
        self.lbl_not_start:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage)..Utils.GetString("arena_kf_fight_finals_stage_7"))
        self.lbl_not_start:Show()
        self.lbl_time:Hide()
        self.prog_timer:Hide()
    end
    --
    local function RefreshUI(finalStakeInfo)
        self.finalStakeInfo = finalStakeInfo
        if self.finalStakeInfo then
            self:UpdateTimer()
            self.box:SetItemNum(#self.finalStakeInfo.stakeListEx)
        end
        --
        self.ui:Show()
    end
    self.finalStakeID = DoEvent.RequestEvent(Evt.Evt_Arena_Final_Stake_Info, RefreshUI)
end

function FinalGuessListView:Over()
    self.finalStakeInfo.stakeStopLeftTime_list = -1
    DoEvent.RemoveEvent(Evt.Evt_Arena_Final_Stake_Info, self.finalStakeID)
    DownloadMgr.DeleteAllDownload("FinalGuessListView")
    self.super.Over(self)
end

function FinalGuessListView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.finalStakeInfo.stakeListEx[index]

    local btn 		  = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local bg_result   = wolf.UnitUIMgr:GetUINode(btn, "bg_result")
    local rich_result = wolf.UnitUIMgr:GetUINode(bg_result, "rich_result")
    local guess_result = wolf.UnitUIMgr:GetUINode(btn, "guess_result")
    bg_result:SetVisible(false and data.stakeState>0)
    local result = ""
    if data.stakeState~=-1 then
        local str = ""
        if data.stakeState == 1 then
            str = "arena_kf_fight_finals_guess_win"
            result = "arena_kf_fight_finals_guess_success"
        elseif data.stakeState == 2 then
            str = "arena_kf_fight_finals_guess_fail"
            result = "arena_kf_fight_finals_guess_fail"
        elseif data.stakeState == -2 then
            result = "arena_kf_fight_finals_guess_none"
        elseif data.stakeState == 0 then
            result = Utils.GenerateHtmlStr({"arena_kf_fight_finals_guess_detail_already", "new_special2", 31})
        end
        rich_result:SetTextStr(str)
    end
    guess_result:SetTextStr(result)

    for _, v in ipairs({"att", "def"}) do
    	local player  = wolf.UnitUIMgr:GetUINode(btn, "player_"..v)
    	local score   = wolf.UnitUIMgr:GetUINode(player, "score")
    	local icon    = wolf.UnitUIMgr:GetUINode(player, "icon")
    	local name    = wolf.UnitUIMgr:GetUINode(player, "name")
    	local img_result = wolf.UnitUIMgr:GetUINode(player, "img_result")

        img_result:SetVisible(data.myStakeUniqueId~="" and data.myStakeUniqueId == data[v.."UniqueId"])
        name:SetTextStr(data[v.."PlayerName"])
        score:SetTextStr(data[v.."WinCount"])
        UIicon.SetItem(icon, (v=="att") and UIicon.KindomBattle_ReportSelf(data) or UIicon.KindomBattle_ReportVs(data))
        DownloadMgr.AddDownloadPic("FinalGuessListView", data[v.."Pic"], icon, (v=="att") and 1 or 2)
    end

    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.CloseView()
    	ArenaMgr.ShowGuessDetailView(data.groupId, self.callback)
    end)
end

function FinalGuessListView:UpdateTimer()
    if self.finalStakeInfo.stakeStopLeftTime_list ~= -1 and self.finalInfo.stage > 0 then
        local leftTime = self.finalStakeInfo.stakeStopLeftTime_list
        if leftTime >= 0 then
            self.prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_timer:SetProgressTime(3600*24)
            self.prog_timer:SetMaxNum(3600*24*1000)
            self.prog_timer:SetCurNum(leftTime, true)
            self.prog_timer:SetCurNum(0, false)
            --
            local function TimerOver()
                self.lbl_not_start:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage)..Utils.GetString("arena_kf_fight_finals_stage_7"))
                self.lbl_not_start:Show()
                self.lbl_time:Hide()
                self.prog_timer:Hide()
            end
            self.prog_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
        end
        self.finalStakeInfo.stakeStopLeftTime_list = -1
    end 
end

function FinalGuessListView:GetRule()
    local firstSection = {}
    local secondSection = {}
    local pre_fix = "arena_kf_final_guess_rule_"
    for i = 1, 5 do  
        local str_rule = Utils.GetString(pre_fix .. i)  
        local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), "new_common_24", 24})
        local second = Utils.GenerateHtmlStr({str_rule, "new_common_24", 24})
        table.insert(firstSection, first)
        table.insert(secondSection, second)
    end
    return firstSection, secondSection
end

return FinalGuessListView