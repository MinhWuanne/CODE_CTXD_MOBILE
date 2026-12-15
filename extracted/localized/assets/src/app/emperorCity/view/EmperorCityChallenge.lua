local EmperorCityChallenge = class("EmperorCityChallenge", require("src.app.common.view.UIDialogNew"))

--challenge
function EmperorCityChallenge:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.match_pay = {payType = {}, payNum = {}}
    self.match_list = {}
    self.match_only_one = nil
    --记录的是之前的位置
    self.match_only_one_pos = nil
    --新的位置
    self.match_only_one_new_pos = {}
    --记录挑战信息
    self.match_info = nil
    
    self.challenge = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.top_ui_root, "Layout_challenge")
    self.challenge:Hide()
    self.battle_ch_label = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Label_ch")

    local changeButton = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/PushButton_change")
    local priButton = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/PushButton_pri")

    local officialLevel =  EmperorCityMgr.building_info[EmperorCityMgr.touch_index].officialLevel
    if officialLevel <= 9 then -- 从国王到辅三品, 不需要换一批按钮
        changeButton:Hide()
    else
        changeButton:Show()
    end
    
    local function ShowChallengeCallback()
        self:RefreshChallenge()
    end
    changeButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() EmperorCityMgr.ShowChallenge(ShowChallengeCallback) end)
    local function PriButton2()
        EmperorCityMgr.ShowPrivilege(officialLevel)
    end
    priButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PriButton2)
    self.match_label_grade = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Label_grade")
    local match_image_coin = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Panel_sal/Image_coin")
    local match_label_coin = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Panel_sal/Image_coin/Label_coin")
    local match_image_yuanbao = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Panel_sal/Image_yuanbao")
    local match_label_yuanbao = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Panel_sal/Image_yuanbao/Label_yuanbao")
    table.insert(self.match_pay.payType, 1, match_image_coin)
    table.insert(self.match_pay.payNum, 1, match_label_coin)
    table.insert(self.match_pay.payType, 2, match_image_yuanbao)
    table.insert(self.match_pay.payNum, 2, match_label_yuanbao)
    for i = 1, 4 do
        local temMatch = wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge/Panel_match/Panel_match_" .. i)
        table.insert(self.match_list, i, temMatch)
        if 3 == i then
            self.match_only_one = temMatch
            self.match_only_one_pos = temMatch:GetLocalPos()
        end
    end
    self.match_only_one_new_pos.x = (self.match_list[2]:GetLocalPos().x + self.match_list[3]:GetLocalPos().x) / 2
    self.match_only_one_new_pos.y = self.match_list[2]:GetLocalPos().y
    self.match_only_one_new_pos = cc.p(self.match_only_one_new_pos.x, self.match_only_one_new_pos.y)

    -- 60级之后快速挑战
    self.qucik_limit = (ValueModify.GetValue(ValueModify.type.player_lv) > 60)
end

function EmperorCityChallenge:Start()
    self.super.Start(self, wolf.UnitUIMgr:GetUINode(self.challenge, "Panel_challenge"), "emperor_bat_challenge", true, true, false)
    self:RefreshChallenge()
    GuideMgr.CheckShow()
end

function EmperorCityChallenge:Over()
    self.match_only_one:SetLocalPos(self.match_only_one_pos)

    self.challenge:Hide()

    self.super.Over(self)
end

function EmperorCityChallenge:ShowOver()
    GuideMgr.CheckShow()
end

function EmperorCityChallenge:OnHideOver()
    if self.match_info ~= nil then
        if self.match_is_quick == true then
            if self.qucik_limit == false then
                EmperorCityMgr.QuickChallenge(self.match_info.officialId, self.match_info.name)
            end
        else
            EmperorCityMgr.Challenge(self.match_info.officialId, self.match_info.name)
        end
    end
end

