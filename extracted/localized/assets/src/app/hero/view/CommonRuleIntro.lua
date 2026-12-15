local CommonRuleIntro = class("CommonRuleIntro")

function CommonRuleIntro:ctor()
	self.first_max_width = 0 -- 第一节最大长度
	self.section_dis = 20  	 -- 每章节间距
	self.item_dis = 8 		 -- 沒條目間距
	self.aligment = "Left"   -- 富文本默认左对齐
	self.ALIGN = {
		["Left"] = 0,
		["Center"] = 1,
		["Right"] = 2
	}

	self.node = wolf.UnitUIMgr:CreateUITemplate("common_panel_template", true)
end

--
--@ width: 富文本宽
--@ firstSection:html字符串 --> GenerateHtmlStr生成的{str, font, size}格式字符串
function CommonRuleIntro:Start(width, firstSection, ...)
	self.width = width
	self.firstSection = firstSection
	self.otherSection = {...}
	local total_w = 0

	local posY = 0
	local cnt = #self.firstSection
	for idx = cnt, 1, -1 do
		local _tRule = {}
		local html_string = self.firstSection[idx]
		table.insert(_tRule, html_string)
		for i = 1, #self.otherSection do
			table.insert(_tRule, self.otherSection[i][idx])
		end
		local panel, h = self:SetRule(_tRule)
		panel:SetLocalPos(cc.p(0, posY))
		self.node:AddChild(panel)
		posY = posY + h + self.item_dis
		total_w = total_w + h + self.item_dis
	end
	--
	for i = 1, self.node:GetChildNum() do
		local child = self.node:GetChildAt(i-1)
		local first_width = child:GetChildByName(tostring(1)):GetRichText():GetContentSize().x
		for j = 2, child:GetChildNum() do
			child:GetChildByName(tostring(j)):SetLocalDeltaPos(cc.p(self.first_max_width-first_width, 0))
		end
	end
	UIHelper.SetUISize(self.node, nil, total_w)
end

function CommonRuleIntro:Over()
	self.node:UnActive()
end

function CommonRuleIntro:SetParams(section_dis, item_dis, aligment)
	self.section_dis = section_dis or 20
	self.item_dis = item_dis or 8
	self.aligment = aligment or "Left"
end

function CommonRuleIntro:SetRule(_tRule)
	local max_h = 0  -- 每一个章节最大高度
	local total_w = 0
	local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template", true)
	for i, html_string in ipairs(_tRule) do
		local richtext, size = self:CreateUIRichText(html_string, self.width)
		richtext:SetNodeName(tostring(i))
		richtext:SetLocalPos(cc.p(total_w, 0))
		panel:AddChild(richtext)
		if i == 1 and size.x > self.first_max_width then
			self.first_max_width = size.x
		end
		if size.y > max_h then
			max_h = size.y
		end
		total_w = total_w + size.x + self.section_dis
	end
	for i = 1, panel:GetChildNum() do
		local child = panel:GetChildAt(i-1)
		local h = child:GetRichText():GetContentSize().y
		if h < max_h then
			local pos = child:GetLocalPos()
			child:SetLocalPos(cc.p(pos.x, max_h-h))
		end
	end
	UIHelper.SetUISize(panel, nil, max_h)
	return panel, max_h
end

function CommonRuleIntro:CreateUIRichText(html_string, width)
    local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
    rich_text:SetTextStr(html_string)
    UIHelper.SetUISize(rich_text, width)
    local size = rich_text:GetRichText():GetContentSize()
    UIHelper.SetUISize(rich_text, nil, size.y)
    rich_text:GetRichText():SetHorAligment(self.ALIGN[self.aligment])
    return rich_text, size
end

function CommonRuleIntro:GetNode()
	return self.node
end

return CommonRuleIntro