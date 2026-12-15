local TechnologyResetView = class("TechnologyResetView", require "src.app.common.view.UIDialogNew")

function TechnologyResetView:ctor(ui)
	self.ui = ui

	self.lbl_num = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_num")
	self.rich_intro = wolf.UnitUIMgr:GetUINode(self.ui, "rich_intro")
	self.lbl_intro = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_intro")

    self.super.ctor(self, DialogType.tishi)
    self.ui:Hide()
end

function TechnologyResetView:Start(idx)
	self.rich_intro:SetTextStr(string.format(Utils.GetString("technology_reset_tips_1"), 1))
	self:GetResetCost()
    self.super.Start(self, self.ui, "technology_reset")
    self.super.SetBtn(self, "san_slg_common_ok", function()
    	self:ResetTechnology(idx)
    end)
end

function TechnologyResetView:Over()
	self.super.Over(self)
end

function TechnologyResetView:GetResetCost()
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local ownNum = recv_data.data.ownNum
        	local needNum = recv_data.data.needNum
			self.lbl_num:SetTextStr(needNum)
        	if needNum > ownNum then
        		self.lbl_num:SetTextTemplate("new_red")
        	else
        		self.lbl_num:SetTextTemplate("new_common")
        	end
        	self.ui:Show()
        else
        end
	end
	Network.Send_A("tech@getResetCost", {}, Recv)
end

function TechnologyResetView:ResetTechnology(idx)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	TechnologyMgr.TechnologyDataCtrl:ResetTechInfoById(function()
                TechnologyMgr.view_class:UpdateTechInfo(idx)
            end)
            PageMgr.CloseView()
        else
        end
	end
	Network.Send_A("tech@reset", {}, Recv)
end

return TechnologyResetView