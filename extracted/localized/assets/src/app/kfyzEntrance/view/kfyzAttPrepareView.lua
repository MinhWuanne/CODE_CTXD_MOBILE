local kfyzAttPrepareView = class("kfyzAttPrepareView", require "src.app.common.view.UIDialogNew")

function kfyzAttPrepareView:ctor(ui)
    self.ui = ui

    self.selectNum = 0
    self.crowdInfo = nil

    self.ruleIntro = nil

    self.btn_confirm    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_confirm")
    self.lbl_cost       = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cost")
    self.lbl_day_donate = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_day_donate")
    self.lbl_person_cnt = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_person_cnt")
    self.lbl_free_cnt   = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_free_cnt")
    self.scroll_person  = wolf.UnitUIMgr:GetUINode(self.ui, "bar_person/scroll")
    self.bar_person     = wolf.UnitUIMgr:GetUINode(self.ui, "bar_person/prog_bar")
    self.bar_nation     = wolf.UnitUIMgr:GetUINode(self.ui, "bar_nation/bar")
    self.rich_nation_hy = wolf.UnitUIMgr:GetUINode(self.ui, "rich_nation_hy")
    self.page_rule      = wolf.UnitUIMgr:GetUINode(self.ui, "page_rule")
    --
    UIbtn.MakeBtn(self.btn_confirm, "kfyz_entrance_info_38", function()
        self:ConfirmDonate()
    end)
    self.scroll_person:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, function(event)
        self:OnScroll(event)
    end)
    --
    self.super.ctor(self, DialogType.tishi)
end

function kfyzAttPrepareView:Start()
    self:UpdateRule()

    self:GetCrowdDuplication()

    self.super.Start(self, self.ui, "kfyz_entrance_info_32")
end

function kfyzAttPrepareView:Over()
    if self.ruleIntro then
        self.ruleIntro:Over()
        self.ruleIntro = nil
    end
    self.super.Over(self)
end

function kfyzAttPrepareView:UpdateUI()
    self.lbl_day_donate:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_35"), self.crowdInfo.num..'/'..self.crowdInfo.maxNum))
    self.lbl_free_cnt:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_36"), self.crowdInfo.freeDuplicationTimes))
    --
    self:UpdateNationCrowd()
    self:UpdatePersonCrowd()
    self:UpdateRule()
end

function kfyzAttPrepareView:UpdateNationCrowd()
    self.rich_nation_hy:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_33"), self.crowdInfo.nationNum..'/'..self.crowdInfo.maxNationNum))
    self.bar_nation:SetPercentage(self.crowdInfo.nationNum/self.crowdInfo.maxNationNum, true)
end

function kfyzAttPrepareView:UpdatePersonCrowd()
    if self.selectNum <= self.crowdInfo.freeDuplicationTimes then
        self.lbl_cost:SetTextStr(0)
    else
        self.lbl_cost:SetTextStr((self.selectNum-self.crowdInfo.freeDuplicationTimes)*WTag.VISION_PRICE)
    end
    self.lbl_person_cnt:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_34"), self.selectNum..'/'..(self.crowdInfo.maxNum-self.crowdInfo.num)))
    if self.crowdInfo.maxNum <= self.crowdInfo.num then
        self.scroll_person:UIForbid()
        UIbtn.ForbidBtn(self.btn_confirm)
        self.bar_person:SetPercentage(1)
        self.scroll_person:SetPercentage(1)
    else
        self.scroll_person:UIActive()
        UIbtn.ActiveBtn(self.btn_confirm)
        self.bar_person:SetPercentage(self.selectNum/(self.crowdInfo.maxNum-self.crowdInfo.num))
        self.scroll_person:SetPercentage(self.selectNum/(self.crowdInfo.maxNum-self.crowdInfo.num))
    end
end

function kfyzAttPrepareView:OnScroll(event)
    local percentage = event:GetData_float()
    self.bar_person:SetPercentage(percentage)
    self.selectNum = math.floor(percentage * (self.crowdInfo.maxNum-self.crowdInfo.num))
    self:UpdatePersonCrowd()
end

function kfyzAttPrepareView:UpdateRule()
    self.page_rule:ClearPage()
    local firstSection, secondSection = UIHelper.GetRule("kfyz_entrance_yz_right_", 4, "new_common2", 24)
    self.ruleIntro = require("src.app.hero.view.CommonRuleIntro").new()
    self.ruleIntro:SetParams(0, 8)
    self.ruleIntro:Start(825, firstSection, secondSection)
    self.page_rule:AddPage(self.ruleIntro:GetNode())
end

function kfyzAttPrepareView:GetCrowdDuplication()
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.crowdInfo = recv_data.data
            self:UpdateUI()
        end
	end
    Network.Send_A("yz@getCrowdDuplication", {}, Recv)
end

function kfyzAttPrepareView:ConfirmDonate()
    if self.selectNum > 0 then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.crowdInfo = recv_data.data
                self.selectNum = 0
                self:UpdateUI()
            end
        end
        Network.Send_A("yz@crowdDuplication", {num = self.selectNum}, Recv)
    else
        MessageInfo.ShowMsgError("kfyz_entrance_info_37")
    end
end

return kfyzAttPrepareView