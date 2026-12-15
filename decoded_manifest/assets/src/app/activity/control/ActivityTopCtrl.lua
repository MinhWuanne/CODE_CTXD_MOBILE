local ActivityTopCtrl = class("ActivityTopCtrl")

function ActivityTopCtrl:ctor()
	self.layout = nil
	self.ui_festival_exchange = nil
	self.ui_festival_intro    = nil
end

function ActivityTopCtrl:Start()
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/activity_top.layout", true)

	self.ui_festival_exchange = wolf.UnitUIMgr:GetUINode(self.layout, "layout_festival_exchange/root")
	self.ui_festival_intro    = wolf.UnitUIMgr:GetUINode(self.layout, "layout_festival_intro/root")

	self.ui_festival_exchange:Hide()
	self.ui_festival_intro:Hide()
end

function ActivityTopCtrl:Over()
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
end

function ActivityTopCtrl:ShowFestivalExchange(owner, task_type, idx)
	PageMgr.OpenView("src.app.activity.subAct.FestivalAct.view.FestivalExchangeView", Common.Pack(owner, task_type, idx), Common.Pack(self.ui_festival_exchange))
end

function ActivityTopCtrl:ShowFestivalIntro(owner)
	PageMgr.OpenView("src.app.activity.subAct.FestivalAct.view.FestivalIntroView", Common.Pack(owner), Common.Pack(self.ui_festival_intro))
end

return ActivityTopCtrl