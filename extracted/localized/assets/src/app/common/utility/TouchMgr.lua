TouchMgr = TouchMgr or {}

TouchType = 
{
    Touch_Push = 1,
    Touch_Release = 2,
    Touch_Release_Move = 3,
    Touch_Move_End = 4,
}

TouchMgr.active = false
TouchMgr.in_touch = false
TouchMgr.in_move = false
--惯性时候的阻力
TouchMgr.FRICTION = 8000
--拖动的地图
TouchMgr.touch_container = nil
--移动控制
TouchMgr.move_complete = false
--触摸集合
TouchMgr.touchlist = {}
--双手移动的距离
TouchMgr.movelimit = 120

function TouchMgr.Init()

end

function TouchMgr.Free()

end

function TouchMgr.Start()
    TouchMgr.active = true
end

function TouchMgr.Over()
    TouchMgr.active = nil
    TouchMgr.in_touch = false
    TouchMgr.in_move = false
    TouchMgr.FRICTION = 8000
    TouchMgr.touch_container = nil
    TouchMgr.move_complete = false
end

--适用于编辑器的地图节点
function TouchMgr.SetContainer(container, click)
    TouchMgr.touch_container = container
    TouchMgr.touch_click = click
    TouchMgr.container_max_x = 0
    TouchMgr.container_min_x = - TouchMgr.touch_container:GetRect().w + wolf.SystemData:GetScreenW() / wolf.SystemData:GetScaleMin()
    TouchMgr.container_max_y = 0
    TouchMgr.container_min_y = - TouchMgr.touch_container:GetRect().h + wolf.SystemData:GetScreenH() / wolf.SystemData:GetScaleMin()
    TouchMgr.container_scale = TouchMgr.touch_container:GetWorldScale()
end

--适用于自定义的地图节点(世界)
function TouchMgr.SetContainerRect(container, rect, click)
    TouchMgr.touch_container = container
    TouchMgr.touch_click = click
    TouchMgr.container_max_x = 0
    TouchMgr.container_min_x = (- rect.w*wolf.SystemData:GetScaleMin() + wolf.SystemData:GetScreenW())
    TouchMgr.container_max_y = 0
    TouchMgr.container_min_y = (- rect.h*wolf.SystemData:GetScaleMin()  + wolf.SystemData:GetScreenH())
    TouchMgr.container_scale = TouchMgr.touch_container:GetWorldScale()
end

function TouchMgr.ClearTouchData()
    TouchMgr.touch_begin = {}
    TouchMgr.touch_shift = {}
    --记录最大的一次移动
    TouchMgr.touch_max_shift = {}
    --惯性运动的速度
    TouchMgr.velocity = {x= 0, y = 0}
    --惯性运动的加速度
    TouchMgr.acceleration = {x = 0, y = 0}
end

function TouchMgr.Click(touchType, x, y)
    local touchPos = TouchMgr.touch_container:PosWorld2Local(cc.p(x, y))
    TouchMgr.touch_click(touchType, touchPos)
end

