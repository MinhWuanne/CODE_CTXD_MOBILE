local CardGroup = class("CardGroup")

function CardGroup:ctor(num, radius, camera, pos)
    self.num = num
    self.radius = radius
    self.camera = camera
    self.pos = pos

    self.cards = {}

    self.rotation = 0

    self.velocity = 0
    self.acceleration = 0

    local card = nil
    local file_name = nil
    local heros = {}
    for _, champId in pairs(HeroConfig.GetAllHeroId()) do
        if tonumber(champId) <= 45 then
            table.insert(heros, tonumber(champId))
        end
    end
    for index = 0, num - 1 do
        file_name = HeroConfig.GetName(heros[math.random(1, #heros)])
        card = (require "src.app.drawCard.view.CardItem").new(file_name, index, math.pi * 2 / num * index)
        self.camera:getParent():addChild(card.node)
        table.insert(self.cards, card)
    end

    self.screen_size = cc.p(wolf.SystemData:GetScreenW(), wolf.SystemData:GetScreenH())
end

function CardGroup:Dispose()
    for _, card in pairs(self.cards) do
        self.camera:getParent():removeChild(card.node)
        card:Dispose()
    end
    self.cards = nil
end

function CardGroup:ToVelocity(velocity_target, acceleration, delay)
    local function Func()
        self.velocity_target = velocity_target
        self.acceleration = acceleration
    end

    if nil == delay or 0 == delay then
        Func()
    else
        wolf.TimerMgr:GetInstance():CreateTimer(Func, delay)
    end
end

function CardGroup:PickUpCardToCamera(camera, delta_pos_from_camera, duration, delay)
    local card = self.cards[1]

    local function Func()
        if DrawCardConstants.CardRotateState.FRONT_CAMERA == card.state then return end

        card.state = DrawCardConstants.CardRotateState.TO_CAMERA

        card.delta_pos_from_camera.x = delta_pos_from_camera.x
        card.delta_pos_from_camera.y = delta_pos_from_camera.y
        card.delta_pos_from_camera.z = delta_pos_from_camera.z

        card.fly_time = 0
        card.fly_time_total = duration
    end

    if nil == delay or 0 == delay then
        Func()
    else
        wolf.TimerMgr:GetInstance():CreateTimer(Func, delay)
    end

    return card
end

function CardGroup:PutCardBackToGroup(card, duration, delay)
    local function Func()
        if DrawCardConstants.CardRotateState.IN_GROUP == card.state then return end

        card.state = DrawCardConstants.CardRotateState.TO_GROUP
        card.fly_time = 0
        card.fly_time_total = duration
    end

    if nil == delay or 0 == delay then
        Func()
    else
        wolf.TimerMgr:GetInstance():CreateTimer(Func, delay)
    end

    return card
end

function CardGroup:Update(delta)
    self.velocity = self.velocity + delta * (self.velocity_target - self.velocity) * self.acceleration
    self.rotation = self.rotation + delta * self.velocity

    local x1 = 0
    local y1 = 0
    local z1 = 0

    local x2 = 0
    local y2 = 0
    local z2 = 0

    local cosTheta = 0
    local sinTheta = 0

    local xtmp = 0
    local ytmp = 0

    local cosRotation = math.cos(self.rotation)
    local sinRotation = math.sin(self.rotation)

    local cosCameraRotation = 0;
    local sinCameraRotation = 0;

    local color = 0

    for _, card in pairs(self.cards) do

        local ratio_1 = 0
        if DrawCardConstants.CardRotateState.IN_GROUP == card.state then
            ratio_1 = 1
        elseif DrawCardConstants.CardRotateState.TO_CAMERA == card.state then
            card.fly_time = card.fly_time + delta
            if card.fly_time >= card.fly_time_total then
                card.fly_time = card.fly_time_total
                card.state = DrawCardConstants.CardRotateState.FRONT_CAMERA
                ratio_1 = 0
            else
                ratio_1 = 1 - card.fly_time / card.fly_time_total
            end
        elseif DrawCardConstants.CardRotateState.TO_GROUP == card.state then
            card.fly_time = card.fly_time + delta
            if card.fly_time >= card.fly_time_total then
                card.fly_time = card.fly_time_total
                card.state = DrawCardConstants.CardRotateState.IN_GROUP
                ratio_1 = 1
            else
                ratio_1 = card.fly_time / card.fly_time_total
            end
        elseif DrawCardConstants.CardRotateState.FRONT_CAMERA == card.state then
            ratio_1 = 0
        end

        local ratio_2 = 1 - ratio_1

        cosTheta = math.cos(card.theta)
        sinTheta = math.sin(card.theta)

        x1 = (cosTheta * cosRotation + sinTheta * sinRotation) * self.radius
        z1 = (sinTheta * cosRotation - cosTheta * sinRotation) * self.radius

        if ratio_2 ~= 0 then
            cosCameraRotation = math.cos(self.camera:getRotation() / 180 * math.pi)
            sinCameraRotation = math.sin(self.camera:getRotation() / 180 * math.pi)

            xtmp = self.camera:getPositionX() + card.delta_pos_from_camera.x - self.screen_size.x / 2
            ytmp = self.camera:getPositionY() + card.delta_pos_from_camera.y - self.screen_size.y / 2
            z2 =   self.camera:getPositionZ() + card.delta_pos_from_camera.z

            x2 = xtmp * cosCameraRotation + ytmp * sinCameraRotation + self.screen_size.x / 2
            y2 = ytmp * cosCameraRotation - xtmp * sinCameraRotation + self.screen_size.y / 2
        end

        card.node:setPosition3D(cc.vec3(
            (x1 + self.pos.x) * ratio_1 + x2 * ratio_2,
            (0  + self.pos.y) * ratio_1 + y2 * ratio_2,
            (z1 + self.pos.z) * ratio_1 + z2 * ratio_2
        ))
        card.node:setRotation3D(cc.vec3(
            0 * ratio_1 + self.camera:getRotation3D().x * ratio_2,
            (-(card.theta - self.rotation) / math.pi * 180 + 90) * ratio_1 + self.camera:getRotation3D().y * ratio_2,
            0 * ratio_1 + self.camera:getRotation3D().z * ratio_2 
        ))
        
        card.node:setGlobalZOrder(card.node:getPositionZ() + 10000)

        color = 255 - (self.radius - card.node:getPositionZ()) / (2 * self.radius) * 150
        if color > 255 then
            color = 255
        elseif color < 0 then
            color = 0
        end
        card.node:setColor(cc.c3b(color, color, color))
    end

end

return CardGroup