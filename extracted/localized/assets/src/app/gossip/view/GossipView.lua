
local GossipView = class("GossipView")

-- function crateGossipView(  )
-- 	return GossipView.new()
-- end

function GossipView:ctor()
    Utils.DebugLog("Chain","GossipView:ctor()")
    Utils.DebugLog("Chain",idx)
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/gossip.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	layout:Hide()

	local panel_gossip = wolf.UnitUIMgr:GetUINode(layout,"panel_gossip")

    self.btns = {}

    local btn_store = wolf.UnitUIMgr:GetUINode(panel_gossip,"item_btn/item/btn_store")
    btn_store:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, GossipMgr.EnterToStore)

    self.btns[1] = btn_store
    local btn_once = wolf.UnitUIMgr:GetUINode(panel_gossip,"btn_once")
    UIbtn.MakeBtn(btn_once, "gossips_hang_once", function ( ... )
        GossipMgr.HangOnce()
    end)
    self.btns[2] = btn_once
    local btn_five = wolf.UnitUIMgr:GetUINode(panel_gossip,"btn_five")
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("gossips_hang_tip"),5)
    UIbtn.MakeBtn(btn_five, texts, function ( ... )
        GossipMgr.HangFive()
    end)
    self.btns[3] = btn_five
    self:ChangeAnchorPoint()

    local clip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/clip_panel")
    local pos = clip:GetLocalPos()
    clip:SetAnchorPoint(cc.p(0,1))
    clip:SetLocalPos(cc.p(pos.x,pos.y + clip:GetSize().y + 20))
    local panel_right = wolf.UnitUIMgr:GetUINode(clip, "panel_right")
    panel_right:SetLocalPos(cc.p(panel_right:GetLocalPos().x,panel_right:GetLocalPos().y - panel_right:GetSize().y))

    self.label = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/label")
    self.label:Hide()

    local btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_mask/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        -- self:ResetPos()
    end)
    btn:Hide()
    self.btn = btn
    self.panel_btns = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_btns")
    self.panel_btns:Hide()
    self.o_pos = {}
    local btn_once = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_once")
    self.o_pos["btn_once"] = btn_once:GetLocalPos()

    local btn_five = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_five")
    self.o_pos["btn_five"] =  btn_five:GetLocalPos()

    local img_diamond_once_bg = wolf.UnitUIMgr:GetUINode(self.panel_btns, "img_diamond_once_bg")
    self.o_pos["img_diamond_once_bg"] = img_diamond_once_bg:GetLocalPos()
    local img_diamond_five_bg = wolf.UnitUIMgr:GetUINode(self.panel_btns, "img_diamond_five_bg")
    img_diamond_five_bg.o_pos = img_diamond_five_bg:GetLocalPos()
    self.timer1 = nil
    self.timer2 = nil
end

