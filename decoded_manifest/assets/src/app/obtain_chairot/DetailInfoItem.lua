local DetailInfoItem = class("DetailInfoItem")

function DetailInfoItem:ctor( )
	self.item = wolf.UnitUIMgr:CreateUITemplate("panel_detail_text_item")
end

function DetailInfoItem:InitWithData( data )
	local icon  = data.pic
	local name  = data.name
	local value = data.value
	local intro = data.intro
	local color = data.color
	local sub_c = data.sub_color or color
	data.sub_color = sub_c
	local mask 	= data.mask
	local label = nil
	self.data = data
	if mask then
		color = 1
	end
	if not intro then
		local icon_attr = wolf.UnitUIMgr:GetUINode(self.item, "img_circle/icon_attr")
		icon_attr:SetImageInfo(icon)
		icon_attr:Show()
		label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_name")
		label:SetTextStr(name)
		if color then
			label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(color))
		end
		label:Show()
		local pos = label:GetLocalPos()
		local size = label:GetContentSize()
		label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_val")
		label:SetTextStr(value)
		pos.x = pos.x + size.x + 10
		label:SetLocalPos(pos)
		if sub_c then
			label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(sub_c))
		end
		label:Show()
		label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_info")
		if mask then
			self.transform = true
			wolf.UnitUIMgr:GetUINode(self.item, "lbl_val"):SetLocalPos(cc.p(pos.x + 150,pos.y))
			label:SetTextStr("????")
			label:SetLocalPos(pos)
			wolf.UnitUIMgr:GetUINode(self.item, "lbl_val"):Hide()
		else
			label:SetTextStr("")
			label:SetLocalPos(cc.p(3,label:GetLocalPos().y))
		end
		
	else
		local icon_attr = wolf.UnitUIMgr:GetUINode(self.item, "img_circle")
		icon_attr:Hide()
		label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_name")
		label:Hide()
		label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_val")
		label:Hide()
		label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_info")
		label:SetTextStr("")
		local rich = wolf.UnitUIMgr:GetUINode(self.item, "rich_info")
		local size = rich:GetSize()
		size = UIHelper.CalcSizeRichText(html_string, size.x)
		UIHelper.SetUISize(rich, nil, size.y)
		UIHelper.SetUISize(self.item, nil, size.y + 50)
		rich:SetTextStr(intro)
		-- if color then
		-- 	label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(sub_c))
		-- end
	end
end

function DetailInfoItem:SetParent( parent )
	parent:AddChild(self.item)
end

function DetailInfoItem:SetPos( pos )
	self.item:SetLocalPos(pos)
end

function DetailInfoItem:GetSize(  )
	return self.item:GetSize()
end

function DetailInfoItem:PlayValueTransfromAction( cb )
	if not self.transform then
		return
	end

	local shine 	= wolf.UnitUIMgr:GetUINode(self.item, "shine")
	local lbl_val  	= wolf.UnitUIMgr:GetUINode(self.item, "lbl_val")
	lbl_val:Show()
	local lbl_info 	= wolf.UnitUIMgr:GetUINode(self.item, "lbl_info")
	UIHelper.RunImageDB2(shine)

	local function TextNodeScale(  )
		local pos = lbl_val:GetLocalPos()
		UIHelper.TextNodeScale(tostring(self.data.value), pos, "new_" .. Utils.GetColorByAptitude(self.data.sub_color), 24, 0.8, 2.5, self.item)
		MainUI.DelayCal(function ( ... )
			local label = wolf.UnitUIMgr:GetUINode(self.item, "lbl_name")
			label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(self.data.color))
            lbl_val:Show()
        end,0.7)
	end

	local duration = 0.5
	local pos = lbl_val:GetLocalPos()
	pos.x = pos.x - 150
	MainUI.MoveTo(lbl_val,pos,duration,TextNodeScale)
	MainUI.DelayCal(function ( ... )
        lbl_info:Hide()
        if cb then
        	cb()
        end
    end,duration * 0.8)
end

return DetailInfoItem