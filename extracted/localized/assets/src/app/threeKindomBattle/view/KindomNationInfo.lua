local KindomNationInfo = class("KindomNationInfo")

function KindomNationInfo:ctor(ui)
	self.ui = ui

	self.action = nil

	self.content_effect 	= wolf.UnitUIMgr:GetUINode(self.ui, "content_effect")
	self.content_effect_2 	= wolf.UnitUIMgr:GetUINode(self.ui, "content_effect_2")
	self.fly_effect 		= wolf.UnitUIMgr:GetUINode(self.ui, "fly_effect")
	self.left_time 			= wolf.UnitUIMgr:GetUINode(self.ui, "info/left_time")
	self.left_time_cd 		= wolf.UnitUIMgr:GetUINode(self.ui, "info/left_time_cd")
	self.rich_cd 			= wolf.UnitUIMgr:GetUINode(self.ui, "info/rich_cd")
    self.cd                 = wolf.UnitUIMgr:GetUINode(self.ui, "info/cd")
    self.lbl_score          = wolf.UnitUIMgr:GetUINode(self.ui, "info/bar/score")
    self.prog_bar           = wolf.UnitUIMgr:GetUINode(self.ui, "info/bar/prog_bar")
    --面板的隐藏和显示
    local con_btns = wolf.UnitUIMgr:GetUINode(self.ui, "bt")
    con_btns:SetIndex(0)
    local btn_1 = wolf.UnitUIMgr:GetUINode(con_btns, "panel_bt_1/bt")
    local btn_2 = wolf.UnitUIMgr:GetUINode(con_btns, "panel_bt_2/bt")
    local function ChildBt1Press()
        local function callback()
            con_btns:SetIndex(1)
        end
        self.action = DoAction.RunAction(self.ui, DoActionConfig.kindomBattlePanelHide, {}, {callback})
    end
    btn_1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChildBt1Press)
    local function ChildBt2Press()
        local function callback()
            con_btns:SetIndex(0)
        end
        self.action = DoAction.RunAction(self.ui, DoActionConfig.kindomBattlePanelShow, {}, {callback})
    end
    btn_2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChildBt2Press)

    self.ui:Hide()
end

function KindomNationInfo:Start(groupInfo)
    self:UpdateUI(groupInfo)
    self.ui:Show()
end

function KindomNationInfo:Over()
	if self.action then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
		self.action = nil
	end
	self.ui:Hide()
end

function KindomNationInfo:UpdateUI(groupInfo)
    for k, nt in ipairs({"wei", "shu", "wu"}) do
        local bar = wolf.UnitUIMgr:GetUINode(self.ui, string.format("bar_%s/bar", nt))
        local num = wolf.UnitUIMgr:GetUINode(self.ui, string.format("%s_num", nt))
        bar:SetPercentage(groupInfo.groups[tostring(k)].totalScore/ThreeKindomBattleMgr.Constant.ScoreBarMaxNum)
        num:SetTextStr(groupInfo.groups[tostring(k)].totalScore.."/"..ThreeKindomBattleMgr.Constant.ScoreBarMaxNum)
        local icon_force = wolf.UnitUIMgr:GetUINode(self.ui, "img_"..nt)
        Utils.GetNationAlias(icon_force, k)
    end

    self.prog_bar:SetPercentage(groupInfo.player.score/groupInfo.nextScore)

    --失败的反馈
    if BattleUIMgr.BattleUIExitCode.Failure == ThreeKindomBattleMgr.enter_code then
        wolf.UnitUIMgr:GetUINode(self.content_effect_2, "content"):SetTextStr("kindom_battle_info_17")
        self:ScoreShow(self.content_effect_2)
    end

    --个人积分动画
    if nil == ThreeKindomBattleMgr.push_contend then
        self.lbl_score:SetTextStr(groupInfo.player.score.."/"..groupInfo.nextScore)
    else
        local selfFrom = ThreeKindomBattleMgr.push_contend.from
        local selfTo = ThreeKindomBattleMgr.push_contend.to
        local countryFrom = ThreeKindomBattleMgr.push_contend.before
        local countryTo = ThreeKindomBattleMgr.push_contend.after
        --
        self.lbl_score:SetTextStr(selfFrom.."/"..groupInfo.nextScore)
        --
        local num = wolf.UnitUIMgr:GetUINode(self.ui, string.format("%s_num", Utils.GetForceName(PlayerData.force)))
        num:SetTextStr(countryFrom.."/"..ThreeKindomBattleMgr.Constant.ScoreBarMaxNum)
        --
        local function FlyEffectEnd()
            self:ScoreIncreaseEffect(self.lbl_score, selfFrom, selfTo, groupInfo.nextScore)
            --
            local num = wolf.UnitUIMgr:GetUINode(self.ui, string.format("%s_num", Utils.GetForceName(PlayerData.force)))
            self:ScoreIncreaseEffect(num, countryFrom, countryTo, ThreeKindomBattleMgr.Constant.ScoreBarMaxNum)
        end
        local function ContentEffectEnd()
            self:ScoreFlyEffect(self.fly_effect, cc.pSub(self.lbl_score:GetWorldPos(), cc.p(0, self.lbl_score:GetSize().y)), FlyEffectEnd)
        end
        local msg_data = {
            wolf.TranslateMgr:GetInstance():GetText("kindom_battle_info_12"),
            "+" .. (selfTo - selfFrom), 
            wolf.TranslateMgr:GetInstance():GetText("kindom_battle_info_13"),
            "+" .. (countryTo - countryFrom)
        }
        for i = 1, 4 do
            wolf.UnitUIMgr:GetUINode(self.content_effect, "content" .. i):SetTextStr(msg_data[i])
        end
        self:ScoreShow(self.content_effect, ContentEffectEnd)
    end

    --获得剩余次数，服务器传过来的是打过的次数
    local leftTimes = groupInfo.maxTimes - groupInfo.times
    self.left_time:SetTextStr(leftTimes .. "/" .. groupInfo.maxTimes)
    self.left_time:SetTextTemplate((0==leftTimes) and "new_red" or "new_content")
    self.left_time_cd:SetProgressTime(math.abs(groupInfo.remainTime) / 1000)
    self.left_time_cd:SetMaxNum(math.abs(groupInfo.remainTime))
    self.left_time_cd:SetCurNum(0, false)
    local function CdTimeEnd()
        self.left_time_cd:Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "info/info_5"):Hide()
    end
    self.left_time_cd:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, CdTimeEnd)
    if 0 == leftTimes or groupInfo.remainTime == 0 then
        CdTimeEnd()
    else
        self.left_time_cd:Show()
        wolf.UnitUIMgr:GetUINode(self.ui, "info/info_5"):Show()
    end

    --奖励时间
    -- self.cd = wolf.UnitUIMgr:CreateUITemplate("ui_progresstimer")
    if groupInfo.claimTime > 0 then
        self.cd:SetProgressTime(groupInfo.claimTime/1000)
    end
    self.cd:SetMaxNum(groupInfo.claimTime)
    self.cd:SetCurNum(groupInfo.claimTime, true)
    self.cd:SetCurNum(0, false)
    --
    self.rich_cd:GetRichText():GetCustomElementAt(0):SetNode(self.cd)
    self.rich_cd:GetRichText():Format()
