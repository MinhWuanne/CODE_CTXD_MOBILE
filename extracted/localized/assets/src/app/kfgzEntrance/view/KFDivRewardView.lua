local KFDivRewardView = class("KFDivRewardView", require "src.app.common.view.UIDialogNew")

function KFDivRewardView:ctor(ui)
	self.ui = ui

	self.box 	= wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.lbl_pt = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_pt")

	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxItem(evt)
	end)

    self.super.ctor(self, DialogType.tishi)
end

function KFDivRewardView:Start(callback)
	self.ruleInfo = KFGZEntranceMgr.ruleCtrl:GetKFRuleInfo()
	self.divisions = self.ruleInfo.divisions
    self.callback = callback
	local first_idx = 0
	for i, info in ipairs(self.divisions) do
		if not info.beReward then
			first_idx = i - 1
			break
		end
	end
	--
	self.lbl_pt:SetTextStr(string.format(Utils.GetString("world_kfgz_div_reward_pt"), self.ruleInfo.score))
	self.box:SetItemNum(#self.divisions)
	self.box:SetFirstItem(first_idx)
    self.super.Start(self, self.ui, "world_kfgz_div_reward_title")
end

function KFDivRewardView:Over()
    self.super.Over(self)
end

function KFDivRewardView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.divisions[index]
    --
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local num 		   = wolf.UnitUIMgr:GetUINode(ui, "num")
    local img_div 	   = wolf.UnitUIMgr:GetUINode(ui, "img_div")
    local lbl_div      = wolf.UnitUIMgr:GetUINode(ui, "lbl_div")
    local img_recv 	   = wolf.UnitUIMgr:GetUINode(ui, "img_recv")
    local btn 		   = wolf.UnitUIMgr:GetUINode(ui, "btn")
    --
    img_div:SetImageInfo(KFGZEntranceMgr.GetImageByLevel(data.division))
    lbl_div:SetTextStr(data.name)
    num:SetTextStr(data.score)
    img_recv:SetVisible(data.beReward)
    btn:SetVisible(not data.beReward)
    if not data.beReward and data.division > self.ruleInfo.myDivision then
    	UIbtn.ForbidBtn(btn)
    else
    	UIbtn.ActiveBtn(btn)
    end
    --
    local rewardCnt = #data.rewards
    for i = 1, 3 do
        local child = wolf.UnitUIMgr:GetUINode(panel_reward, "reward"..i)
        child:SetVisible(i<=rewardCnt)
        if i<=rewardCnt then
            UIicon.SetItem(child, UIicon.ActivityFestivalPropData(data.rewards[i]))
        end
    end
    panel_reward:SetLocalPos(cc.p(546+(3-rewardCnt)*(72-30), 0))
    --
    UIbtn.MakeBtn(btn, "san_slg_ui_btn_lingqu", function()
		self:GetDivReward(data.division)
    end)
end

function KFDivRewardView:GetDivReward(div)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	KFGZEntranceMgr.ruleCtrl:SetDivRewardStatus(div, true)
        	self.box:RefreshItem()
        	Utils.ShowRewards(recv_data.data.rewards)
            --
            if self.callback then
                self.callback()
            end
        end
	end
	Network.Send_A("cross@getDivisionReward", {division = div}, Recv)
end

return KFDivRewardView