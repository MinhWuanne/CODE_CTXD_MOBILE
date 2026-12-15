local BagVipChestAttrIntro = class("BagVipChestAttrIntro")

function BagVipChestAttrIntro:Init()
	self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_bag_treasure_info")
	--
	self.ATTR_TYPE = {
		VIPCHEST = 1
	}
	self.attrType = self.ATTR_TYPE.VIPCHEST

	self.ui:SetLocalScale(wolf.SystemData:GetScaleMin())
	--
	self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page")

	self.arrowLeft = wolf.UnitUIMgr:GetUINode(self.ui, "left")
	self.arrowRight = wolf.UnitUIMgr:GetUINode(self.ui, "right")
	self.arrowTop = wolf.UnitUIMgr:GetUINode(self.ui, "top")	
	self.arrowBottom = wolf.UnitUIMgr:GetUINode(self.ui, "bottom")
end

function BagVipChestAttrIntro:Free()
    self.ui:UnActive()
    self.ui = nil
end

function BagVipChestAttrIntro:Start(info, arrowTarget, arrowDir, arrowDelta, autoHide)
	self.info = info
	self.arrowDir = arrowDir	
	self.arrowTarget = arrowTarget
	self.arrowDelta = arrowDelta

	display.getRootTop():AddChild(self.ui)

	self:SetPos()
	self:SetAttr()

	if autoHide then
		TouchEffect.AddTouchFunc(Touch.release, "VIPChestTips", function(x, y)
			local rect = self.ui:GetAABBRect()
			if not (x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h) then
				self:Over()
			end
		end)
	else
		TouchEffect.RemoveTouchFunc(Touch.release, "VIPChestTips")
	end
end

function BagVipChestAttrIntro:Over()
	TouchEffect.RemoveTouchFunc(Touch.release, "VIPChestTips")
	self.ui:LeaveParent()
	TipsMgr.hasVipChestTip = false
end

function BagVipChestAttrIntro:SetType(type)
	self.attrType = type
end

function BagVipChestAttrIntro:SetAttr()
	self.page:ClearPage()
	--
	self.page:AddPage(self:GetLevelText())
	self.page:AddPage(self:GetLine())
	self.page:AddPage(self:GetRewardListIntro())
end

function BagVipChestAttrIntro:GetLevelText()
	local base = wolf.UnitUIMgr:CreateUITemplate("panel_bag_chest_base_attr")
	local rich_lv = wolf.UnitUIMgr:GetUINode(base, "rich_lv")
	local temp = "new_ts2"

	if not self.info.passLimit then
		temp = "new_ts4"
	end
	local size = rich_lv:GetSize()
	local rich_text = Utils.GenerateHtmlStr({self.info.limit, temp, 21})
	rich_text = Utils.GetStrToolInstance().richTextAdapter(rich_text,size,cc.p(0,1))
	rich_lv:SetTextStr(rich_text)
    return base
end

function BagVipChestAttrIntro:GetRewardListIntro()
	local rewards = self.info.useResult --data.rewards
	local firstSection = {}		    
	for i=1,#rewards do
		local reward = rewards[i]
		local name = reward.name
		local num  = reward.num
		local template = "new_common"
		local text = Utils.GenerateHtmlStr({num.."  "..name, template, 21})
		table.insert(firstSection, text)
	end
	local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(0, 6)
    rule:Start(180, firstSection)
    return rule:GetNode()
end

function BagVipChestAttrIntro:GetLine()
	local line = display.newScale9()	
    line:SetFileInfo("Data/Art/UI_new/func_common_scale9.plist")
    line:SetFrame("common_jiemian_fenge", {x = 5, y = 0, w = 40, h = 2})
    line:SetContentSize(cc.p(220, 2))
    line:SetAnchorPoint(cc.p(0, 0))
    return line
end

