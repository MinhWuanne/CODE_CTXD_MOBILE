local WEvtRwdView = class("WEvtRwdView", require "src.app.common.view.UIDialogNew")

function WEvtRwdView:ctor()
	self.rootview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Game/Map/wevent.layout",true)
	self.userview = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/userview")
end

function WEvtRwdView:Start(rwddata)
	self.super.ctor(self, DialogType.tishi)
	
    local r1,r2 = rwddata[1].rewards1[1],rwddata[1].rewards2[1]
    local evt,callback = rwddata[2],rwddata[3]
    local btn1  = wolf.UnitUIMgr:GetUINode(self.userview, "btn1")
    local btn2  = wolf.UnitUIMgr:GetUINode(self.userview, "btn2")
	local icon1 = wolf.UnitUIMgr:GetUINode(self.userview, "icon1") 
	local icon2 = wolf.UnitUIMgr:GetUINode(self.userview, "icon2")
	local name1 = wolf.UnitUIMgr:GetUINode(self.userview, "Label1")
	local name2 = wolf.UnitUIMgr:GetUINode(self.userview, "Label2")

	UIicon.SetItem(icon1, UIicon.WorldEvtRwd(r1))
	UIicon.SetItem(icon2, UIicon.WorldEvtRwd(r2))
    name1:SetTextStr(Utils.GenerateHtmlStr({r1.num, "new_common_24", 22},{r1.name, "new_common_24", 22}))
    name2:SetTextStr(Utils.GenerateHtmlStr({r2.num, "new_common_24", 22},{r2.name, "new_common_24", 22}))
    
	local function Send(choose)
		local data = choose == 1 and r1 or r2
		Network.Send_B("world@doAreaEvent", {id = evt.id, areaId = evt.cityid, choose = choose},function (recv)
			local recvdata = Network.RecvEvt(recv)
			if UserDefine.MsgRecvOK == recvdata.state then
				PageMgr.CloseView()
				Utils.ShowRewards(recvdata.data.data.rewards,function() 
					if callback then callback() end
				end)
			end
		end)
	end
	btn1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() Send(1) end)
	btn2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() Send(2) end)

	self.super.Start(self, self.userview,"emperor_rule", true, nil, true)
end

function WEvtRwdView:OnOverHided()
    self.super.OnOverHided(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Game/Map/wevent.layout")
end

function WEvtRwdView:Over()
    self.super.Over(self)
end

return WEvtRwdView