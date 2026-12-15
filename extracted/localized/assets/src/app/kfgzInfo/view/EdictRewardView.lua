--国家诏令
local EdictRewardView = class("EdictRewardView")

function EdictRewardView:ctor(ui)
	self.netEditID = nil
	self.timer = nil
	
	self.ui = ui
	self.pbar   =  wolf.UnitUIMgr:GetUINode(self.ui, "rootview/pbar")
	self.lbgoal =  wolf.UnitUIMgr:GetUINode(self.ui, "rootview/rtGoal")
	self.btn    =  wolf.UnitUIMgr:GetUINode(self.ui, "rootview/btn")
	self.lbpct  =  wolf.UnitUIMgr:GetUINode(self.ui, "rootview/pbvalue")
	self.lbtitle=  wolf.UnitUIMgr:GetUINode(self.ui, "rootview/title")

	self.ui:Hide()
	
	self.pbar:SetCurNum(0, true)
end

function EdictRewardView:Start()
	self:RequestEdict(function(data)
		self:UpdateView(data)
		self.ui:Show()
	end)
	--
    AppUser.AddPush("cross@push@edictTaskChange", "EdictRewardView", function(pushInfo)
    	self:PushFunc(pushInfo)
    end)
end

function EdictRewardView:Over()
	if self.netEditID then
		Network.Remove_B(self.netEditID)
		self.netEditID = nil
	end
	if self.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		self.timer = nil
	end
	self.ui:Hide()
	--
    AppUser.RemovePush("cross@push@edictTaskChange", "EdictRewardView")
end

function EdictRewardView:UpdateView(data)
	local tgt, rwd = data.reqList[1].target, data.reqList[1].rewards
	local progress= data.serial

	local reqStr = wolf.TranslateMgr:GetInstance():GetText("mission_panel_jindu")..progress.."/"..data.serialCeil
	local ediStr = wolf.TranslateMgr:GetInstance():GetText("world_title_zl")
	local title = tgt.requestName
	local template = "new_ts4"
	if tgt.currVal >=  tgt.needVal then
		template = "new_ts2"
	end
	self.lbgoal:SetTextStr(Utils.GenerateHtmlStr(
		{title, "new_common", 24},
		{"("..Utils.GetValueStr(tgt.currVal).."/"..Utils.GetValueStr(tgt.needVal)..")", template, 24}
	))

	UIbtn.MakeBtn(self.btn, "mission_reward_bt_info_2", function ()
		local function Recv(evt_data)
		    local recv_data = Network.RecvEvt(evt_data)
		    if UserDefine.MsgRecvOK == recv_data.state then
		    	local rewards = recv_data.data.rewardList
		    	Utils.ShowRewards(rewards)
		    end
		end
	    Network.Send_A("cross@nation@getEdictReward", {}, Recv)
	end)
	wolf.UnitUIMgr:GetUINode(self.btn, "btn"):SetUIState(data.completed)

	local label = wolf.UnitUIMgr:GetUINode(self.ui, "rootview/label")
	label:Hide()
	if data.state == 3 and data.serial == data.serialCeil then
		self.btn:Hide()
		label:SetTextStr("mission_reward_bt_info_1")
		label:Show()
	end

	local function ShowPanel( evt )
		local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local _data = UIicon.RwdData2ItemData(rwd[idx + 1])
        _data.pic = rwd[idx + 1].pic
        _data.quality = rwd[idx + 1].quality or 1
        UIicon.SetItem(ui, _data)
	end

	local box = wolf.UnitUIMgr:GetUINode(self.ui, "rootview/box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        ShowPanel(event)
    end)
    box:SetItemNum(#rwd)
	self.pbar:SetMaxNum(data.serialCeil)
	self.pbar:SetCurNum(progress,true)
	self.lbpct:SetTextStr(reqStr)
	--
	KfgzTaskMgr.kfgzView:UpdateTabButtonRed()
end

function EdictRewardView:RequestEdict(cb)
    local function Recv(evt_data)
	    local recv_data = Network.RecvEvt(evt_data)
	    if UserDefine.MsgRecvOK == recv_data.state then
	    	if cb then cb(recv_data.data) end
	    end
	end
    self.netEditID = Network.Send_B("cross@nation@getEdictTask", {}, Recv)
end

function EdictRewardView:PushFunc(pushInfo)
	local function Callback()
		if self.ui:IsVisible() then
			self:UpdateView(pushInfo.data)
		end
		self.timer = nil
	end
	if not self.timer then
		self.timer = Utils.Delay(Callback, 0.06)
	end
end

return EdictRewardView