local KfyzTaskBegin = class("KfyzTaskBegin")

function KfyzTaskBegin:ctor()
    self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_kfyz_begin_cd")
    self.bg = wolf.UnitUIMgr:GetUINode(self.ui, "bg")
    self.panel_title = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.panel_title, "title/lbl_title")
end

function KfyzTaskBegin:Start(title, callback)
	self.lbl_title:SetTextStr(title or "kfyz_task_info_5")
	--
    self:ShowAction(self.panel_title)
    self:ShowAction(self.bg, callback)
end

function KfyzTaskBegin:Over()
	self.ui:UnActive()
end

function KfyzTaskBegin:ShowAction(node, callback)
	local idx = 1
	node:Hide()
	node:PlayShow()
    local function OnHideOver()
        node:PlayShow()
    end
    local function OnShowOver()
    	if idx >= 6 then
    		if callback then
    			callback()
    		end
    		node:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
    	else
			node:Hide()
	        node:PlayShow()
    	end
        idx = idx + 1
    end
    node:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
end

function KfyzTaskBegin:ShowOnlyTitle()
	self.bg:UnActive()
end

function KfyzTaskBegin:ClearNode()
	self:Over()
end

function KfyzTaskBegin:GetNode()
	return self.ui
end

function KfyzTaskBegin:SetParent(parent)
	parent:AddChild(self.ui)
end

function KfyzTaskBegin:SetPos(x, y)
	self.ui:SetLocalPos(cc.p(x, y))
end

return KfyzTaskBegin