local CongratulateRemind = class("CongratulateRemind")

function CongratulateRemind:ctor()
    self.action = nil
    self.remind = wolf.UnitUIMgr:CreateUITemplate("panel_pop_remind")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.remind, "title/lbl_title")
end

function CongratulateRemind:Start(title, callback)
    self.lbl_title:SetTextStr(title)
    --
    self.remind:SetLocalAlpha(0)
    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
    local fadeout = wolf.DoFadeOut:Create(0.5)
    local callfunc = wolf.DoCallFunc:Create(function()
        self:Over()
        if callback then callback() end
    end)
    self.action = self.remind:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, callfunc))
end

function CongratulateRemind:Over()
    if self.remind then
        self.remind:UnActive()
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action)
        self.remind = nil
        self.action = nil
    end
end

function CongratulateRemind:SetParent(parent)
    parent:AddChild(self.remind)
end

function CongratulateRemind:SetPos(pos)
    self.remind:SetLocalPos(pos)
end

function CongratulateRemind:GetNode()
    return self.remind
end

return CongratulateRemind