function EmperorCityChallenge:RefreshChallenge()
    local isVisible = self.challenge:IsVisible()

    self.challenge:Show()

    local buildingInfo = EmperorCityMgr.building_info
    local index = EmperorCityMgr.touch_index
    --local gradeLabel = wolf.TranslateMgr:GetInstance():GetText("emperor_grade_" .. buildingInfo[index]["officialLevel"])
    local gradeLabel = wolf.TranslateMgr:GetInstance():GetText("emperor_grade_left")
    gradeLabel = gradeLabel .. buildingInfo[index]["frontName"]
    gradeLabel = gradeLabel .. wolf.TranslateMgr:GetInstance():GetText("emperor_grade_right")
    local rankLabel = buildingInfo[index]["officialName"]
    self.match_label_grade:SetTextStr(gradeLabel .. "  " .. rankLabel)

    for index, data in ipairs(EmperorCityMgr.match_info.pay) do
        UIicon.SetIcon(self.match_pay.payType[index], data.type)
        self.match_pay.payNum[index]:SetTextStr(data.num)
    end

    if isVisible then
        self:PlayRivialHide()
    else
        self:ShowRivialInfo()
    end
end

--消失的动画
function EmperorCityChallenge:PlayRivialHide()
    for _, matchInfo in ipairs(self.match_list) do
        if matchInfo:IsVisible() then
            local label_fight = wolf.UnitUIMgr:GetUINode(matchInfo, "Label_fight")
            local label_name = wolf.UnitUIMgr:GetUINode(matchInfo, "Label_name")
            local bg = wolf.UnitUIMgr:GetUINode(matchInfo, "Image_bg")
            local pic = wolf.UnitUIMgr:GetUINode(matchInfo, "Image_pic")
            label_fight:Hide()
            label_name:Hide()
            bg:Hide()
            pic:PlayHide()
            local function HideAnimOver()
                pic:Hide()
                --准备数据
                self:ShowRivialInfo()
            end 
            pic:AddEventLua(Evt.Evt_Core_UI_Hide_Over, HideAnimOver)
        end
    end
end

function EmperorCityChallenge:PlayRivialShow()
    for _, matchInfo in ipairs(self.match_list) do
        if matchInfo:IsVisible() then
            local label_fight = wolf.UnitUIMgr:GetUINode(matchInfo, "Label_fight")
            local label_name = wolf.UnitUIMgr:GetUINode(matchInfo, "Label_name")
            local bg = wolf.UnitUIMgr:GetUINode(matchInfo, "Image_bg")
            local pic = wolf.UnitUIMgr:GetUINode(matchInfo, "Image_pic")
            label_fight:Hide()
            label_name:Hide()
            bg:Hide()
            pic:Hide()
            pic:PlayShow()
            local function ShowAnimOver()
                label_fight:Show()
                label_name:Show()
                bg:Show()
                pic:Show()
            end 
            pic:AddEventLua(Evt.Evt_Core_UI_Show_Over, ShowAnimOver)
        end
    end
end

