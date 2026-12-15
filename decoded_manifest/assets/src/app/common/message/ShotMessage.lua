local ShotMessage = class("ShotMessage")

--[[
    parent      弹幕的父节点
    speed       弹幕的位移速度
    row         弹幕的行数
    duration    弹幕的发射间隔
]]

function ShotMessage:ctor( parent,speed,row,duration )
    self.size = parent:GetSize()
    self.parent = parent
    self.row = row
    self.item_infos = {}
    local start_pos = nil
    local row_size = self.size.y / row
    start_pos = cc.p(self.size.x,self.size.y - row_size)
    self.item_infos[1] = {pos = cc.p(start_pos.x,start_pos.y), items = {} , priority = 1000} 
    for i=2,row do
        start_pos.y = start_pos.y - row_size
        self.item_infos[i] = {pos = cc.p(start_pos.x,start_pos.y), items = {}, priority = 1000}
    end
    self.speed = speed
    self.duration = duration
    self.loop = 0
    self.overlapping = true
    self.item_count = 0
end

function ShotMessage:SetLoop( loop )
    if type(loop) ~= "number" then
        loop = 0
    end
    self.loop = loop
    if self.loop < 0 then
        self.loop = 99999  
    end
end

function ShotMessage:SetOverlapping( overlapping )
    self.overlapping = overlapping
end

function ShotMessage:SetShotDatas( datas )
    self.datas = datas
end

function ShotMessage:AddShotData( data,insert )
    self.datas = self.datas or {}
    if insert then
        table.insert(self.datas, self.play_idx + 1, data)
        if self.origDatas then
            table.insert(self.origDatas, 1, data)
        end
    else
        self.datas[#self.datas + 1] = data
        if self.origDatas then
            table.insert(self.origDatas, data)
        end
    end
end

function ShotMessage:ShieldDiffNation(isShield)
    if self.origDatas then
        self.datas = clone(self.origDatas)
    end
    if not isShield then
    else
        if self.datas and 0 ~= #self.datas then
            self.origDatas = clone(self.datas)
            local _t = {}
            for _, data in ipairs(self.datas) do
                if PlayerData.force == data.forceId then
                    table.insert(_t, data)
                end
            end
            self.datas = _t
        end
    end
end

function ShotMessage:StartShot(  )
    self.play_idx = 0
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
        self:Shoting()
    end, self.duration, false)
end

function ShotMessage:StopShot(  )
    if self.timer then
        self.timer:TimerOver()
    end
    self.item_count = 0
    self.timer = nil
    for i=1,#self.item_infos do
        local items = self.item_infos[i].items
        for k,item in pairs(items) do
            if item then
                item:Over()
                items[k] = nil
            end
        end
        self.item_infos[i].items = {}
        self.item_infos[i].priority = 1000
    end
end

function ShotMessage:Shoting(  )
    self.play_idx = self.play_idx + 1
    local data = self.datas[self.play_idx]

    if not data then
        self.play_idx = self.play_idx - 1
        return
    end

    if not data.name then
        table.remove(self.datas,self.play_idx)
        self.play_idx = self.play_idx - 1
        return
    end

    self.last_row = self.cur_row
    local row = self:CheckRow()
    self.cur_row = row
    local item_infos = self.item_infos[row]
    local idx = #item_infos.items + 1
    local item = require("src.app.common.message.ShotMessageItem").new(data, item_infos.pos, self.parent)
    self.item_count = self.item_count + 1
    item_infos.items[idx] = item
    local pos = cc.p( item_infos.pos.x - self.size.x, item_infos.pos.y)
    item:StartFly(self.speed,pos,function ( ... )
        item_infos.items[idx] = nil
        self.item_count = self.item_count - 1
        if self.item_count == 0 and self.loop > 0 then
            self.play_idx = 0
            self.loop = self.loop - 1
            self:Shoting()
        end
    end)
end

function ShotMessage:CheckRow( )
    local row = self:SelectRow()
    local item_infos = self.item_infos[row]

    if not self.overlapping and #item_infos.items > 0 then
        local offset = 800
        local time = offset / self.speed 
        local start_idx = (time / self.duration) * 2
        local find = false
        
        while not find do 
            item_infos = self.item_infos[row]
            local count = #item_infos.items
            find = true
            local start = math.max(count - 1,1)
            local _end = math.max(count - 1 - start_idx,1)
            for i=  start, _end,-1 do
                local item = item_infos.items[i]
                if item then
                    local pos = item:GetPos()
                    if pos.x + offset >= item_infos.pos.x then
                        find = false
                        break
                    end
                end
            end

            if find then

            else
                local range = {max = self.row,min = 1}
                if row > self.row / 2 then
                    range.max = row - 1
                else
                    range.min = row + 1
                end
                row = self:SelectRow(range)
            end
        end
    end
    return row
end

function ShotMessage:SelectRow( range )
    range = range or {max = self.row,min = 1}
    local row = nil
    row = math.random(range.min,range.max)
    return row
end

return ShotMessage