function GossipView:ChangeAnchorPoint( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_gossip = wolf.UnitUIMgr:GetUINode(layout,"panel_gossip")
    local Change = nil
    Change = function ( root , parent )
        local child_count = root:GetChildNum()
        local child = nil
        self:ChangeAnchorPointToCenter(root,parent)
        for i=0,child_count - 1 do
            child = root:GetChildAt(i)
            local name = child:GetNodeName()

            if name:find("btn") then
                local pos = child:GetLocalPos()
                child:SetLocalPos(cc.p(pos.x - root:GetSize().x / 2,pos.y - root:GetSize().y / 2))
            else
                Change(child,root)
            end
        end
    end

    Change(panel_gossip)
end

function GossipView:ChangeAnchorPointToCenter( ui , parent )
    local size = ui:GetSize()
    local pos = ui:GetLocalPos()

    if parent then
        pos.x = pos.x - parent:GetSize().x / 2
        pos.y = pos.y - parent:GetSize().y / 2
    end

    ui:SetAnchorPoint(cc.p(0.5,0.5))
    ui:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
end

function GossipView:Destory(  )
    self:ClearTimer()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function GossipView:RefreshView(viewDatas)

    local freeNum = viewDatas.maxFreeTimes - viewDatas.useFreeTimes
    local token = viewDatas.propsInfo
    local cost_time = viewDatas.maxBuyTimes - viewDatas.useBuyTimes

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

    local label_free = wolf.UnitUIMgr:GetUINode(layout, "panel_gossip/img_diamond_once_bg/label_free")
    label_free:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1") .." "..tostring(freeNum))
    local img_diamond = wolf.UnitUIMgr:GetUINode(layout, "panel_gossip/img_diamond_once_bg/img_diamond")
    img_diamond:SetImageInfo("icon_yuanbao")
    local label_value = wolf.UnitUIMgr:GetUINode(layout, "panel_gossip/img_diamond_once_bg/label_value")
    label_value:SetTextStr(tostring(viewDatas.nextCost))
    if GossipMgr.CheckCost(1) then
        label_value:SetTextColor(cc.c4b(255, 255, 255, 255))
    else
        label_value:SetTextColor(cc.c4b(255, 10, 10, 255))
    end

    local img_icon = wolf.UnitUIMgr:GetUINode(layout, "img_token_bg/img_icon_bg/img_icon")
    img_icon:SetImageInfo(token.pic)

    local label = wolf.UnitUIMgr:GetUINode(layout, "img_token_bg/label")
    label:SetTextStr(tostring(token.num))

    img_diamond:SetLocalScale(1.0)
    if freeNum > 0 then
        label_free:Show()
        img_diamond:Hide()
        label_value:Hide()
    elseif token.num > 0 then
        label_free:Hide()
        img_diamond:SetImageInfo(token.pic)
        img_diamond:SetLocalScale(0.3)
        label_value:SetTextStr(token.num)
        label_value:Show()
        img_diamond:Show()
    else
        label_free:Hide()
        img_diamond:Show()
        label_value:Hide()
    end

    img_diamond:SetLocalPos(cc.p(-3 - img_diamond:GetSize().x / 2, -1))
    -- label_value:SetLocalPos(cc.p(45 ,label_value:GetLocalPos().y))

    local label_free = wolf.UnitUIMgr:GetUINode(layout, "panel_gossip/img_diamond_five_bg/label_free")
    label_free:Hide()
    local label_value = wolf.UnitUIMgr:GetUINode(layout, "panel_gossip/img_diamond_five_bg/img_diamond/label_value")
    label_value:SetTextStr(tostring(viewDatas.nextFiveCost))

    if GossipMgr.CheckCost(5) then
        label_value:SetTextColor(cc.c4b(255, 255, 255, 255))
    else
        label_value:SetTextColor(cc.c4b(255, 10, 10, 255))
    end

    local tip_panel = wolf.UnitUIMgr:GetUINode(layout,"panel_tips")
    local tip_label = wolf.UnitUIMgr:GetUINode(tip_panel,"label_tips")
    --"今日"..wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(index)).."剩余"..(data.vipMaxNum + data.freeNum - data.prayNum).."次"
    self.left_times = freeNum + cost_time
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("gossips_pray_tip"),self.left_times)
    tip_label:SetTextStr(texts)

    local num = math.min(cost_time,5)

    texts = string.format(wolf.TranslateMgr:GetInstance():GetText("gossips_hang_tip"),num)

    UIbtn.MakeBtn(self.btns[3], texts, function ( ... )
        GossipMgr.HangFive(num)
    end)
    if not self.btns.pos then
        self.btns.pos = self.btns[2]:GetLocalPos()
        self.btns.img_pos = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_once_bg"):GetLocalPos()
    end

    local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
    if vipLevel < 7 or cost_time < 2 then
        self.btns[2]:SetLocalPos(cc.p(self.btns.pos.x + 200,self.btns.pos.y))
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_once_bg"):SetLocalPos(cc.p(self.btns.img_pos.x + 200,self.btns.img_pos.y))
        self.btns[3]:Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_five_bg"):Hide()
    elseif vipLevel >= 7 and self.left_times > 0 then
        self.btns[2]:SetLocalPos(cc.p(self.btns.pos))
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_once_bg"):SetLocalPos(cc.p(self.btns.img_pos))
        self.btns[3]:Show()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_five_bg"):Show()
    end
    self.viewDatas = viewDatas
    layout:Show()
