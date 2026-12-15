local CardRotateView = class("CardRotateView")

function CardRotateView:Start(closeCallback)
    self.ui = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_card_rotate/Image_bg")

    self.ui:PlayShow()
    self.ui:SetLocalAlpha(0)
    wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_card_rotate"):Show()
    self.closeCallback = closeCallback

    self.screenSize = cc.p(wolf.SystemData:GetScreenW(), wolf.SystemData:GetScreenH())

    self.camera = cc.Camera:createPerspective(60, self.screenSize.x / self.screenSize.y, 0.01, 8000)
    self.camera:setCameraFlag(cc.CameraFlag.USER1)
    self.camera:setDepth(1)
    self.cameraFocus = true

    local scene = display.getRunningScene()
    self.cameraContainer = cc.Node:create()
    scene:addChild(self.cameraContainer)
    self.cameraContainer:addChild(self.camera)
    self.cameraContainer:setCascadeColorEnabled(true)
    self.cameraContainer:setCascadeOpacityEnabled(true)
    self.cameraContainer:setOpacity(0)

    self.cardGroups = {}

    local cardGroup = (require "src.app.drawCard.view.CardGroup").new(18, 800, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 + 550, 0))
    table.insert(self.cardGroups, cardGroup)

    cardGroup = (require "src.app.drawCard.view.CardGroup").new(24, 1200, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 + 300, 0))
    table.insert(self.cardGroups, cardGroup)

    cardGroup = (require "src.app.drawCard.view.CardGroup").new(14, 600, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 + 300, 0))
    table.insert(self.cardGroups, cardGroup)

    cardGroup = (require "src.app.drawCard.view.CardGroup").new(30, 1800, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2, 0))
    table.insert(self.cardGroups, cardGroup)

    cardGroup = (require "src.app.drawCard.view.CardGroup").new(26, 1500, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 - 200, 0))
    table.insert(self.cardGroups, cardGroup)

    cardGroup = (require "src.app.drawCard.view.CardGroup").new(15, 800, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 - 300, 0))
    table.insert(self.cardGroups, cardGroup)

    cardGroup = (require "src.app.drawCard.view.CardGroup").new(17, 1200, self.camera, cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 - 400, 0))
    table.insert(self.cardGroups, cardGroup)

    self:_Play()

    local duration = 1
    local fade_in = wolf.DoFadeIn:Create(duration)
    self.ui:RunAction(fade_in)

    fade_in = cc.FadeIn:create(duration)
    self.cameraContainer:runAction(fade_in)
    DrawCardMgr.cardRotateView = self
end

function CardRotateView:Over()
    self:_Stop()
    for _, cardGroup in pairs(self.cardGroups) do
        cardGroup:Dispose()
    end
    self.cardGroups = {}

    self.cameraContainer:removeChild(self.camera)
    display.getRunningScene():removeChild(self.cameraContainer)
    self.cameraContainer = nil
    self.camera = nil

    local function OnHideOver()
        wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_card_rotate"):Hide()
    end

    self.ui:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHideOver)
    self.ui:AddEventLua(Evt.Evt_Core_UI_Hide_br, OnHideOver)
    self.ui:PlayHide()

    DrawCardMgr.cardRotateView = nil

    if self.closeCallback then
        self.closeCallback()
    end
    
    AudioMgr.StopSound("soldier")

    self.ui = nil
end

function CardRotateView:Update(delta)
    if self.cameraFocus then
        local rotation = self.camera:getRotation()
        self.camera:lookAt(cc.Vertex3F(self.screenSize.x / 2, self.screenSize.y / 2, 0))
        self.camera:setRotation(rotation)
    end

    for _, cardGroups in pairs(self.cardGroups) do
        cardGroups:Update(delta)
    end
end

function CardRotateView:_Play()
    self.cameraFocus = false

    self.camera:setPosition3D(cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2 - 1000, 6000))
    self.camera:setRotation(80)

    self:_RotateCameraTo(-10, 0.8, 0)
    self:_MoveCameraTo(cc.vec3(self.screenSize.x / 2, self.screenSize.y / 2, 2400), 0.8, 0)

    self.cardGroups[1]:ToVelocity(math.pi / 3 * 2,       math.pi / 5,    0)
    self.cardGroups[2]:ToVelocity(math.pi / 1.5 * 2,     math.pi / 5,    0)
    self.cardGroups[3]:ToVelocity(-math.pi / 2 * 2,      math.pi / 7.5,  0)
    self.cardGroups[4]:ToVelocity(math.pi / 2.5 * 2,     math.pi / 4,    0)
    self.cardGroups[5]:ToVelocity(-math.pi / 2 * 2,      math.pi / 3,    0)
    self.cardGroups[6]:ToVelocity(-math.pi / 1.5 * 2,    math.pi / 3,    0)
    self.cardGroups[7]:ToVelocity(-math.pi / 2 * 2,      math.pi / 3,    0)

    -- CardRotateView.card_groups[1]:ToVelocity(math.pi / 3 * 2,       5,    0)
    -- CardRotateView.card_groups[2]:ToVelocity(math.pi / 1.5 * 2,     5,    0)
    -- CardRotateView.card_groups[3]:ToVelocity(-math.pi / 2 * 2,      5,  0)
    -- CardRotateView.card_groups[4]:ToVelocity(math.pi / 2.5 * 2,     5,    0)
    -- CardRotateView.card_groups[5]:ToVelocity(-math.pi / 2 * 2,      5,    0)
    -- CardRotateView.card_groups[6]:ToVelocity(-math.pi / 1.5 * 2,    5,    0)
    -- CardRotateView.card_groups[7]:ToVelocity(-math.pi / 2 * 2,      5,    0)

    self:_MoveCameraBy(cc.vec3(200, 200, -100),  2, 1.6)
    self:_MoveCameraBy(cc.vec3(-400, -400, 100), 2, 2)
