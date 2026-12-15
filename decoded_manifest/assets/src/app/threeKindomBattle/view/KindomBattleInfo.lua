local KindomBattleInfo = class("KindomBattleInfo")

--战斗信息
function KindomBattleInfo:ctor(ui)
    self.ui = ui
    self.ui:Show()

    self.panel_self_info = nil

    self.modal, self.btn = Utils.AddModal(self.ui, 200)
    self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
    --
    self.ui:Hide()
end

function KindomBattleInfo:Start(groupInfo, forceId, unitId, panel_self_info)
    self.panel_self_info = panel_self_info
    self:ShowChallengeDialog(groupInfo, forceId, unitId)
    --
    self.ui:Show()
end

function KindomBattleInfo:Over()
    local cd = wolf.UnitUIMgr:GetUINode(self.ui, "cd")
    cd:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    if self.modal then
        Utils.RemoveModal(self.modal)
        self.modal = nil
    end
    if self.ui then
        self.ui:Hide()
        self.ui = nil
    end
    DownloadMgr.DeleteAllDownload("KindomBattleInfo")
end

--弹出框
function KindomBattleInfo:ShowChallengeDialog(groupInfo, forceId, unitId)
    if nil == self.ui then return end

    self.ui:Show()

    local unitInfo = ThreeKindomBattleMgr.GetUnitInfo(forceId, unitId)

    local function SetUnitInfo(ui, info, isSelf)
        wolf.UnitUIMgr:GetUINode(ui, "panel/Label_name"):SetTextStr(info.name .. " " .. info.level .. wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_7"))
        UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "panel/Image_pic"), UIicon.RolePics(info))
        DownloadMgr.AddDownloadPic("KindomBattleInfo", info.pic, wolf.UnitUIMgr:GetUINode(ui, "panel/Image_pic"), isSelf and 1 or 2)
        local blood = wolf.UnitUIMgr:GetUINode(ui, "panel/blood/bar_blood")
        blood:SetMaxNum(info.maxHp)
        blood:SetCurNum(info.hp)
        wolf.UnitUIMgr:GetUINode(ui, "panel/power"):SetTextStr(string.format(Utils.GetString("kindom_battle_dialogbox_info_26"), Utils.NumberFormat(info.fightPower)))
    end

    local palyerInfo = groupInfo.player
    SetUnitInfo(wolf.UnitUIMgr:GetUINode(self.ui, "Image_info_self"), palyerInfo, true)
    SetUnitInfo(wolf.UnitUIMgr:GetUINode(self.ui, "Image_info_rival"), unitInfo, false)

    local rich_multi = wolf.UnitUIMgr:GetUINode(self.ui, "rich_multi")
    rich_multi:SetVisible(unitInfo.multiplication > 1)
    if unitInfo.multiplication > 1 then
        rich_multi:SetTextStr(Utils.GenerateOtherHtmlStr(
                string.format(Utils.GetString("kindom_battle_info_23"), unitInfo.multiplication),
                {temp="new_common", size=24},
                {temp="new_ts1", size=24},
                {temp="new_common", size=24}
            ))
    end
    rich_multi:SetVisible(false)
    
    local finalRichText = Utils.GenerateHtmlStr({"kindom_battle_dialogbox_info_3_2", "new_common_24"},
                                                {"+" .. unitInfo.diff .. "   " , "new_ts2", 24},
                                                {"kindom_battle_dialogbox_info_4", "new_common_24"},
                                                {"+" .. unitInfo.diff, "new_ts2", 24})
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_obtain/richtext"):SetTextStr(finalRichText)

    -- reward
    local icon_reward = wolf.UnitUIMgr:GetUINode(self.ui, "panel_reward/icon_reward")
    UIicon.SetItem(icon_reward, UIicon.KindomBattle_Reward(unitInfo.rewardDo))

    --cd
    local cdEnd = false
    local function CdTimeEnd()
        wolf.UnitUIMgr:GetUINode(self.ui, "cd"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_self_info, "info/left_time_cd"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_self_info, "info/info_5"):Hide()
        cdEnd = true
    end
    local main_cd = wolf.UnitUIMgr:GetUINode(self.panel_self_info, "info/left_time_cd") --主界面CD
    if main_cd:IsVisible() then
        local cd = wolf.UnitUIMgr:GetUINode(self.ui, "cd")
        cd:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        cd:SetProgressTime(math.abs(groupInfo.remainTime) / 1000)
        cd:SetMaxNum(math.abs(groupInfo.remainTime))
        cd:SetCurNum(main_cd:GetMaxNum() * main_cd:GetPercentage(), true)
        cd:SetCurNum(0, false)
        cd:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, CdTimeEnd)
    else
        CdTimeEnd()
    end

    --点击挑战按钮的回调
    local pressedChallenge = false --防止用户多次点击
    local function ChallengeCallback()
        --次数已经用完
        if groupInfo.times == groupInfo.maxTimes then
            MessageInfo.ShowMsgError("kindom_battle_dialogbox_info_7")
        elseif false == cdEnd then
            --清除CD时间
            local function ClearCd()
                ThreeKindomBattleMgr.ClearCd(CdTimeEnd)
            end
            ThreeKindomBattleMgr.ShowClearCdUI(groupInfo.cdCost, ClearCd)
        else
            if false == pressedChallenge then
                pressedChallenge = true
                local function GoToChallenge()
                    PageMgr.CloseView()
                    ThreeKindomBattleMgr.ChangeBattle(forceId, unitId - 1)
                end
                GoToChallenge()
            end
        end
    end
    local battle_ch_bt = wolf.UnitUIMgr:GetUINode(self.ui, "PushButton_ch")
    battle_ch_bt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ChallengeCallback)
end

return KindomBattleInfo