local Marquee = class("Marquee")

function Marquee.ctor(marquee_node)
    self.marquee_node = marquee_node
    self.mask = wolf.UnitUIMgr:GetUINode(marquee_node, "mask")
    self.elements_container = wolf.UnitUIMgr:GetUINode(marquee_node, "mask/elements_container")
    
    self.width = marquee_node:GetRect().w;

    self.elements_container:SetLocalPos(cc.p(self.width, 0))

    self.elements_array = {}
    self.elements_count = 0
    self.elements_width = 0

    self.roll_speed = 5
    self.is_paused = true
end

function Marquee.Free()
    self.is_paused = true
end

function Marquee.SetRollSpeed(speed)
    self.roll_speed = speed
end

function Marquee.GetRollSpeed()
    return self.roll_speed
end

function Marquee.AppendElement(node)
    if nil == node then return end

    node:SetLocalPos(cc.p(self.elements_width, 0))

    self.elements_container:AddChild(node)

    table.insert(self.elements_array, node)
    self.elements_count = self.elements_count + 1

    self.elements_width = self.elements_width + node:GetRect().w
end

function Marquee.RemoveElement(node)
    if nil == node then return end

    local node_index = -1
    local w = 0
    local node_after = nil

    for i = 1, self.elements_count do
        if -1 == node_index then
            if self.elements_array[i] == node then
                node_index = i
                w = node:GetRect().w
            end
        else
            node_after = sefl.elements_array[i]
            node_after:SetLocalPos(cc.p(node_after:GetLocalPos().x - w, node_after:GetLocalPos().y))
        end
    end

    if -1 ~= node_index then
        self.elements_array[node_index]:LeaveParent()

        table.remove(self.elements_array, node_index)
        self.elements_count = self.elements_count - 1

        self.elements_width = self.elements_width - w
    end
end

function Marquee.ClearElement()
    for i = 1, self.elements_count do
        self.elements_array[i]:LeaveParent()
    end

    self.elements_array = {}
    self.elements_count = 0
    self.elements_width = 0
end

function Marquee.Play()
    self.is_paused = false
end

function Marquee.Pause()
    self.is_paused = true 
end

function Marquee.Update(delta)
    if false == self.is_paused then
        self.elements_container:SetLocalPos(cc.p(self.elements_container:GetLocalPos().x - delta * speed, 0))

        if self.elements_container:GetLocalPos().x <= -self.elements_width then
            self.elements_container:SetLocalPos(cc.p(self.width, 0))
        end
    end
end

return Marquee