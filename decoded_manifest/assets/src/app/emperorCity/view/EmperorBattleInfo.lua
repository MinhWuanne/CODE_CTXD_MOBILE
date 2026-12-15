local EmperorBattleInfo = class("EmperorBattleInfo", require("src.app.common.view.UIDialogNew"))

--battle
function EmperorBattleInfo:ctor()
    self.super.ctor(self, DialogType.black)

    self.battle = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.top_ui_root, "Layout_battle_info/Panel_battle")
    self.battle:Show()

    -- 自己的属性
    self.battle_self_name = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_self/panel/Label_name")
    self.battle_self_jue = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_self/panel/Label_jue")
    self.battle_self_pic = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_self/panel/Image_pic")
    self.battle_self_up = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_self/Image_up")
    self.battle_self_up:Hide()
    self.battle_self_add_power = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_self/Label_power")
    
    -- 对方属性
    self.battle_op_name = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_rival/panel/Label_name")
    self.battle_op_jue = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_rival/panel/Label_jue")
    self.battle_op_pic = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_rival/panel/Image_pic")
    self.battle_op_up = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_rival/Image_up")
    self.battle_op_up:Hide()
    self.battle_op_add_power = wolf.UnitUIMgr:GetUINode(self.battle, "Image_info_rival/Label_power")
    
    self.battle_ch_bt = wolf.UnitUIMgr:GetUINode(self.battle, "button")
    local function PushButtonClick()
        self:BattleButton()
    end
    self.pushButtonNormal = wolf.UnitUIMgr:GetUINode(self.battle_ch_bt, "PushButton_ch")
    self.pushButtonNormal:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PushButtonClick)
    local pushButtonNormal2 = wolf.UnitUIMgr:GetUINode(self.battle_ch_bt, "panel/PushButton_ch")
    pushButtonNormal2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PushButtonClick)
    local pushButtonQuick = wolf.UnitUIMgr:GetUINode(self.battle_ch_bt, "panel/PushButton_quick")
    pushButtonQuick:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:BattleButtonQuick() end)

    self.battle_ch_label = wolf.UnitUIMgr:GetUINode(self.battle, "Label_ch")

    self.back_to_challenge = true
end

function EmperorBattleInfo:Start(rivialIndex)
    self.super.Start(self, self.battle, "", false, true, true, nil, function() self:BattleCancel() end)

    self:ShowBattleInfo(rivialIndex)
end

function EmperorBattleInfo:ShowOver()
    GuideMgr.CheckShow()
end

function EmperorBattleInfo:Over()
    self.battle:Hide()

    self.super.Over(self)
end

function EmperorBattleInfo:ShowBattleInfo(rivialIndex)
    -- 数据
    local selfInfo = EmperorCityMgr.self_info
    local selfName = selfInfo.name
    local selfLevel = selfInfo.level
    local selfFightPower = selfInfo.fightPower
    local selfJue = wolf.TranslateMgr:GetInstance():GetText("emperor_jue_" .. selfInfo.jue)
    local rivialInfo = EmperorCityMgr.match_info.rivals[rivialIndex]
    local rivialName = rivialInfo.name
    local rivialLevel = rivialInfo.level
    local rivialFightPower = rivialInfo.fightPower
    local rivialJue = wolf.TranslateMgr:GetInstance():GetText("emperor_jue_" .. rivialInfo.jue)

    -- 获得最终的战力
    selfFightPower = math.floor(selfFightPower)
    rivialFightPower = math.floor(rivialFightPower)
    
    -- 设置UI
    local selfJueInfo = Utils.GenerateHtmlStr({"emperor_rule_info_5", "new_zhanli", 18}, {selfFightPower, "new_common", 18})
    local rivialJueInfo = Utils.GenerateHtmlStr({"emperor_rule_info_5", "new_zhanli", 18}, {rivialFightPower, "new_common", 18})
    self.battle_self_add_power:SetTextStr(selfJueInfo)
    self.battle_op_add_power:SetTextStr(rivialJueInfo)
    
    if selfFightPower > rivialFightPower then
        self.battle_self_up:Show()
        self.battle_op_up:Hide()
    elseif selfFightPower < rivialFightPower then
        self.battle_self_up:Hide()
        self.battle_op_up:Show()
    else
        self.battle_self_up:Hide()
        self.battle_op_up:Hide()
    end

    self.battle_self_name:SetTextStr(selfName .. " " .. selfLevel .. wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_7"))
    self.battle_self_jue:SetTextStr(selfJue)
    UIicon.SetItem(self.battle_self_pic, UIicon.Emperor_ReportHero(selfInfo))
    self.battle_op_name:SetTextStr(rivialName .. " " .. rivialLevel .. wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_7"))
    self.battle_op_jue:SetTextStr(rivialJue)
    UIicon.SetItem(self.battle_op_pic, UIicon.Emperor_ReportHero(rivialInfo))

    --判断是否可以挑战
    local selfOfficialLevel = selfInfo.officialLevel
    local rivialOfficialLevel = EmperorCityMgr.building_info[EmperorCityMgr.touch_index].officialLevel
    if rivialInfo.canChallenge then
        self.battle_ch_bt:Show()
        self.battle_ch_label:Hide()
        EmperorCityMgr.rivial_officialId = rivialInfo.officialId
        EmperorCityMgr.rivial_name = rivialInfo.name
        -- 判断品级是否比自己高
        if selfOfficialLevel > rivialOfficialLevel or 0 == selfOfficialLevel then
            self.battle_ch_bt:SetIndex(0)
        else
            self.battle_ch_bt:SetIndex(1)
        end
    else
        self.battle_ch_bt:Hide()
        self.battle_ch_label:Show()
        if selfOfficialLevel == rivialOfficialLevel then
            local warningStr = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_for_self")
            self.battle_ch_label:SetTextStr(warningStr)
        else
            local temStr = EmperorCityMgr.GetBeforeOfficial(EmperorCityMgr.touch_index)
            local warningStr = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_4") .. temStr .. wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_5")
            self.battle_ch_label:SetTextStr(warningStr)
        end
    end
end

-- 特效和动画
function EmperorBattleInfo:BattleButton()
    local function GoToChallenge()
        PageMgr.CloseView()
        --EmperorCityMgr.Challenge()
    end
    
    if EmperorCityMgr.self_info.times <= 0 then
        MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_2"))
    else
        self.back_to_challenge = false
        GoToChallenge()
    end
end

-- 快速战斗
function EmperorBattleInfo:BattleButtonQuick()
    local function GoToChallenge()
        PageMgr.CloseView()
        --EmperorCityMgr.QuickChallenge()
    end
    
    self.back_to_challenge = false
    GoToChallenge()
end

-- 取消挑战，退出
function EmperorBattleInfo:BattleCancel()
    if self.back_to_challenge then
        EmperorCityMgr.ShowChallenge()
    end
end

function EmperorBattleInfo:GetBtlBtn()
    return self.pushButtonNormal
end

return EmperorBattleInfo
