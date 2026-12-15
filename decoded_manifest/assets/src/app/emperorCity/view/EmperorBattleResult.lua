local EmperorBattleResult = class("EmperorBattleResult", require("src.app.common.view.UIDialogNew"))

--battle result
function EmperorBattleResult:ctor()
    self.super.ctor(self, DialogType.black)

    self.result = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.top_ui_root, "Layout_battle_result/Panel_result")
    self.result:Show()

    self.result_self_win = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_self/win_lose")
    self.result_self_up = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_self/Image_up")
    self.result_self_name = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_self/Label_name")
    self.result_self_pic = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_self/Image_pic")
    self.result_self_cards = {}
    for i = 1, 3 do
        local card = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_self/Emperor_avatar_" .. i)
        table.insert(self.result_self_cards, i, card)
    end

    self.result_op_win = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_rival/win_lose")
    self.result_op_up = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_rival/Image_up")
    self.result_op_name = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_rival/Label_name")
    self.result_op_pic = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_rival/Image_pic")
    self.result_op_cards = {}
    for i = 1, 3 do
        local card = wolf.UnitUIMgr:GetUINode(self.result, "Image_info_rival/Emperor_avatar_" .. i)
        table.insert(self.result_op_cards, i, card)
    end
end

function EmperorBattleResult:Start()
    self.super.Start(self, self.result, "", false, true, true)

    self:ShowBattleResult()
end

function EmperorBattleResult:Over()
    self.super.Over(self)

    self.result:Hide()
    --最后清空战斗结果
    EmperorCityMgr.battle_result = nil
    EmperorCityMgr.HideBattleResult()
end

--battle result
function EmperorBattleResult:ShowBattleResult()
    local isWin = EmperorCityMgr.battle_result.result.isWin
    
    if isWin then
        if nil ~= EmperorCityMgr.battle_result.result.attChange then
            self.result_self_up:Show()
            self.result_op_up:Show()
            self.result_self_up:SetIndex(0)
            self.result_op_up:SetIndex(1)
        else
            self.result_self_up:Hide()
            self.result_op_up:Hide()
        end
        self.result_self_win:SetIndex(0)
        self.result_op_win:SetIndex(1)
    else
        self.result_self_up:Hide()
        self.result_op_up:Hide()
        self.result_self_win:SetIndex(1)
        self.result_op_win:SetIndex(0)
    end

    -- 官品变化
    local attChange = ""
    local defChange = ""
    if nil ~= EmperorCityMgr.battle_result.result.attChange then 
        attChange = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. EmperorCityMgr.battle_result.result.attChange)
        attChange = "   " .. attChange
    end
    if nil ~= EmperorCityMgr.battle_result.result.defChange then
        defChange = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. EmperorCityMgr.battle_result.result.defChange)
        defChange = "   " .. defChange
    end

    -- 个人信息
    local selfInfo = EmperorCityMgr.battle_result.result.attacker.playerInfo
    local selfCards = EmperorCityMgr.battle_result.result.attacker.generals
    
    local selfName = Utils.GenerateHtmlStr({selfInfo.name, "new_common", 20}, {attChange, "new_ts1", 20})
    self.result_self_name:SetTextStr(selfName)
    UIicon.SetItem(self.result_self_pic, UIicon.Emperor_ReportHero(selfInfo))
    for index, card in ipairs(self.result_self_cards) do
        if index > #selfCards then
            card:Hide()
        else
            card:Show()
            local cardName = wolf.UnitUIMgr:GetUINode(card, "name")
            local cardLv = wolf.UnitUIMgr:GetUINode(card, "level")
            local cardType = wolf.UnitUIMgr:GetUINode(card, "label")
            local cardImage = wolf.UnitUIMgr:GetUINode(card, "icon")
            cardName:SetTextStr(selfCards[index][1].name)
            cardLv:SetTextStr(selfCards[index][1].level .. wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_7"))
            cardType:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_card_type_" .. index))
            UIicon.SetItem(cardImage, UIicon.Emperor_ReportHero(selfCards[index][1]))
        end
    end

    -- 对方信息
    local rivialInfo = EmperorCityMgr.battle_result.result.defender.playerInfo
    local rivialCards = EmperorCityMgr.battle_result.result.defender.generals
    
    local rivialName = Utils.GenerateHtmlStr({rivialInfo.name, "new_common", 20}, {defChange, "new_ts1", 20})
    self.result_op_name:SetTextStr(rivialName)
    UIicon.SetItem(self.result_op_pic, UIicon.Emperor_ReportHero(rivialInfo))
    for index, card in ipairs(self.result_op_cards) do
        if index > #rivialCards then
            card:Hide()
        else
            card:Show()
            local cardName = wolf.UnitUIMgr:GetUINode(card, "name")
            local cardLv = wolf.UnitUIMgr:GetUINode(card, "level")
            local cardType = wolf.UnitUIMgr:GetUINode(card, "label")
            local cardImage = wolf.UnitUIMgr:GetUINode(card, "icon")
            cardName:SetTextStr(rivialCards[index][1].name)
            cardLv:SetTextStr(rivialCards[index][1].level .. wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_7"))
            cardType:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_card_type_" .. index))
            UIicon.SetItem(cardImage, UIicon.Emperor_ReportHero(rivialCards[index][1]))
        end
    end
end

return EmperorBattleResult
