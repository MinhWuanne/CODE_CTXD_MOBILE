local Shaker = class("Shaker")

function Shaker:ctor( ui, time , offset )
    self.target = ui
    self.o_pos = self.target:GetLocalPos()
    self.o_scale = self.target:GetLocalScale()
end

function Shaker:Start( )
    local actions = {}
    
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_TurnLeftShake(actions,0.07)
    actions = self:_Hold(actions,0.19)
    actions = self:_ShakeToScale(actions,0.1,{min = 130,max = 130},5)
    actions = self:_ShakeToScale(actions,0.3,{min = 100,max = 100},15,true)

    local action = wolf.DoSequence:Create(unpack(actions))
    self.target:RunAction(action)
end

function Shaker:_TurnLeftShake( actions,durtion )
    local rotation = math.random(0,1)
    local scale = math.random(101,103)
    scale = scale / 100
    scale = scale * self.o_scale.x



    local rotary_up = wolf.DoRotateBy:Create(durtion / 2, rotation)
    local scale_up = wolf.DoScaleTo:Create(durtion / 2, scale)
    local spawn_up = wolf.DoSpawn:Create(rotary_up, scale_up)
    actions[#actions + 1] = spawn_up

    local rotary_down = wolf.DoRotateBy:Create(durtion / 2, -rotation)
    local scale_down = wolf.DoScaleTo:Create(durtion / 2 ,self.o_scale.x)
    local spawn_down = wolf.DoSpawn:Create(rotary_down, scale_down)
    actions[#actions + 1] = spawn_down

    return actions
end

function Shaker:_TurnRightShake( actions,durtion )
    local rotation = math.random(-1,0)
    local scale = math.random(101,103)
    scale = scale / 100
    scale = scale * self.o_scale.x

    local rotary_up = wolf.DoRotateBy:Create(durtion / 2, rotation)
    local scale_up = wolf.DoScaleTo:Create(durtion / 2, scale)
    local spawn_up = wolf.DoSpawn:Create(rotary_up, scale_up)
    actions[#actions + 1] = spawn_up

    local rotary_down = wolf.DoRotateBy:Create(durtion / 2, -rotation)
    local scale_down = wolf.DoScaleTo:Create(durtion / 2, self.o_scale.x)
    local spawn_down = wolf.DoSpawn:Create(rotary_down, scale_down)
    actions[#actions + 1] = spawn_down

    return actions
end

function Shaker:_ShakeToScale( actions,durtion,scale_rang,times,isRevert )
    
    local scale = math.random(scale_rang.min,scale_rang.max)

    scale = scale / 100
    scale = scale * self.o_scale.x

    local acts = {}
    local cof = 1
    local _t = times

    if isRevert then
        _t = _t - 1
    end


    for i=1,_t do
        local offset = math.random(10,30) * cof
        local move = wolf.DoMoveTo:Create(durtion / times , cc.p(self.o_pos.x , self.o_pos.y + offset))
        cof = -cof
        acts[#acts + 1] = move
    end

    if isRevert then
        local move = wolf.DoMoveTo:Create(durtion / times , cc.p(self.o_pos.x , self.o_pos.y))
        acts[#acts + 1] = move
    end

    local moves = wolf.DoSequence:Create(unpack(acts))
    local scale_up = wolf.DoScaleTo:Create(durtion , scale)
    local spawn_up = wolf.DoSpawn:Create(moves, scale_up)
    actions[#actions + 1] = spawn_up
    return actions
end

function Shaker:_Hold( actions,durtion )
    local delay = wolf.DoDelayTime:Create(durtion)
    actions[#actions + 1] = delay
    return actions
end

function Shaker:Stop(  )
    self.target:SetLocalPos(self.o_pos)
    self.target:SetLocalScale(self.o_scale)
end



return Shaker