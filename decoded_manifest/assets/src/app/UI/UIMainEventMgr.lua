local UIMainEventMgrFrontType = {
    ShowAll = 1
}

local UIMainEventMgrState = {
    Nomal = 1,
    HideOther = 2
}

local UIMainEventMgr = class("PlayerBattleNext",{})

function UIMainEventMgr:ctor( )
    self:Clear()
end

function UIMainEventMgr:BindPanel( panel )
    self:Clear()
    self.panel = panel
end

function UIMainEventMgr:BindBg( bg )
    -- self.bg = bg
end

function UIMainEventMgr:BindVisibleBtnItem( btn,func )
    self.btn_item = btn
    self.panel:AddChild(self.btn_item)
    self.change_func = func
end

function UIMainEventMgr:SetBtnVisible( state )
    if not self.is_playing then
        if state then
            self.btn_item:Show()
        else
            self.btn_item:Hide()
        end
    end
end

function UIMainEventMgr:ChangeVisible(  )
    if self.is_playing then
        return
    end
    self.is_playing = true
    if UIMainEventMgrState.Nomal == self.state then
        self:_HideOthers()
    else
        self:_ShowAll()
    end
end

function UIMainEventMgr:_ShowAll(  )
    local start = self.types[UIMainEventMgrFrontType.ShowAll]._end + 1
    local fade_time = 0.2
    local action = wolf.DoFadeOut:Create(fade_time)
    self.btn_item:RunAction(action)
    local count = 2
    local len = table.nums(self.items)
    for i=start,len - self.dis_idx do
        local item = self.items[i]
        local delay = wolf.DoDelayTime:Create(count * fade_time)
        local fade = wolf.DoFadeIn:Create(fade_time)
        local action = wolf.DoSequence:Create(delay,fade)
        item.node:Show()
        item.node:RunAction(action)
        count = count + 1
    end
    Utils.Delay(function ( ... )
        self:LayoutItems()
        local action = wolf.DoFadeIn:Create(fade_time)
        self.btn_item:RunAction(action)
        self.change_func(true)
        self.is_playing = false
    end,count * fade_time)
    self.state = UIMainEventMgrState.Nomal
end

function UIMainEventMgr:_HideOthers(  )
    local start = self.types[UIMainEventMgrFrontType.ShowAll]._end + 1
    local fade_time = 0.2
    local action = wolf.DoFadeOut:Create(fade_time)
    self.btn_item:RunAction(action)
    local count = 2
    local len = table.nums(self.items)
    for i=len,start,-1 do
        local item = self.items[i]
        local delay = wolf.DoDelayTime:Create(count * fade_time)
        local fade = wolf.DoFadeOut:Create(fade_time)
        local action = wolf.DoSequence:Create(delay,fade)
        action:AddEventLua(Evt.Evt_Core_DoAction_Over, function ( ... )
            item.node:Hide()
        end)
        item.node:RunAction(action)
        count = count + 1
    end
    Utils.Delay(function ( ... )
        self:LayoutItems()
        local action = wolf.DoFadeIn:Create(fade_time)
        self.btn_item:RunAction(action)
        self.change_func(false)
        self.is_playing = false
    end,count * fade_time)
    self.state = UIMainEventMgrState.HideOther
end

function UIMainEventMgr:Clear(  )
    if self.panel then
        self.panel = nil
    end
    self.items = {}
    self.types = {}

    local temp = {}
    temp.start = 1
    temp._end = 0
    temp.visible = true
    temp.type = UIMainEventMgrFrontType.ShowAll
    self.dis_idx = 0
    self.types[UIMainEventMgrFrontType.ShowAll] = temp
    self.state = UIMainEventMgrState.Nomal
end