function TouchMgr.Update(delta)

    if nil == TouchMgr.active or false == TouchMgr.in_move then return end

    local currentPos = TouchMgr.touch_container:GetLocalPos()
    local pre_touch_shift = {x = TouchMgr.touch_shift.x,y = TouchMgr.touch_shift.y}
    local targetPos = {}

    if TouchMgr.in_touch then --拖动
        targetPos.x = currentPos.x + TouchMgr.touch_shift.x
        targetPos.y = currentPos.y + TouchMgr.touch_shift.y
        TouchMgr.touch_shift.x = 0
        TouchMgr.touch_shift.y = 0
    else -- 惯性
        targetPos.x = currentPos.x + TouchMgr.velocity.x * delta
        targetPos.y = currentPos.y + TouchMgr.velocity.y * delta
    end

    --计算速度
    if TouchMgr.in_touch then 
        TouchMgr.velocity.x = pre_touch_shift.x / delta
        TouchMgr.velocity.y = pre_touch_shift.y / delta
    else
        local pre_velocity = {x = TouchMgr.velocity.x, y = TouchMgr.velocity.y}

        if not TouchMgr.IsZero(TouchMgr.velocity.x) then
            TouchMgr.velocity.x = TouchMgr.velocity.x + TouchMgr.acceleration.x * delta
            if pre_velocity.x * TouchMgr.velocity.x < 0 then
                TouchMgr.velocity.x = 0
                TouchMgr.acceleration.x = 0
            end
        end

        if not TouchMgr.IsZero(TouchMgr.velocity.y) then
            TouchMgr.velocity.y = TouchMgr.velocity.y + TouchMgr.acceleration.y * delta
            if pre_velocity.y * TouchMgr.velocity.y < 0 then
                TouchMgr.velocity.y = 0
                TouchMgr.acceleration.y = 0
            end
        end

        if TouchMgr.IsZero(TouchMgr.velocity.x) and TouchMgr.IsZero(TouchMgr.velocity.y) then
            TouchMgr.in_move = false
            TouchMgr.Click(TouchType.Touch_Move_End, targetPos.x, targetPos.y)
        end
    end
    
    if targetPos.x > TouchMgr.container_max_x then
        targetPos.x = TouchMgr.container_max_x
        TouchMgr.velocity.x = 0
        TouchMgr.acceleration.x = 0
    elseif targetPos.x < TouchMgr.container_min_x then
        targetPos.x = TouchMgr.container_min_x
        TouchMgr.velocity.x = 0
        TouchMgr.acceleration.x = 0
    end
    if targetPos.y > TouchMgr.container_max_y then
        targetPos.y = TouchMgr.container_max_y
        TouchMgr.velocity.y = 0
        TouchMgr.acceleration.y = 0
    elseif targetPos.y < TouchMgr.container_min_y then
        targetPos.y = TouchMgr.container_min_y
        TouchMgr.velocity.y = 0
        TouchMgr.acceleration.y = 0
    end
    TouchMgr.touch_container:SetLocalPos(targetPos)
end

function TouchMgr.TouchPress(x, y)
    if nil == TouchMgr.active then return end

    TouchMgr.in_touch = true
    TouchMgr.in_move = false

    TouchMgr.ClearTouchData()

    TouchMgr.touch_begin.x = x / TouchMgr.container_scale.x
    TouchMgr.touch_begin.y = y / TouchMgr.container_scale.y

    TouchMgr.touch_shift.x = 0
    TouchMgr.touch_shift.y = 0

    TouchMgr.touch_max_shift.x = 0
    TouchMgr.touch_max_shift.y = 0

    TouchMgr.Click(TouchType.Touch_Push, x, y)
end

function TouchMgr.TouchRelease(x, y)
    if nil == TouchMgr.active then return end

    TouchMgr.in_touch = false
    TouchMgr.velocity = TouchMgr.velocity or {x= 0, y = 0}
    TouchMgr.acceleration = TouchMgr.acceleration or {x= 0, y = 0}

    if TouchMgr.IsZero(TouchMgr.velocity.x) and TouchMgr.IsZero(TouchMgr.velocity.y) then
        TouchMgr.acceleration.x = 0
        TouchMgr.acceleration.y = 0
    elseif TouchMgr.IsZero(TouchMgr.velocity.x) then
        TouchMgr.acceleration.x = 0
        TouchMgr.acceleration.y = - TouchMgr.FRICTION * TouchMgr.velocity.y / math.abs(TouchMgr.velocity.y)
    elseif TouchMgr.IsZero(TouchMgr.velocity.y) then
        TouchMgr.acceleration.x = - TouchMgr.FRICTION * TouchMgr.velocity.x / math.abs(TouchMgr.velocity.x)
        TouchMgr.acceleration.y = 0
    else
        local m = math.sqrt(TouchMgr.velocity.x * TouchMgr.velocity.x + TouchMgr.velocity.y * TouchMgr.velocity.y)
        TouchMgr.acceleration.x = - TouchMgr.velocity.x / m * TouchMgr.FRICTION
        TouchMgr.acceleration.y = - TouchMgr.velocity.y / m * TouchMgr.FRICTION
    end

    TouchMgr.touch_max_shift = TouchMgr.touch_max_shift or {x= 0, y = 0}
    if math.abs(TouchMgr.touch_max_shift.x) < 10 and math.abs(TouchMgr.touch_max_shift.y) < 10 then
        TouchMgr.in_move = false
        TouchMgr.Click(TouchType.Touch_Release, x, y)
    else
        TouchMgr.Click(TouchType.Touch_Release_Move, x, y)
    end
end

