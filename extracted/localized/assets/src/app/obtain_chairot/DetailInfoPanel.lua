local DetailInfoPanel = class("DetailInfoPanel")

function DetailInfoPanel:ctor( datas )
	self.panel = wolf.UnitUIMgr:CreateUITemplate("panel_detail_info")
	self.size = self.panel:GetSize()
	self.items = {}
	local panel_title = wolf.UnitUIMgr:GetUINode(self.panel, "panel_title")
	local lbl_name = wolf.UnitUIMgr:GetUINode(panel_title, "lbl_name")
	lbl_name:SetTextStr(datas.title)

	for i=1,#datas do
		local data = datas[i]
		self:AddTextItem(data)
	end
	self:CalcSize()
	self:Layout()
	self.action_idx = 1
end

function DetailInfoPanel:AddTextItem( data )
	local item = (require "src.app.obtain_chairot.DetailInfoItem").new()
	item:InitWithData(data)
	item:SetParent(self.panel)
	self.items[#self.items + 1] = item
end

function DetailInfoPanel:AddImgItem( data )
	-- body
end

function DetailInfoPanel:CalcSize( )
	local interval = 40
	for i=1,#self.items do
		local item = self.items[i]
		self.size.y = self.size.y + item:GetSize().y
	end

	self.size.y = self.size.y + (#self.items + 1 ) * interval
	UIHelper.SetUISize(self.panel, nil, self.size.y)
end

function DetailInfoPanel:Layout( )
	local interval = 10
	local y = self.size.y
	local panel_title = wolf.UnitUIMgr:GetUINode(self.panel, "panel_title")
	y = y - panel_title:GetSize().y
	panel_title:SetLocalPos(cc.p(0,y))
	y = y - interval
	
	for i=1,#self.items do
		local item = self.items[i]
		local size = item:GetSize()
		y = y - size.y
		item:SetPos(cc.p(3,y))
		y = y - interval
	end

end

function DetailInfoPanel:PlayTransform( cb )
	if self.action_idx > #self.items then
		if self.cb then
			self.cb()
		end
		self.cb = nil
		return
	end

	if cb then
		self.cb = cb
	end

	local function PlayNext(  )
		self:PlayTransform()
	end
	local item = self.items[self.action_idx]
	item:PlayValueTransfromAction(PlayNext)
	self.action_idx = self.action_idx + 1
end

function DetailInfoPanel:HideBg( )
	wolf.UnitUIMgr:GetUINode(self.panel, "panel_title/bg"):Hide()
end

function DetailInfoPanel:GetPanel(  )
	return self.panel
end

return DetailInfoPanel