function UIMainEventMgr:AddItem( item,item_type,allways_show )

    if not self.panel then
        return
    end
    local item_info = {}
    self.types[item_type] = self.types[item_type] or {}
    self.types[item_type].type = item_type
    local idx = nil

    if not self.types[UIMainEventMgrFrontType.ShowAll] then
        local temp = {}
        temp.start = 1
        temp._end = 0
        temp.visible = true
        temp.type = UIMainEventMgrFrontType.ShowAll
        self.types[UIMainEventMgrFrontType.ShowAll] = temp
    end

    --第一个显示的
    if allways_show then
        idx = self.types[UIMainEventMgrFrontType.ShowAll]._end + 1
        self.types[UIMainEventMgrFrontType.ShowAll]._end = idx
        item_info.idx = idx
        self.types[item_type].front_items = self.types[item_type].front_items or {}
        self.types[item_type].front_items[#self.types[item_type].front_items + 1] = item_info
        item_info.is_front = true
    else
        idx = self.types[item_type] and self.types[item_type].start or nil
        local end_idx = self.types[item_type] and self.types[item_type]._end or #self.items
        if not idx then
            idx = #self.items + 1
            self.types[item_type] = {}
            self.types[item_type].start = idx
            self.types[item_type]._end = idx
            self.types[item_type].visible = true
        else
            idx = end_idx + 1
        end
    end 
    item_info.node = item
    item_info.type = item_type
    item_info.idx = idx
    table.insert(self.items,idx,item_info)
    self:CalculateIdxs()
    self.panel:AddChild(item)
    if UIMainEventMgrState.HideOther == self.state and not allways_show then
        item:Hide()
        item:RunAction(wolf.DoFadeOut:Create(0))
    end

    --重新布局
    self:LayoutItems()
    return item_info
end

function UIMainEventMgr:CalculateIdxs(  )
    local cur_type = nil
    local types = {}

    --先布局最开始的，在布局后面的
    local start = self.types[UIMainEventMgrFrontType.ShowAll]._end + 1

    for i= start,#self.items do
        local item = self.items[i]
        local _type = item.type
        if _type ~= cur_type then
            types[_type] = true
            if cur_type then
                self.types[cur_type]._end = i - 1
            end
            cur_type = _type
            self.types[cur_type] = self.types[cur_type] or {}
            self.types[cur_type].start = i
        end
    end
    if cur_type then
        self.types[cur_type]._end = #self.items
    end
    for k,v in pairs(self.types) do
        if not types[k] and k ~= UIMainEventMgrFrontType.ShowAll then
            self.types[k] = nil
        end
    end
end

--3,4
function UIMainEventMgr:RemoveItemIdx( idx )
    local item = self.items[idx]
    if item then
        table.remove(self.items,idx)
        if item.is_front then 
            self.types[UIMainEventMgrFrontType.ShowAll]._end = self.types[UIMainEventMgrFrontType.ShowAll]._end - 1
        end

        self:CalculateIdxs()
        item.node:LeaveParent()
        item.node:UnActive()
        self:LayoutItems()
    end
end

function UIMainEventMgr:LayoutItems( )
    local interval = cc.p(0,5)
    local total_size = self.panel:GetSize()
    local start_x = -interval.x
    local size = nil
    local row = 1
    local pos = cc.p(0,0)
    local bg_size = cc.p(0,0)
    for i=1,#self.items do
        local item = self.items[i].node
        size = item:GetSize()
        if start_x + interval.x + size.y > total_size.x then
            start_x = -interval.x
            row = row + 1
        end
        pos.x = start_x + interval.x
        pos.y = total_size.y - (row - 1) * interval.y - (row - 1) * self.items[1].node:GetSize().y - size.y
        item:SetLocalPos(pos)
        start_x = pos.x + size.y
        self.items[i].idx = i
    end

    if self.bg then
        UIHelper.SetUISize(self.bg,total_size.x,total_size.y - pos.y + interval. y)
        self.bg:SetLocalPos(cc.p(0,pos.y - interval. y))
    end

    self.dis_idx = 0
    for _,_type in pairs(self.types) do
        if not _type.visible and _type._end ~= 0 then
            self.dis_idx = self.dis_idx + _type._end - _type.start + 1
        end
    end

    local show_idx = nil
    if UIMainEventMgrState.HideOther == self.state then
        show_idx = self.types[UIMainEventMgrFrontType.ShowAll]._end
    else
        show_idx = #self.items - self.dis_idx
    end
    if self.btn_item and #self.items > 0 then
        local row_count = math.floor((total_size.x + interval.x) / (self.items[1].node:GetSize().y + interval.x))
        local row = math.floor(show_idx / row_count)
        local col =  show_idx % row_count
        pos.x = col * size.y + (col - 1) * interval.x
        pos.y = total_size.y - (row - 1) * interval.y - row * self.items[1].node:GetSize().y - self.btn_item:GetSize().y
        self.btn_item:SetLocalPos(pos)
    end

end

function UIMainEventMgr:ClearItems( )
    for i=1,#self.items do
        local item = self.items[i]
        item.node:LeaveParent()
        item.node:UnActive()
    end
    self.items = {}
    self.types = {}
end

--无效了，因为有特殊前置需求，所以调用改接口不会准确
function UIMainEventMgr:GetStartIdxByType( item_type )
    local idx = #self.items + 1

    if self.types[item_type] then
        idx = self.types[item_type].start
    end

    return idx
end
--1,3,3
function UIMainEventMgr:GetCurTypeSortTable(  )
    local target_idx = 1
    local cur_types = {}
    local count = #self.types
    while #cur_types < count do
        local table = nil
        local type = nil
        for k,t in pairs(self.types) do
            if t.start == target_idx then
                table = t
                type = k
                break
            end      
            if  t.start == 0 and t._end == 0 then
                count = count - 1
            end
        end

        -- if target_idx > #self.items then
        --     type = #self.types
        --     table = self.types[type]
        -- end 

        if table then
            cur_types[#cur_types + 1] = type
            target_idx = table._end + 1
        elseif count > #cur_types then
            assert(table ~= nil,"target_idx->"..target_idx.." not find")
            -- target_idx = target_idx + 1
        end
    end
    return cur_types
end

function UIMainEventMgr:SetFristType( t_type )
    local cur_types = self:GetCurTypeSortTable()
    if cur_types[1] == t_type or cur_types[1] == nil or not self.types[t_type] then
        if self.types[t_type] == nil then
            self.types[t_type] = {}
            self.types[t_type].start = 0
            self.types[t_type]._end = 0
        end
        return
    end

    local types = clone(cur_types)
    local idx = 0
    for i=2,#types do
        if types[i] == t_type then
            idx = i
            break
        end
    end
    table.remove(types,idx)
    table.insert(types,2,t_type)
    self:SwitchItemType(types)
end
--[[
+1+type [2]
| +node [userdata: 0x09036df8]
| +idx [1]
| +is_front [true]
+2+type [2]
| +node [userdata: 0x0738e6b8]
| +idx [2]
| +is_front [true]
+3+type [2]
| +node [userdata: 0x0736e110]
| +idx [3]
| +is_front [true]
+4+type [2]
| +node [userdata: 0x072f3560]
| +idx [4]
| +is_front [true]
+5+type [2]
| +node [userdata: 0x0cdbcd10]
| +idx [5]
| +is_front [true]
+6+type [3]
| +node [userdata: 0x08eb0d40]
| +idx [7]
+7 {.6}
]]
function UIMainEventMgr:SwitchItemType( types )
    local new_items = {}
    for i=1,#types do
        local type = types[i]
        local tar = self.types[type]
        local start_idx = tar.start
        local end_idx   = tar._end
        self.types[type].start = #new_items + 1
        for i=start_idx,end_idx do
            local item = self.items[i]
            new_items[#new_items + 1] = item
        end
        self.types[type]._end = #new_items
    end
    self.items = new_items
    self:CalculateIdxs()
    self:LayoutItems()
end

function UIMainEventMgr:SetVisibleItemsByType( item_type,visible )
    if not self.types[item_type] or self.types[item_type].start < 1  then
        if self.types[item_type] then
            self.types[item_type].visible = visible
        end
        return
    end

    local start = self.types[item_type].start
    local _end = self.types[item_type]._end
    self.types[item_type].visible = visible
    local idx = start
    self:LayoutItems()
    if UIMainEventMgrState.HideOther == self.state then
        return
    end

    for i=start,_end do
        local item = self.items[i]
        if visible then
            item.node:Show()
        else
            item.node:Hide()
        end
    end
end

function UIMainEventMgr:GetVisibleItemsByType( item_type )
    return self.types[item_type] and self.types[item_type].visible or nil
end

function UIMainEventMgr:GetItem( idx )
    local item = self.items[idx]
    if item then
        item = item.node
    end
    return item
end
function UIMainEventMgr.GetObj(  )
    local obj = UIMainEventMgr.new()
    return obj
end

return UIMainEventMgr