function TouchMgr.TouchMove(x, y)
    if nil == TouchMgr.active then return end

    if not TouchMgr.in_touch then
        TouchMgr.TouchPress(x, y)
    end

    TouchMgr.in_move = true

    TouchMgr.touch_shift.x = x / TouchMgr.container_scale.x - TouchMgr.touch_begin.x
    TouchMgr.touch_shift.y = y / TouchMgr.container_scale.y - TouchMgr.touch_begin.y

    TouchMgr.touch_begin.x = x / TouchMgr.container_scale.x
    TouchMgr.touch_begin.y = y / TouchMgr.container_scale.y

    if math.abs(TouchMgr.touch_shift.x) > math.abs(TouchMgr.touch_max_shift.x) then
        TouchMgr.touch_max_shift.x = TouchMgr.touch_shift.x
    end
    if math.abs(TouchMgr.touch_shift.y) > math.abs(TouchMgr.touch_max_shift.y) then
        TouchMgr.touch_max_shift.y = TouchMgr.touch_shift.y
    end
end


function TouchMgr.IsInMoving()
    return TouchMgr.in_move
end

function TouchMgr.TouchsPress(id, x, y)
    TouchMgr.touchlist[id] = {old = cc.p(x,y),new = cc.p(x,y)}
end

function TouchMgr.TouchsMove(id, x, y, callback)
    local moveinfo = TouchMgr.touchlist[id]
    if moveinfo then
        moveinfo.new = cc.p(x,y)
    end

    if table.GetN(TouchMgr.touchlist) >= 2 then
        local point1 = TouchMgr.touchlist[0]  
        local point2 = TouchMgr.touchlist[1]

        local dis1   = cc.pGetDistance(point1.old,point1.new)
        local dis2   = cc.pGetDistance(point2.old,point2.new)

        local dis3   = cc.pGetDistance(point1.old,point2.old)
        local dis4   = cc.pGetDistance(point1.new,point2.new)

        if dis1 + dis2  >= TouchMgr.movelimit and dis4 > dis3 + 130 then
            if callback then callback() end
            TouchMgr.touchlist = {}
        end
    end
end

function TouchMgr.TouchsRelease(id)
    if TouchMgr.touchlist[id] then
        TouchMgr.touchlist[id] = nil
    end
end

function TouchMgr.TouchsCancle(id)
    if TouchMgr.touchlist[id] then
        TouchMgr.touchlist[id] = nil
    end
end

function TouchMgr.IsZero(num)
    return math.abs(num) < 0.01
end

--获取地图的偏移量
function TouchMgr.GetOffSet()
    return TouchMgr.touch_container:GetLocalPos()
end

--设置地图的偏移量
function TouchMgr.SetOffSet(targetPos)
    if TouchMgr.move_complete == true then return end
    local targetPos = TouchMgr.LimitMovePos(cc.pMul(targetPos,-1))
    return TouchMgr.touch_container:SetLocalPos(targetPos)
end

--获取最大移动点
function TouchMgr.GetMaxPoint()
    return cc.p(TouchMgr.container_min_x,TouchMgr.container_min_y)
end

--限制目标位置超出地图移动区域
function TouchMgr.LimitMovePos(targetPos)
    if targetPos.x > TouchMgr.container_max_x then
        targetPos.x = TouchMgr.container_max_x
    elseif targetPos.x < TouchMgr.container_min_x then
        targetPos.x = TouchMgr.container_min_x
    end
    if targetPos.y > TouchMgr.container_max_y then
        targetPos.y = TouchMgr.container_max_y
    elseif targetPos.y < TouchMgr.container_min_y then
        targetPos.y = TouchMgr.container_min_y
    end
    return targetPos
end

--设置地图的移动
--targetPos 目标位置
--duration  移动时间
--callback  完成回调
function TouchMgr.MoveTo(targetPos,duration,callback)
    if not TouchMgr.move_complete and TouchMgr.touch_container ~= nil then
        TouchMgr.move_complete = true
        local targetPos  = TouchMgr.LimitMovePos(targetPos)
        local moveAction = wolf.DoMoveTo:Create(duration, targetPos)
        local easeAction = wolf.DoEaseInOut:Create(moveAction, 2)
        easeAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            if callback then callback() end
            TouchMgr.move_complete = false
        end)
        TouchMgr.touch_container:RunAction(easeAction)
    end
end

--当两个摄像机切换,摄像机的ActionEvt将会停止. 状态错误.
function TouchMgr.SetMoveCompleteState()
    TouchMgr.move_complete = false
end