--国家诏令
local WEdictView = class("WEdictView")

function WEdictView:ctor(rootview)
	Utils.SetLogTagEnable("WEdictView",true)
	
	self.rootview = rootview
	self.pbar   =  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pbar")  
	self.lbgoal =  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/rtGoal")  
	-- self.rwd1   =  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/rwd1")  
	-- self.rwd2   =  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/rwd2") 
	self.btn    =  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/btn") 
	self.lbpct  =  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pbvalue") 
	self.lbtitle=  wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/title") 
	
	self.pbar:SetCurNum(0,true)
end

function WEdictView:SetVisible(visible)
	self.rootview:SetVisible(visible)
	if visible then
		self:Start()
	end
end

function WEdictView:Start()
	self:RequestEdict(function (data)
		self:UpdateView(data)
	end)
end

function WEdictView:UpdateView(data)
	Utils.DebugLog("WEdictView",data)
	local tgt,rwd = data.reqList[1].target, data.reqList[1].rewards
	local progress= data.serial

	local reqStr = wolf.TranslateMgr:GetInstance():GetText("mission_panel_jindu")..progress.."/"..data.serialCeil
	local ediStr = wolf.TranslateMgr:GetInstance():GetText("world_title_zl")  
	-- self.lbtitle:SetTextStr(ediStr..reqStr)

	-- local title = wolf.TranslateMgr:GetInstance():GetText("world_title_mb")
	local title = tgt.requestName
	local template = "new_ts4"
	if tgt.currVal >=  tgt.needVal then
		template = "new_ts2"
	end
	self.lbgoal:SetTextStr(Utils.GenerateHtmlStr(
		{title, "new_common", 24},
		{"("..Utils.GetValueStr(tgt.currVal).."/"..Utils.GetValueStr(tgt.needVal)..")", template, 24}
	))

	-- self.lbgoal:SetTextTemplate("new_ts2")

	UIbtn.MakeBtn(self.btn, "mission_reward_bt_info_2", function ()
		local function Recv(evt_data)
		    local recv_data = Network.RecvEvt(evt_data)
		    if UserDefine.MsgRecvOK == recv_data.state then
		    	local rewards = recv_data.data.rewardList
		    	Utils.ShowRewards(rewards)
		    	WNationMgr.UpdateTabButtonRed( )
		    end
		end
	    Network.Send_A("nation@getEdictReward", {}, Recv)
	end)
	wolf.UnitUIMgr:GetUINode(self.btn, "btn"):SetUIState(data.completed)

	local label = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/label")
	label:Hide()
	if data.state == 3 and data.serial == data.serialCeil then
		self.btn:Hide()
		label:SetTextStr("mission_reward_bt_info_1")
		label:Show()
	end

	-- self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, )
	-- local _data = UIicon.RwdData2ItemData(rwd[1])
	-- _data.pic = rwd[1].pic
	-- _data.quality = rwd[1].quality or 1
	-- UIicon.SetItem(self.rwd1, _data)
	-- _data = UIicon.RwdData2ItemData(rwd[2])
	-- _data.pic = rwd[2].pic
	-- _data.quality = rwd[2].quality or 1
	-- UIicon.SetItem(self.rwd2, _data)

	local function ShowPanel( evt )
		local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()
        local _data = UIicon.RwdData2ItemData(rwd[idx + 1])
        _data.pic = rwd[idx + 1].pic
        _data.quality = rwd[idx + 1].quality or 1
        Utils.DebugLog("WEdictView",_data.pic)
        UIicon.SetItem(ui, _data)
	end

	local box = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        ShowPanel(event)
    end)
    box:SetItemNum(#rwd)
	self.pbar:SetMaxNum(data.serialCeil)
	self.pbar:SetCurNum(progress,true)
	self.lbpct:SetTextStr(reqStr)
	WNationMgr.UpdateTabButtonRed()
end

function WEdictView:RequestEdict(cb)
    local function Recv(evt_data)
	    local recv_data = Network.RecvEvt(evt_data)
	    if UserDefine.MsgRecvOK == recv_data.state then
	    	if cb then cb(recv_data.data) end
	    end
	end
    Network.Send_A("nation@getEdictTask", {}, Recv)
end

return WEdictView