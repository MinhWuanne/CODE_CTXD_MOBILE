PRoadModel = class("PRoadModel")
function PRoadModel:ctor(armyid,road)
    self.armyid     = armyid --部队Uid
    self.road       = road   --路线:{101,102}
    self.iscan      = true   --是否可到达
    
    self.gcircle    = nil    --绿圈
    self.rcircle    = nil    --红圈

    self.plist      = {}     --路线点集合
end

function PRoadModel:Start() end

function PRoadModel:Over()  end

--路线帧率
function PRoadModel:Update(delta)
    for k,wpoint in pairs(self.plist) do
        wpoint:Update(delta)
    end
end

--地图移动更新
function PRoadModel:UpdatePos()
    for k,wpoint in pairs(self.plist) do
        wpoint:UpdatePos(wpoint:GetWorldPos())
    end
    if self.gcircle then
        local pos = self.plist[#self.plist]:GetWorldPos()
        self.gcircle:SetLocalPos(pos)
    end
end

function PRoadModel:SetRoad(road)
    self.road = road
end

function PRoadModel:GetRoad()
    return self.road
end

--路线停止
function PRoadModel:StopRoad()
    if self.road then
        self.road = {self.road[1]}
    end
end

--设置部队是否可以到达
function PRoadModel:SetArrive(state,cityid)
    self.iscan  = state
    self.cityid = cityid
end

--刷新路线
function PRoadModel:UpdateRoad()
    WMiniMgr.ReturnLineById(self.armyid)
    self:ClearRoad()

    --部队不能到达
    if not self.iscan then
        if not self.rcircle then
            self.rcircle = WPoolMgr.BorrowCircle(PViewMgr.RoadNd,true)
            local pos = PRoadMgr.GetCityPos(self.cityid)
            self.rcircle:SetLocalPos(pos)
        end
        return
    end

    --部队可以到达
    local stagecnt = #self.road
    if stagecnt > 1 then 
        for i=1, stagecnt-1 do
            local ln = PRoadMgr.GetRoad(self.road[i], self.road[i+1])
            local fm = PRoadMgr.GetCityPos(self.road[i])
            local to = PRoadMgr.GetCityPos(self.road[i+1])
            WMiniMgr.DrawLine(self.armyid,fm,to)

            local function CheckMiss(id)
                for i,wmodel in ipairs(self.plist) do
                    if i <= id then
                        wmodel:LeaveParent()
                    end
                end
            end

            local function DrawPoint(j,ln)
                local wpoint = PPointModel.new(#self.plist+1,ln[j],self.armyid,CheckMiss)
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
                table.insert(self.plist,PDireModel.new(#self.plist+1,ln[1],ln[2],self.armyid,false))
            end
            
            if i == (stagecnt-1) then
                table.insert(self.plist,PDireModel.new(#self.plist+1,ln[#ln-1],ln[#ln],self.armyid,true))
                self.gcircle = WPoolMgr.BorrowCircle(PViewMgr.RoadNd,false)
                self.gcircle:SetLocalPos(ln[#ln])
            end
        end
    else
        self:ClearGCircle()
    end
end

function PRoadModel:ClearRoad()
    self:ClearGCircle()
    self:ClearRCircle()
    self:ClearPoints()
end

function PRoadModel:ClearPoints()
    for k,wpoint in pairs(self.plist) do
        wpoint:LeaveParent()
    end
    self.plist = {}
end

function PRoadModel:ClearRCircle()
    if self.rcircle then
        WPoolMgr.ReturnCircle(self.rcircle)
        self.rcircle = nil
    end
end

function PRoadModel:ClearGCircle()
    if self.gcircle then
        WPoolMgr.ReturnCircle(self.gcircle)
        self.gcircle = nil
    end
end

function PRoadModel:Free()
    self:ClearRoad()
    self.armyid     = nil
    self.road       = nil
    self.plist      = nil
    self.gcircle    = nil
    self.rcircle    = nil
    self.iscan      = nil
end