function BagVipChestAttrIntro:SetPos()
	local uiSize = self.ui:GetSize()
	local arrowLen = 35
	local minDistFromScreen = 20

	uiSize = cc.pMul(uiSize, self.ui:GetLocalScale().x)

	self.arrowLeft:Hide()
	self.arrowRight:Hide()
	self.arrowTop:Hide()	
	self.arrowBottom:Hide()

	if nil ~= self.arrowTarget and nil ~= self.arrowDir then
		local arrowPos
		local arrowTargetSize = self.arrowTarget:GetSize()
		if "left" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(arrowTargetSize.x, arrowTargetSize.y / 2))
		elseif "right" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(0, arrowTargetSize.y / 2))
		elseif "top" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(arrowTargetSize.x / 2, 0))
		elseif "bottom" == self.arrowDir then
			arrowPos = self.arrowTarget:PosLocal2World(cc.p(arrowTargetSize.x / 2, arrowTargetSize.y))
		end

		if "left" == self.arrowDir or "right" == self.arrowDir then
			local posY = arrowPos.y - uiSize.y / 2 + (self.arrowDelta or 0) * self.ui:GetLocalScale().x

			if "left" == self.arrowDir then
				if arrowPos.x + uiSize.x > wolf.SystemData:GetScreenW() - minDistFromScreen then
					self.arrowDir = "right"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(arrowPos.x + arrowLen, posY))

			elseif "right" == self.arrowDir then
				if arrowPos.x < minDistFromScreen then
					self.arrowDir = "left"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(arrowPos.x - uiSize.x - arrowLen, posY))
			end

			if self.ui:GetWorldPos().y < minDistFromScreen then
				self.ui:SetWorldPos(cc.p(self.ui:GetWorldPos().x, minDistFromScreen))
			elseif self.ui:GetWorldPos().y + uiSize.y > wolf.SystemData:GetScreenH() - minDistFromScreen then
				self.ui:SetWorldPos(cc.p(self.ui:GetWorldPos().x, wolf.SystemData:GetScreenH() - minDistFromScreen - uiSize.y))
			end
		
		elseif "top" == self.arrowDir or "bottom" == self.arrowDir then
			local posX = arrowPos.x - uiSize.x / 2 + (self.arrowDelta or 0) * self.ui:GetLocalScale().x

			if "top" == self.arrowDir then
				if arrowPos.y < minDistFromScreen then
					self.arrowDir = "bottom"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(posX, arrowPos.y - uiSize.y - arrowLen))

			elseif "bottom" == self.arrowDir then
				if arrowPos.y + uiSize.y > wolf.SystemData:GetScreenH() - minDistFromScreen then
					self.arrowDir = "top"
					self:SetPos();
					return
				end
				self.ui:SetWorldPos(cc.p(posX, arrowPos.y + arrowLen))
			end

			if self.ui:GetWorldPos().x < minDistFromScreen then
				self.ui:SetWorldPos(cc.p(minDistFromScreen, self.ui:GetWorldPos().y))
			elseif self.ui:GetWorldPos().x + uiSize.x > wolf.SystemData:GetScreenW() - minDistFromScreen then
				self.ui:SetWorldPos(cc.p(wolf.SystemData:GetScreenW() - minDistFromScreen - uiSize.x, self.ui:GetWorldPos().y))
			end
		end

		if "left" == self.arrowDir then
			self.arrowLeft:Show()
			self.arrowLeft:SetWorldPos(cc.p(self.arrowLeft:GetWorldPos().x, arrowPos.y))
		elseif "right" == self.arrowDir then
			self.arrowRight:Show()
			self.arrowRight:SetWorldPos(cc.p(self.arrowRight:GetWorldPos().x, arrowPos.y))
		elseif "top" == self.arrowDir then
			self.arrowTop:Show()
			self.arrowTop:SetWorldPos(cc.p(arrowPos.x, self.arrowTop:GetWorldPos().y))
		elseif "bottom" == self.arrowDir then
			self.arrowBottom:Show()
			self.arrowBottom:SetWorldPos(cc.p(arrowPos.x, self.arrowBottom:GetWorldPos().y))
		end
	
	else
		self.ui:SetWorldPos(cc.pAdd(cc.p(wolf.SystemData:GetScreenW() / 2, wolf.SystemData:GetScreenH() / 2), cc.pMul(uiSize, -0.5)))
	end
end

function BagVipChestAttrIntro:GetNode()
	return self.ui
end

return BagVipChestAttrIntro