--    CardRotateView._MoveCameraBy(cc.vec3(200, 200, -100),  2, 7.6)

   -- local card1 = CardRotateView.card_groups[2]:PickUpCardToCamera(CardRotateView.camera, cc.vec3(-220, 0, -400),   0.8,    2.3)
   -- local card2 = CardRotateView.card_groups[3]:PickUpCardToCamera(CardRotateView.camera, cc.vec3(0, 0, -400),      0.8,    2.7)
   -- local card3 = CardRotateView.card_groups[4]:PickUpCardToCamera(CardRotateView.camera, cc.vec3(220, 0, -400),    0.8,    2.5)

    self:_RotateCameraTo(5, 1, 2.5)

    -- CardRotateView.card_groups[1]:ToVelocity(-math.pi / 3 * 2,      math.pi / 2,    3.4)
    -- CardRotateView.card_groups[2]:ToVelocity(-math.pi / 1.5 * 2,    math.pi / 2,    3.6)
    -- CardRotateView.card_groups[3]:ToVelocity(math.pi / 5 * 2,       math.pi / 2,    3.8)
    -- CardRotateView.card_groups[4]:ToVelocity(-math.pi / 2.5 * 2,    math.pi / 1.5,  3)
    -- CardRotateView.card_groups[5]:ToVelocity(math.pi / 2 * 2,       math.pi / 2,    3.8)
    -- CardRotateView.card_groups[6]:ToVelocity(math.pi / 1.5 * 2,     math.pi / 2,    3.1)
    -- CardRotateView.card_groups[7]:ToVelocity(math.pi / 2 * 2,       math.pi / 2,    3.5)

    local startSlowTime = 1.5
    local slowAcc = 1.2
    self.cardGroups[1]:ToVelocity(0,      math.pi / slowAcc,    startSlowTime)
    self.cardGroups[2]:ToVelocity(0,    math.pi / slowAcc,    startSlowTime+0.1)
    self.cardGroups[3]:ToVelocity(0,       math.pi / slowAcc,    startSlowTime+0.2)
    self.cardGroups[4]:ToVelocity(0,    math.pi / slowAcc - 0.5,  startSlowTime-0.2)
    self.cardGroups[5]:ToVelocity(0,       math.pi / slowAcc,    startSlowTime+0.2)
    self.cardGroups[6]:ToVelocity(0,     math.pi / slowAcc,    startSlowTime-0.15)
    self.cardGroups[7]:ToVelocity(0,       math.pi / slowAcc,    startSlowTime-0.05)

   -- CardRotateView.card_groups[2]:PutCardBackToGroup(card1, 1, 4.6)
   -- CardRotateView.card_groups[3]:PutCardBackToGroup(card2, 1, 5.0)
   -- CardRotateView.card_groups[4]:PutCardBackToGroup(card3, 1, 4.8)

     self:_MoveCameraBy(cc.vec3(0, 0, -6000), 0.35, 1.35)

     self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function() PageMgr.CloseStackView("CardRotateView") end, 1.7)
end

function CardRotateView:_Stop(  )
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
end

function CardRotateView:_RotateCameraTo(rotation, duration, delay)
    local action_rotation = cc.RotateTo:create(duration, rotation)
    local action_ease = cc.EaseSineInOut:create(action_rotation)
    local action_delay = cc.DelayTime:create(delay)
    local action_sequence = cc.Sequence:create(action_delay, action_ease)

    self.camera:runAction(action_sequence)
end

function CardRotateView:_MoveCameraBy(position_delta, duration, delay)
    local action_move = cc.MoveBy:create(duration, position_delta)
    local action_ease = cc.EaseSineInOut:create(action_move)
    local action_delay = cc.DelayTime:create(delay)
    local action_sequence = cc.Sequence:create(action_delay, action_ease)

    self.camera:runAction(action_sequence)
end

function CardRotateView:_MoveCameraTo(position, duration, delay)
    local action_move = cc.MoveTo:create(duration, position)
    local action_ease = cc.EaseSineInOut:create(action_move)
    local action_delay = cc.DelayTime:create(delay)
    local action_sequence = cc.Sequence:create(action_delay, action_ease)

    self.camera:runAction(action_sequence)
end

return CardRotateView