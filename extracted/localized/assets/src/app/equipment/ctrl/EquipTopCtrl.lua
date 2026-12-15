local EquipTopCtrl = class("EquipTopCtrl")

function EquipTopCtrl:ctor()
	self.layout = nil
	self.ui_sel_exp_treasure = nil
	self.ui_consume_treasure = nil
	self.ui_success_view	 = nil
	self.ui_master_achive	 = nil
end

function EquipTopCtrl:Start()
	self.layout = Utils.GetUI("Data/Art/Layout/equip_top.layout")

	self.ui_sel_exp_treasure = wolf.UnitUIMgr:GetUINode(self.layout, "layout_sel_exp_treasure/root")
	self.ui_consume_treasure = wolf.UnitUIMgr:GetUINode(self.layout, "layout_consume_treasure/root")
	self.ui_success_view	 = wolf.UnitUIMgr:GetUINode(self.layout, "layout_success/root")
	self.ui_master_view		 = wolf.UnitUIMgr:GetUINode(self.layout, "layout_strength_master/root")
	self.ui_master_achive	 = wolf.UnitUIMgr:GetUINode(self.layout, "layout_master_achive/root")
	self.ui_refine_detail	 = wolf.UnitUIMgr:GetUINode(self.layout, "layout_refine_detail/root")

	self.ui_sel_exp_treasure:Hide()
	self.ui_consume_treasure:Hide()
	self.ui_success_view:Hide()
	self.ui_master_view:Hide()
	self.ui_master_achive:Hide()
	self.ui_refine_detail:Hide()
	GuideMgr.CheckShow()
end

function EquipTopCtrl:Over()
	if self.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
		self.layout = nil
	end
end

function EquipTopCtrl:ShowSelExpTreasure(sel_index, callback, total_exp)
	PageMgr.OpenView("src.app.equipment.view.SelExpTreasureView", Common.Pack(sel_index, callback, total_exp), Common.Pack(self.ui_sel_exp_treasure))
end

function EquipTopCtrl:ShowConsumeTreasure(hero_vid, bagVid, consume_num, callback)
	PageMgr.OpenView("src.app.equipment.view.TreasureConsumeView", Common.Pack(hero_vid, bagVid, consume_num, callback), Common.Pack(self.ui_consume_treasure))
end

function EquipTopCtrl:ShowSuccessView(success_type, preData, nextData, open, clast)
	PageMgr.OpenView("src.app.equipment.view.EquipSuccessView", Common.Pack(success_type, preData, nextData, open), Common.Pack(self.ui_success_view), clast or true)
end

function EquipTopCtrl:ShowMasterView(hero_vid, hero_id, equip_pos, master_type)
	PageMgr.OpenView("src.app.equipment.view.EquipMasterView", Common.Pack(hero_vid, hero_id, equip_pos, master_type), Common.Pack(self.ui_master_view))
end

function EquipTopCtrl:ShowMasterAchive(data)
	PageMgr.OpenView("src.app.equipment.view.EquipMasterAchive", Common.Pack(data), Common.Pack(self.ui_master_achive))
end

function EquipTopCtrl:ShowRefineDetail(bagVid, lv)
	PageMgr.OpenView("src.app.equipment.view.EquipRefineDetail", Common.Pack(bagVid, lv), Common.Pack(self.ui_refine_detail))
end

function EquipTopCtrl:ToTop()
    wolf.UnitUIMgr:GetInstance():ToTop(self.layout)
end

return EquipTopCtrl