WRoadModel = class("WRoadModel")
function WRoadModel:ctor(armyid,road)
    self.armyid     = armyid --部队Uid
    self.road       = road   --路线:{101,102}
    self.iscan      = true   --是否可到达
    
    self.gcircle    = nil    --绿圈
    self.rcircle    = nil    --红圈

    self.plist      = {}     --路线点集合
end

function WRoadModel:Start() end

function WRoadModel:Over()  end

--路线帧率
function WRoadModel:Update(delta)
    for k,wpoint in pairs(self.plist) do
        wpoint:Update(delta)
    end
end

--地图移动更新
function WRoadModel:UpdatePos()
    for k,wpoint in pairs(self.plist) do
        wpoint:UpdatePos(wpoint:GetWorldPos())
    end
    if self.gcircle then
        local pos = self.plist[#self.plist]:GetWorldPos()
        self.gcircle:SetLocalPos(pos)
    end
end

function WRoadModel:SetRoad(road)
    self.road = road
end

function WRoadModel:GetRoad()
    return self.road
end

--路线停止
function WRoadModel:StopRoad()
    if self.road then
        self.road = {self.road[1]}
    end
end

--设置部队是否可以到达
function WRoadModel:SetArrive(state,cityid)
    self.iscan  = state
    self.cityid = cityid
end

--刷新路线
function WRoadModel:UpdateRoad()
    WMiniMgr.ReturnLineById(self.armyid)
    self:ClearRoad()

    --部队不能到达
    if not self.iscan then
        if not self.rcircle then
            self.rcircle = WPoolMgr.BorrowCircle(true)
            local pos = WRoadMgr.GetCityPos(self.cityid)
            self.rcircle:SetLocalPos(pos)
        end
        return
    end

    --部队可以到达
    local stagecnt = #self.road
    if stagecnt > 1 then 
        for i=1, stagecnt-1 do
            local ln = WRoadMgr.GetRoad(self.road[i], self.road[i+1])
            local fm = WRoadMgr.GetCityPos(self.road[i])
            local to = WRoadMgr.GetCityPos(self.road[i+1])
            WMiniMgr.DrawLine(self.armyid,fm,to)

            local function CheckMiss(id)
                for i,wmodel in ipairs(self.plist) do
                    if i <= id then
                        wmodel:LeaveParent()
                    end
                end
            end

            local function DrawPoint(j,ln)
                local wpoint = WPointModel.new(#self.plist+1,ln[j],self.armyid,CheckMiss)
                wpoint:UpdatePos(ln[j])
                table.insert(self.plist,wpoint)
            end

            for j=1, #ln-1 do
                if j == 1 and i == 1 then
                    DrawPoint(j,ln)
                end
                if j > 1 then
                    DrawPoint(j,ln)
                end
            end

            if i ~= 1 then
                if ln[1] ~= nil and ln[2] ~= nil then
                    table.insert(self.plist,WDireModel.new(#self.plist+1,ln[1],ln[2],self.armyid,false))
                end
            end
            
            if i == (stagecnt-1) then
                table.insert(self.plist,WDireModel.new(#self.plist+1,ln[#ln-1],ln[#ln],self.armyid,true))
                self.gcircle = WPoolMgr.BorrowCircle(false)
                self.gcircle:SetLocalPos(ln[#ln])
            end
        end
    else
        self:ClearGCircle()
    end
end

function WRoadModel:ClearRoad()
    self:ClearGCircle()
    self:ClearRCircle()
    self:ClearPoints()
end

function WRoadModel:ClearPoints()
    for k,wpoint in pairs(self.plist) do
        wpoint:LeaveParent()
    end
    self.plist = {}
end

function WRoadModel:ClearRCircle()
    if self.rcircle then
        WPoolMgr.ReturnCircle(self.rcircle)
        self.rcircle = nil
    end
end

function WRoadModel:ClearGCircle()
    if self.gcircle then
        WPoolMgr.ReturnCircle(self.gcircle)
        self.gcircle = nil
    end
end

function WRoadModel:Free()
    self:ClearRoad()
    self.armyid     = nil
    self.road       = nil
    self.plist      = nil
    self.gcircle    = nil
    self.rcircle    = nil
    self.iscan      = nil
end