end

--积分飞过的特效
function KindomNationInfo:ScoreFlyEffect(ui, desPos, callback)
    ui:Show()
    local originPos = cc.p(wolf.SystemData:GetScreenW() / 2, wolf.SystemData:GetScreenH() / 2)
    ui:SetWorldPos(originPos)
    local flyTime = 0.65
    local moveTo = wolf.DoMoveBy:Create(flyTime, cc.pSub(desPos, originPos))
    local function MoveToEnd()
        ui:Hide()
        callback()
    end
    moveTo:AddEventLua(Evt.Evt_Core_DoAction_Over, MoveToEnd)
    ui:RunAction(moveTo)
end

--积分增长特效
function KindomNationInfo:ScoreIncreaseEffect(ui, lastScore, currentScore, maxScore)
    maxScore = maxScore or ""
    local part = 10
    local addPart = math.floor((currentScore - lastScore) / part)
    local timer_id = nil
    local function ScoreIncrease()
        if nil == ThreeKindomBattleMgr.active then
            wolf.TimerMgr:GetInstance():RemoveTimer(timer_id)
            return
        end
        lastScore = lastScore + addPart
        if addPart > 0 and lastScore >= currentScore then
            ui:SetTextStr(currentScore.."/"..maxScore)
            wolf.TimerMgr:GetInstance():RemoveTimer(timer_id)
        elseif addPart < 0 and lastScore <= currentScore then
            ui:SetTextStr(currentScore.."/"..maxScore)
            wolf.TimerMgr:GetInstance():RemoveTimer(timer_id)
        else
            ui:SetTextStr(lastScore.."/"..maxScore)
        end
    end
    
    ui:SetTextStr(lastScore.."/"..maxScore)
    timer_id = wolf.TimerMgr:GetInstance():CreateTimer(ScoreIncrease, 0.1, false)
end

--字体飘出的特效
function KindomNationInfo:ScoreShow(node, callback)
    node:Show()
    local fadeInTime = 0.5
    local fadeOutTime = 0.5
    local delayTime = 1.5
    local alpha = wolf.DoAlpha:Create(0)
    local fadeIn = wolf.DoFadeIn:Create(fadeInTime)
    local delay = wolf.DoDelayTime:Create(delayTime)
    local fadeOut = wolf.DoFadeOut:Create(fadeOutTime)
    local sequence = wolf.DoSequence:Create(alpha, fadeIn, delay, fadeOut)
    local function SequenceEnd()
        node:Hide()
        if nil ~= callback then
            callback()
        end
    end
    sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, SequenceEnd)
    node:RunAction(sequence)
end

return KindomNationInfo