function EmperorCityChallenge:ShowRivialInfo()
    local function SetMatchUI(matchInfo, data)
        matchInfo:Show()
        local label_fight = wolf.UnitUIMgr:GetUINode(matchInfo, "Label_fight/Label_fight")
        local label_name = wolf.UnitUIMgr:GetUINode(matchInfo, "Label_name")
        local pic = wolf.UnitUIMgr:GetUINode(matchInfo, "Image_pic")
        local Panel_btn = wolf.UnitUIMgr:GetUINode(matchInfo, "Panel_btn")
        label_fight:SetTextStr(Utils.NumberFormat(data.fightPower))
        label_name:SetTextStr(data.name)
        pic:SetImageFileInfo("Data/Art/Action/role/hero_big/" .. data.pic .. ".action")
        pic:SetImageInfo("idle_5")

        local button_c = wolf.UnitUIMgr:GetUINode(matchInfo, "btn_chanllenge")
        local button1c = wolf.UnitUIMgr:GetUINode(matchInfo, "Panel_btn/pannel_1/btn_c")
        local button2c = wolf.UnitUIMgr:GetUINode(matchInfo, "Panel_btn/pannel_2/btn_c")
        local button2f = wolf.UnitUIMgr:GetUINode(matchInfo, "Panel_btn/pannel_2/btn_f")
        button_c:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        button1c:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        button2c:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        button2f:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)

        local selfOfficialLevel = EmperorCityMgr.self_info.officialLevel
        local rivialOfficialLevel = EmperorCityMgr.building_info[EmperorCityMgr.touch_index].officialLevel
        if data.canChallenge then
            local function PressChallenge()
                local rivialInfo = EmperorCityMgr.match_info.rivals[i]
                if EmperorCityMgr.self_info.times <= 0 then
                    MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_2"))
                else
                    self.match_info = data
                    self.match_is_quick = false

                    PageMgr.CloseView()
                end
            end
            local function PressFastChallenge()
                self.match_info = data
                self.match_is_quick = true

                if self.qucik_limit == false then
                    PageMgr.CloseView()
                else
                    EmperorCityMgr.QuickChallenge(self.match_info.officialId, self.match_info.name)
                end
            end
            button_c:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PressChallenge)
            button1c:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PressChallenge)
            button2c:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PressChallenge)
            button2f:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PressFastChallenge)

            Panel_btn:Show()
            -- 判断品级是否比自己高
            if selfOfficialLevel > rivialOfficialLevel or 0 == selfOfficialLevel then
                Panel_btn:SetIndex(0)
            else
                Panel_btn:SetIndex(1)
            end

            return true
        else
            local function PressChallenge()
                if EmperorCityMgr.self_info.officialLevel == rivialOfficialLevel then
                    MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("emperor_bt_for_self"))
                else
                    MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("emperor_can_not_challenge"))
                end
            end
            button_c:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PressChallenge)

            Panel_btn:Hide()

            return false
        end
    end
    
    --显示挑战的对手信息
    local canChallenge = false
    for index = 1, 4 do
        local matchInfo = self.match_list[index]
        --只有一个人
        if 1 == #EmperorCityMgr.match_info.rivals then
            if matchInfo == self.match_only_one then
                local data = EmperorCityMgr.match_info.rivals[1]
                if SetMatchUI(matchInfo, data) then
                    canChallenge = true
                end
                matchInfo:SetLocalPos(self.match_only_one_new_pos)
            else
                matchInfo:Hide()
            end
        -- 俩个人的情况
        elseif 2 == #EmperorCityMgr.match_info.rivals then
            if 2 == index or 3 == index then
                local data = EmperorCityMgr.match_info.rivals[index - 1]
                if SetMatchUI(matchInfo, data) then
                    canChallenge = true
                end
            else
                matchInfo:Hide()
            end
        -- 四个人的情况
        else
            local data = EmperorCityMgr.match_info.rivals[index]
            if nil ~= data then
                if SetMatchUI(matchInfo, data) then
                    canChallenge = true
                end
                if matchInfo == self.match_only_one then
                    matchInfo:SetLocalPos(self.match_only_one_pos)
                end 
            end
        end
    end

    if canChallenge == false then
        self.battle_ch_label:Show()
        if EmperorCityMgr.self_info.officialLevel == EmperorCityMgr.building_info[EmperorCityMgr.touch_index].officialLevel then
            local warningStr = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_for_self")
            self.battle_ch_label:SetTextStr(warningStr)
        else
            local temStr = EmperorCityMgr.GetBeforeOfficial(EmperorCityMgr.touch_index)
            local warningStr = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_4") .. temStr .. wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_5")
            if ProductLine.UseNation == "Japan" then
                warningStr = temStr .. wolf.TranslateMgr:GetInstance():GetText("emperor_bt_warning_4")
            end
            self.battle_ch_label:SetTextStr(warningStr)
        end
    else
        self.battle_ch_label:Hide()
    end

    self:PlayRivialShow()
end

function EmperorCityChallenge:GetChallengeBtn()
    return wolf.UnitUIMgr:GetUINode(self.match_only_one, "btn_chanllenge")
end

return EmperorCityChallenge
