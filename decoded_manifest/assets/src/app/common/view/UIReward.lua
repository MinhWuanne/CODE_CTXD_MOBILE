UIReward = UIReward or {} --宝箱奖励

--宝箱的三种状态
UIRewardState = 
{
    UnReach = 0, --未达成
    Finish = 1, --已经达成
    GetReward = 2, --已领奖
}

--最后一个参数不写默认是父节点的一半
function UIReward.LayoutRewardItem(parent, childs, interval, y_pos, scale)
    if nil == scale then
        scale = 1
    end
    
    local parent_width = parent:GetSize().x
    local parent_height = parent:GetSize().y
    --子节点总的宽度
    local childs_width = childs[1]:GetSize().x * scale * (#childs) + interval * (#childs - 1)
    local childs_height = childs[1]:GetSize().y * scale
    --所有子节点作为整体的位置
    local pos_x = parent_width / 2
    local pos_y = parent_height / 2
    local x = pos_x - childs_width / 2
    local y = pos_y - childs_height / 2
    if nil ~= y_pos then
        y = y_pos
    end
    for index, child in ipairs(childs) do
        child:SetLocalPos(cc.p(x + (index - 1)*childs[1]:GetSize().x * scale + (index - 1)*interval, y))
    end
end

function UIReward.ChestEffect(chest)
    local richTextSize = wolf.UnitUIMgr:GetUINode(chest, "can_open"):GetSize()
    local xTime = richTextSize.x / MissionPanelConstant.ChestActionSpeed
    local yTime = richTextSize.y / MissionPanelConstant.ChestActionSpeed
    local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(richTextSize.x, 0))
    local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, richTextSize.y))
    local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-richTextSize.x, 0))
    local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -richTextSize.y))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):RemoveAllAction()
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):SetImageInfo("Mission_complete")
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):SetLocalPos(cc.p(-32, -32))
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):RunAction(repeatForver)
end

-- 资源获取特效 根据资源数量来决定粒子的多少
function UIReward.ShowGetResourceEffect(rewardInfo)
    AudioMgr.PlaySound(AudioMgr.UISound.Get_Resource)

    for index, reward in ipairs(rewardInfo) do
        local resourceType = rewardInfo[index].type
        local resourceNum = rewardInfo[index].num

        UIReward.GetResourceShow(resourceType, resourceNum, true, false, rewardInfo[index].beginPos)
        UIReward.GetResourceShow(resourceType, resourceNum, false, true, rewardInfo[index].beginPos)
    end
end

