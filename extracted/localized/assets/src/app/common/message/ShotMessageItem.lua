local ShotMessageItem = class("ShotMessageItem")

function ShotMessageItem:ctor( data,pos,parent )
    self.item = wolf.UnitUIMgr:CreateUITemplate("item_shot")
    local img_nation = wolf.UnitUIMgr:GetUINode(self.item, "img_nation")
    if data.forceId then
        Utils.GetNationAlias(img_nation, data.forceId)
    else
        img_nation:Hide()
    end

    local name = Utils.GenerateHtmlStr(
            {data.name, "new_common_24", 25},
            {":", "new_common_24", 25}
        )
    local content = Utils.GenerateHtmlStr(
            {data.content, "new_common_24", 25}
        )

    local size = img_nation:GetSize()
    self.size = cc.p(size.x,size.y)
    size.x = size.x + 400
    UIHelper.SetUISize(self.item,size.x,size.y)
    local rich_content = wolf.UnitUIMgr:GetUINode(self.item, "rich_content")
    rich_content:SetTextStr(name..content)
    UIHelper.SetUISize(rich_content,400)
    self.item:SetLocalPos(pos)
    parent:AddChild(self.item)
    self.size.x = self.size.x + UIHelper.CalcSizeRichText(name..content, 400).x
    print("ShotMessageItem:ctor")
end

function ShotMessageItem:StartFly( speed,pos,calback )
	pos.x = pos.x - self.item:GetSize().x
	local dis = pos.x - self.item:GetLocalPos().x
	local duration = math.abs(dis / speed)
	self:MoveTo(self.item,pos,duration,function ( ... )
		self:FlyOver()
		if calback then
			calback()
		end
	end)
end

function ShotMessageItem:GetSize( )
    return self.size
end

function ShotMessageItem:GetPos(  )
    return self.item:GetLocalPos()
end

function ShotMessageItem:MoveTo(node,targetPos,duration,callback,scale)
    local ui_scale = node:GetLocalScale()
    scale = scale or ui_scale.x
    -- Utils.DebugLog("_MainUI","_MainUI.MoveTo(node,targetPos,duration,callback)")
    local moveAction = wolf.DoMoveTo:Create(duration, targetPos)
    local scaleAction = wolf.DoScaleTo:Create(duration, scale)
    local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 1)
    local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 1)
    local actionRoot = wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)
    actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, callback)
    node:RunAction(actionRoot)
end

function ShotMessageItem:FlyOver( )
	self:Over()
end

function ShotMessageItem:Over( )
	self.item:RemoveAllAction()
	self.item:LeaveParent()
    self.item:UnActive()
end

return ShotMessageItem