end

function GossipView:SetBtnsVisible( visible )
    for i=1,#self.btns do
        local btn = self.btns[i]
        if visible then
            btn:Show()
        else
            btn:Hide()
        end
    end

    local img_diamond_once_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_once_bg")
    local img_diamond_five_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_gossip/img_diamond_five_bg")
    local tip_panel = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_tips")
    if visible then
        img_diamond_once_bg:Show()
        img_diamond_five_bg:Show()
        tip_panel:Show()
    else
        img_diamond_once_bg:Hide()
        img_diamond_five_bg:Hide()
        tip_panel:Hide()
    end
end

function GossipView:BegainTrunGossip( datas )
    local _datas = datas
    datas = datas[1]
    local Layout_action_mask = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_action_mask")
    Layout_action_mask:Show()
    --合并
    for i=2,#_datas do
        local rewards = _datas[i].reward
        for i=1,#rewards do
            local reward = rewards[i]
            datas.reward[#datas.reward + 1] = reward
        end
    end


    local turn = math.random(3,7)
    local gossips = {6,4,3,2,7,1,8,5}
    local pos1 = nil
    local pos2 = nil
    local pos = nil
    -- datas.guaPos1 = 2
    -- datas.guaPos2 = 5
    for i=1,#gossips do
        pos = gossips[i]

        if pos == datas.guaPos1 then
            pos1 = #gossips + 1 - i
        end

        if pos == datas.guaPos2 then
            pos2 = i
        end
    end
    local radian_out = turn * 360 + pos1 * 45
    local radian_in = turn * 360 + (pos2 - 1 ) * 45

    self:TrunGossip(datas,radian_out,-radian_in,turn)
end

function GossipView:TrunGossip( datas , radian_out , radian_in ,turn)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_gossip = wolf.UnitUIMgr:GetUINode(layout,"panel_gossip")

    local img_light = wolf.UnitUIMgr:GetUINode(panel_gossip,"img_light")
    img_light:Hide()

    local turn_time = 3
    local move_time = 1
    local totoal_time = turn_time + move_time
    local rotate = wolf.DoRotateBy:Create(turn_time + move_time, radian_out)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 5)    
    local img_main = wolf.UnitUIMgr:GetUINode(panel_gossip, "img_main")
    img_main:RunAction(easeRotateAction)

    local rotate = wolf.DoRotateBy:Create(turn_time + move_time, radian_in)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 5)    
    local img_gossip = wolf.UnitUIMgr:GetUINode(panel_gossip, "img_gossip")
    local calfuc = wolf.DoCallFunc:Create(function (  )
        
    end)
    local action = wolf.DoSequence:Create(easeRotateAction,calfuc)
    img_gossip:RunAction(action)

    local img_point = wolf.UnitUIMgr:GetUINode(panel_gossip,"img_point")
    local anc = img_point:GetAnchorPoint()

    if anc.y ~= 0 then
        local pos = img_point:GetLocalPos()
        img_point:SetAnchorPoint(cc.p(0.5,0))
        img_point:SetLocalPos(cc.p(pos.x , pos.y - img_point:GetSize().y / 2))
    end

    -- self.timer = nil
    -- local force = 0
    -- local max_offset = math.random(turn * 3,turn * 5)
    -- local offset = 0
    -- local speed = 1
    -- local update_time = 0.0025
    -- local function updatePoint(  )



    --     img_point:SetLocalRotate(-offset)
    --     move_time = move_time - update_time
    --     if move_time <= 0 then
    --         self.timer:TimerOver()
    --         self.timer = nil
    --         img_point:SetLocalRotate(0)
    --         self:TrunGossipEnd(datas)
    --     end
    -- end
    -- self.timer = wolf.TimerMgr:GetInstance():CreateTimer(updatePoint, update_time, false)

    local actions = {}
    local delay = wolf.DoDelayTime:Create(1)
    actions[1] = delay

    --起步
    local duration = totoal_time / 16
    local radian = math.random(turn ,turn * 2)
    local rotate = wolf.DoRotateBy:Create(duration, -radian * 0.1)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 2)
    actions[#actions + 1] = easeRotateAction
    local duration = 0.1
    local rotate = wolf.DoRotateBy:Create(duration, radian * 0.1)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    actions[#actions + 1] = easeRotateAction

    --加速
    local duration = totoal_time / 26
    local rotate = wolf.DoRotateBy:Create(duration, -radian * 0.6)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    actions[#actions + 1] = easeRotateAction
    local duration = 0.4
    local rotate = wolf.DoRotateBy:Create(duration, radian * 0.5)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 2)
    actions[#actions + 1] = easeRotateAction


    --加速
    local duration = totoal_time / 26
    local rotate = wolf.DoRotateBy:Create(duration, -radian * 0.7)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    actions[#actions + 1] = easeRotateAction
    local duration = 0.4
    local rotate = wolf.DoRotateBy:Create(duration, radian * 0.5)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 2)
    actions[#actions + 1] = easeRotateAction

    --到顶
    local duration = totoal_time / 40
    local rotate = wolf.DoRotateBy:Create(duration, -radian * 1.0)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    actions[#actions + 1] = easeRotateAction
    local duration = 0.3
    local rotate = wolf.DoRotateBy:Create(duration, radian * 0.6)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 2)
    actions[#actions + 1] = easeRotateAction

    --减速
    local duration = totoal_time / 26
    local rotate = wolf.DoRotateBy:Create(duration, -radian * 0.6)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 2)
    actions[#actions + 1] = easeRotateAction
    local duration = totoal_time / 30
    local rotate = wolf.DoRotateBy:Create(duration, radian * 0.9)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    actions[#actions + 1] = easeRotateAction

    -- --缓慢停下
    -- local duration = totoal_time / 16
    -- local rotate = wolf.DoRotateBy:Create(duration, -radian * 0.1)
    -- local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 2)
    -- actions[#actions + 1] = easeRotateAction
    -- local duration = totoal_time / 40
    -- local rotate = wolf.DoRotateBy:Create(duration, radian * 1.4)
    -- local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    -- actions[#actions + 1] = easeRotateAction
    -- --0.5
    local duration = totoal_time / 40
    local rotate = wolf.DoRotateTo:Create(duration, 0)
    local easeRotateAction = wolf.DoEaseInOut:Create(rotate, 1)
    actions[#actions + 1] = easeRotateAction

    local calfuc = wolf.DoCallFunc:Create(function (  )
                self:TrunGossipEnd(datas)
            end)
    actions[#actions + 1] = calfuc

    local action = wolf.DoSequence:Create(unpack(actions))
    img_point:RunAction(action)
end

function GossipView:TrunGossipEnd( datas )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_gossip = wolf.UnitUIMgr:GetUINode(layout,"panel_gossip")

    local img_light = wolf.UnitUIMgr:GetUINode(panel_gossip,"img_light")
    img_light:Show()

    self:Focus(datas)
end

function GossipView:Focus( datas )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_gossip = wolf.UnitUIMgr:GetUINode(layout,"panel_gossip")
    local scale = 1.4
    local offset = 100
    local duration = 1.5
    local show_time = 0.5
    MainUI.MoveTo(panel_gossip,cc.p(-offset * 2.7,-offset),duration,function ( ... )
        self:ShowGossipResluts(datas)
    end,scale)
end

function GossipView:ShowGossipResluts( datas )
    
    local clip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/clip_panel")
    local panel_right = wolf.UnitUIMgr:GetUINode(clip, "panel_right")
    

    local img_gossip_1 = wolf.UnitUIMgr:GetUINode(panel_right, "img_gossip_1")
    img_gossip_1:SetImageInfo("juexing_bagua_"..datas.guaPos1)
    local img_gossip_2 = wolf.UnitUIMgr:GetUINode(panel_right, "img_gossip_2")
    img_gossip_2:SetImageInfo("juexing_bagua_"..datas.guaPos2)
    if datas.info then
        local rich_gossip = wolf.UnitUIMgr:GetUINode(panel_right, "rich_gossip")
        rich_gossip:SetTextStr(datas.info)

    end

    local panel = wolf.UnitUIMgr:GetUINode(panel_right, "panel_reward")
    local rewards = datas.reward

    for i=1,#rewards do
        local item = wolf.UnitUIMgr:GetUINode(panel, "item_"..i)
        local reward = rewards[i]
        reward = UIicon.SacrificeRwdData(reward)
        UIicon.SetItem(item, reward)
    end

    self:LayoutRewards(#rewards)
    -- panel_right:SetLocalAlpha(0)
    
    local duration = 0.21 --结果显示的时间
    local t_size = panel_right:GetSize().y
    local speed = t_size / duration
    local size = 0
    local update_time = 0.025
    UIHelper.SetUISize(clip, nil, size)
    self:ClearTimer(1)
    local function updateSize(  )
        size = size + speed * update_time
        size = math.min(size,t_size)
        UIHelper.SetUISize(clip, nil, size)
        if t_size == size then
            self.timer1:TimerOver()
            self.timer1 = nil
            self:ShowRewardsAction(#rewards)
        end
    end
    self.timer1 = wolf.TimerMgr:GetInstance():CreateTimer(updateSize, update_time, false)
    panel_right:Show()
end

function GossipView:LayoutRewards( count )
    local panel = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/clip_panel/panel_right/panel_reward")
    local item = wolf.UnitUIMgr:GetUINode(panel, "item_1")
    local availableWidth = panel:GetSize().x
    local itemSize = item:GetSize()
    local col = math.min(count,5)
    local row = math.ceil(count / 5)
    local interval = cc.p(itemSize.x * 0.2,itemSize.x * 0.5)
    local totalWidth = itemSize.x * col + interval.x * (col - 1)
    local posX = availableWidth / 2 - totalWidth / 2
    local totalHeight = row * itemSize.y + (row - 1) * interval.y
    local _interval = (panel:GetSize().y - totalHeight) / 2
    local posY = panel:GetSize().y - _interval - itemSize.y
    local pos = item:GetLocalPos()
    for idx=1,10 do
        item = wolf.UnitUIMgr:GetUINode(panel, "item_"..idx)

        if idx > 5 and idx % 5 == 1 then
            posY = posY - interval.y - itemSize.y
            posX = availableWidth / 2 - totalWidth / 2
        end

        if idx <= count then
            posX = posX
            item:SetLocalPos(cc.p(posX,posY))
            posX = posX + itemSize.x + interval.x            
        end
        item:Hide()
    end
end


function GossipView:ShowRewardsAction( count )
    local panel = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/clip_panel/panel_right/panel_reward")
    local delayTime = 0.25
    local idx = 1
    local items = {}
    local img_effects = wolf.UnitUIMgr:GetUINode(panel, "img_effects")
    self:ClearTimer(2)
    for idx=1,count do
        items[idx] = wolf.UnitUIMgr:GetUINode(panel, "item_"..idx)
    end

    local function ShowOneRewards(  )
        if idx > count then
            self.timer2:TimerOver()
            self.timer2 = nil
            -- local delay = wolf.DoDelayTime:Create(2)
            -- local calfuc = wolf.DoCallFunc:Create(function (  )
            --     self:ResetPos()
            -- end)
            -- local actions = {delay,calfuc}
            -- local action = wolf.DoSequence:Create(unpack(actions))
            -- panel:RunAction(action)
            self.btn:Show()
            local Layout_action_mask = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_action_mask")
            Layout_action_mask:Hide()
            self:LayoutBtns()
            return
        end
        local item = items[idx]
        local pos = item:GetWorldPos()
        pos.x = pos.x + item:GetSize().x * item:GetWorldScale().x / 2 - img_effects:GetSize().x * img_effects:GetWorldScale().x / 2
        pos.y = pos.y + item:GetSize().y * item:GetWorldScale().y / 2 - img_effects:GetSize().y * img_effects:GetWorldScale().y / 2
        img_effects:SetWorldPos(pos)
        UIHelper.RunImageAction(img_effects)
        item:Show()
        idx = idx + 1
    end
    self.timer2 = wolf.TimerMgr:GetInstance():CreateTimer(ShowOneRewards, delayTime, false)
    
end

function GossipView:LayoutBtns( )
    local viewDatas = self.viewDatas
    local freeNum = viewDatas.maxFreeTimes - viewDatas.useFreeTimes
    local token = viewDatas.propsInfo
    local cost_time = viewDatas.maxBuyTimes - viewDatas.useBuyTimes
    local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)

    local btn_once = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_once")
    UIbtn.MakeBtn(btn_once, "gossips_hang_once", function ( ... )
        self.panel_btns:Hide()
        GossipMgr.HangOnce(true)
    end)

    local btn_five = wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_five")
    local num = math.min(cost_time,5)
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("gossips_hang_tip"),num)
    UIbtn.MakeBtn(btn_five, texts, function ( ... )
        self.panel_btns:Hide()
        GossipMgr.HangFive(num,true)
    end)

    local img_diamond_once_bg = wolf.UnitUIMgr:GetUINode(self.panel_btns, "img_diamond_once_bg")
    local label_free = wolf.UnitUIMgr:GetUINode(img_diamond_once_bg, "label_free")
    label_free:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1") .." "..tostring(freeNum))
    local img_diamond = wolf.UnitUIMgr:GetUINode(img_diamond_once_bg, "img_diamond")
    img_diamond:SetImageInfo("icon_yuanbao")
    local label_value = wolf.UnitUIMgr:GetUINode(img_diamond_once_bg, "label_value")
    label_value:SetTextStr(tostring(viewDatas.nextCost))
    if GossipMgr.CheckCost(1) then
        label_value:SetTextColor(cc.c4b(255, 255, 255, 255))
    else
        label_value:SetTextColor(cc.c4b(255, 10, 10, 255))
    end

    img_diamond:SetLocalScale(1.0)
    if freeNum > 0 then
        label_free:Show()
        img_diamond:Hide()
        label_value:Hide()
    elseif token.num > 0 then
        label_free:Hide()
        img_diamond:SetImageInfo(token.pic)
        img_diamond:SetLocalScale(0.3)
        label_value:SetTextStr(token.num)
        img_diamond:Show()
        label_value:Show()
    else
        label_free:Hide()
        img_diamond:Show()
        label_value:Show()
    end

    local label = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_token_bg/label")
    label:SetTextStr(tostring(token.num))

    local img_diamond_five_bg = wolf.UnitUIMgr:GetUINode(self.panel_btns, "img_diamond_five_bg")
    local label_free = wolf.UnitUIMgr:GetUINode(img_diamond_five_bg, "label_free")
    label_free:Hide()
    local label_value = wolf.UnitUIMgr:GetUINode(img_diamond_five_bg, "img_diamond/label_value")
    label_value:SetTextStr(tostring(viewDatas.nextFiveCost))

    if GossipMgr.CheckCost(cost_time) then
        label_value:SetTextColor(cc.c4b(255, 255, 255, 255))
    else
        label_value:SetTextColor(cc.c4b(255, 10, 10, 255))
    end
    --self.o_pos["img_diamond_once_bg"]
    if vipLevel < 7 or cost_time < 2 then
        btn_once:SetLocalPos(cc.p(self.o_pos["btn_once"].x + 170,self.o_pos["btn_once"].y))
        img_diamond_once_bg:SetLocalPos(cc.p(self.o_pos["img_diamond_once_bg"].x + 170,self.o_pos["img_diamond_once_bg"].y))
        btn_five:Hide()
        img_diamond_five_bg:Hide()
    elseif vipLevel >= 7 and self.left_times > 0 then
        btn_once:SetLocalPos(cc.p(self.o_pos["btn_once"]))
        img_diamond_once_bg:SetLocalPos(cc.p(self.o_pos["img_diamond_once_bg"]))
        btn_five:Show()
        img_diamond_five_bg:Show()
    end
    local tip_panel = wolf.UnitUIMgr:GetUINode(self.panel_btns,"panel_tips")
    local tip_label = wolf.UnitUIMgr:GetUINode(tip_panel,"label_tips")
    --"今日"..wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(index)).."剩余"..(data.vipMaxNum + data.freeNum - data.prayNum).."次"
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("gossips_pray_tip"),freeNum + cost_time)
    tip_label:SetTextStr(texts)
    self.panel_btns:Show()
end

function GossipView:ClearTimer( idx )

    if idx then
        local target = self["timer"..idx]
        if target then
            target:TimerOver()
        end
        self["timer"..idx] = nil
    else
        if self.timer1 then
            self.timer1:TimerOver()
        end
        self.timer1 = nil

        if self.timer2 then
            self.timer2:TimerOver()
        end
        self.timer2 = nil
    end
end

function GossipView:ResetPos( )
    self.btn:Hide()
    self.label:Hide()
    self:ClearTimer()
    local clip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/clip_panel")
    local panel_right = wolf.UnitUIMgr:GetUINode(clip, "panel_right")
    panel_right:Hide()
    local panel = wolf.UnitUIMgr:GetUINode(panel_right, "panel_reward")
    panel:RemoveAllAction()
    local img_effects = wolf.UnitUIMgr:GetUINode(panel, "img_effects")
    img_effects:Hide()
    self:RefreshView(self.viewDatas)
    self:SetBtnsVisible(true)
    local panel_gossip = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_gossip")
    panel_gossip:SetLocalScale(cc.p(1.0,1.0))
    panel_gossip:SetLocalPos(cc.p(0,0))
    local img_main = wolf.UnitUIMgr:GetUINode(panel_gossip, "img_main")
    img_main:SetLocalRotate(0)
    local img_gossip = wolf.UnitUIMgr:GetUINode(panel_gossip, "img_gossip")
    img_gossip:SetLocalRotate(0)
    local Layout_action_mask = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_action_mask")
    Layout_action_mask:Hide()
    self.panel_btns:Hide()
end

function GossipView:ShowVipTip( cur,next )
    local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
    local title = wolf.TranslateMgr:GetInstance():GetText("gossips_hang")
    local tips = Utils.CombinationRichText("sacrifice_vip_tip1",{temp = "new_common",size = 24},
                Utils.CombinationRichText(tostring(vipLevel),{temp = "new_ts4",size = 24}),
                Utils.CombinationRichText(title,{temp = "new_common",size = 24}),
                Utils.CombinationRichText(cur,{temp = "new_ts4",size = 24})
                )

    if cur == next then
        vipLevel = vipLevel - 1
    end

    local extern_tips = Utils.CombinationRichText("sacrifice_vip_tip2",{temp = "new_common",size = 24},
                Utils.CombinationRichText(tostring(vipLevel + 1),{temp = "new_ts2",size = 24}),
                Utils.CombinationRichText(next,{temp = "new_ts2",size = 24})
                )
    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
    Common.Pack(title, tips, extern_tips--[[txt2]], wolf.TranslateMgr:GetInstance():GetText("sacrifice_show_vip"), GossipMgr.ShowVIPView))
end

function GossipView:ShowRewards( datas )
    local rewards = {}
    for i=1,#datas do
        local item = datas[i]
        for i=1,#item.reward do
            local reward = item.reward[i]
            rewards[#rewards + 1] = reward
        end
    end
    Utils.ShowRewards(rewards,function ( ... )
        
    end)
end

return GossipView