function UIReward.GetResourceShow(resourceType, resourceNum, isMainUI, isUItitle, beginPos)
    -- 只显示钻石金币粮草相关的特效 只在MainUI和UITitle上显示
    if ResourceSign.diamond == resourceType or ResourceSign.gold == resourceType then --在MainUI和UITitle的时候显示
        if false == isMainUI and false == isUItitle then return end
    elseif ResourceSign.food == resourceType or ResourceSign.lumber == resourceType or ResourceSign.exp == resourceType then -- 粮草在UITitle的时候不显示
        if false == isMainUI then return end
    else
        return
    end

    -- mainui不存在的时候不显示
    if nil == MainUI or nil == UITitle.GetUICoin() then return end
    
    local timer_id = nil
    local updateTime = resourceNum <= 10 and 0.1 or 0.8
    -- 控制每帧的粒子数量
    local leftResourceNum = 1
    local rightResourceNum = 1
    -- 设置粒子的偏移距离
    local offset_x = 70
    local offset_y = 50
    -- 贝塞尔曲线参数
    local bezierDelta1 = 300
    local bezierDelta2 = 500
    local bezierTime = 1.0
    local bezierDelayTime = 0.02
    local bezierEndPos = nil
    local bezierParentPanel = nil
    local bezierTargetNode = nil

    if true == isMainUI then -- 如果是在MainUI上
        -- 根据不同的情况来决定父节点和最终的位置
        bezierParentPanel = MainUI.GetPanelByKey("UI")
        if ResourceSign.diamond == resourceType then -- 钻石
            bezierTargetNode = MainUI.GetResNode( "diamond" )
        elseif ResourceSign.gold == resourceType then -- 金币
            bezierTargetNode = MainUI.GetResNode( "gold" )
        elseif ResourceSign.food == resourceType then -- 粮草
            bezierTargetNode = MainUI.GetResNode( "food" )
        elseif ResourceSign.lumber == resourceType then -- 木材
            bezierTargetNode = MainUI.GetResNode( "lumber" )
        elseif ResourceSign.exp == resourceType then
            bezierTargetNode = MainUI.GetLvNode()
        end
        bezierEndPos = bezierTargetNode:GetWorldPos()
    elseif true == isUItitle then -- 如果在UITitle上
        if ResourceSign.diamond == resourceType then -- 钻石
            bezierParentPanel = wolf.UnitUIMgr:GetUINode(UITitle.GetUICoin(), "root/diamond")
            bezierTargetNode = wolf.UnitUIMgr:GetUINode(bezierParentPanel, "icon")
        elseif ResourceSign.gold == resourceType then -- 金币
            bezierParentPanel = wolf.UnitUIMgr:GetUINode(UITitle.GetUICoin(), "root/gold")
            bezierTargetNode = wolf.UnitUIMgr:GetUINode(bezierParentPanel, "icon")
        elseif ResourceSign.exp == resourceType then
            bezierTargetNode = MainUI.GetLvNode()
        end
        bezierEndPos = cc.p(0, 20)
    end

    if beginPos ~= nil then
        updateTime = 0.3
    end
    
    local function GetResourceTemplate()
        local resourceTemplate = wolf.UnitUIMgr:CreateUITemplate("mission_get_reward_effect")
        if ResourceSign.diamond == resourceType then -- 钻石
            wolf.UnitUIMgr:GetUINode(resourceTemplate, "diamond"):SetImageInfo("diamondOne")
        elseif ResourceSign.gold == resourceType then -- 金币
            wolf.UnitUIMgr:GetUINode(resourceTemplate, "diamond"):SetImageInfo("goldOne")
        elseif ResourceSign.food == resourceType then -- 粮草
            wolf.UnitUIMgr:GetUINode(resourceTemplate, "diamond"):SetImageInfo("foodOne")
        elseif ResourceSign.exp == resourceType then -- 经验
            wolf.UnitUIMgr:GetUINode(resourceTemplate, "diamond"):SetImageInfo("icon_exp")
        elseif ResourceSign.lumber == resourceType then -- 木材
            wolf.UnitUIMgr:GetUINode(resourceTemplate, "diamond"):SetImageInfo("lumber")
        end
        return resourceTemplate
    end

    -- 创建bezier曲线
    local function CreateBezierAction(panel, controllPos1, controllPos2)
        -- 设置贝塞尔曲线
        local sequence = nil
        if beginPos ~= nil then
            controllPos2 = bezierEndPos
            panel:SetLocalScale(0)

            local scaleTo = wolf.DoScaleTo:Create(0.2, 0.8)
            local bezierAction = wolf.DoBezierTo:Create(bezierTime, bezierEndPos, controllPos1, controllPos2)
            local spawn = wolf.DoSpawn:Create(scaleTo, bezierAction)

            sequence = wolf.DoSequence:Create(wolf.DoDelayTime:Create(bezierDelayTime), spawn)
        else
            local bezierAction = wolf.DoBezierTo:Create(bezierTime, bezierEndPos, controllPos1, controllPos2)
            sequence = wolf.DoSequence:Create(wolf.DoDelayTime:Create(bezierDelayTime), bezierAction)
        end
        panel:RunAction(sequence)
        local function ActionOver()
            panel:LeaveParent()
            panel:UnActive()
            panel = nil
            DoAction.RunAction(bezierTargetNode, DoActionConfig.ResourceGet, nil, nil)
        end
        sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, ActionOver)
    end

    local function DelayTime()
        -- 每帧左侧的粒子个数
        local bPos = cc.p(wolf.SystemData:GetScreenW()/2, wolf.SystemData:GetScreenH()/2)
        if beginPos ~= nil then
            bPos = beginPos
            offset_x = 0
            offset_y = 0
        end

        for i = 1, leftResourceNum do
            local panel = GetResourceTemplate()
            bezierParentPanel:AddChild(panel)

            panel:SetWorldPos(cc.p(bPos.x + math.random(-offset_x, offset_x), bPos.y + math.random(-offset_y, offset_y)))
            local controllPos1 = cc.p(panel:GetLocalPos().x - math.random(0, bezierDelta1), panel:GetLocalPos().y - math.random(0, bezierDelta1) )
            local controllPos2 = cc.p(bezierEndPos.x - math.random(0, bezierDelta2) , bezierEndPos.y - math.random(0, bezierDelta2) )
            CreateBezierAction(panel, controllPos1, controllPos2)
        end
        -- 每帧右侧的粒子个数
        for i = 1, rightResourceNum do
            local panel = GetResourceTemplate()
            bezierParentPanel:AddChild(panel)
            panel:SetWorldPos(cc.p(bPos.x + math.random(-offset_x, offset_x), bPos.y + math.random(-offset_y, offset_y)))
            local controllPos1 = cc.p(panel:GetLocalPos().x + math.random(0, bezierDelta1), panel:GetLocalPos().y - math.random(0, bezierDelta1) )
            local controllPos2 = cc.p(bezierEndPos.x + math.random(0, bezierDelta2) , bezierEndPos.y - math.random(0, bezierDelta2) )
            CreateBezierAction(panel, controllPos1, controllPos2)
        end
    end

    -- 创建一个每帧执行 过0.5秒以后移除的定时器
    timer_id = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.05, false)
    local function RemoveDelayTime()
        wolf.TimerMgr:GetInstance():RemoveTimer(timer_id)
    end
    wolf.TimerMgr:GetInstance():CreateTimer(RemoveDelayTime, updateTime, true)
 end