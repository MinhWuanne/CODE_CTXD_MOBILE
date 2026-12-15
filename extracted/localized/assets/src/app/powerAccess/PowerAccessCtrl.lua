local PowerAccessCtrl = class("PowerAccessCtrl")

function PowerAccessCtrl:ctor()
	self.mineInfo = {}
	self.compareInfo = {}
    self.score_recommend = {}
    self.compareID = nil
end

function PowerAccessCtrl:Start()
    local function Response(pId)
    	self:ResponsePowerAccess(pId)
    end
    DoEvent.AddListenEvent(Evt.Evt_PowerAccess_List, Response)
end

function PowerAccessCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_PowerAccess_List)
end

function PowerAccessCtrl:ResponsePowerAccess(pId)
    if not self.compareInfo[pId] then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if recv_data.data.self then
                	self.mineInfo = recv_data.data.self
                    self.compareInfo[recv_data.data.self.playerId] = recv_data.data.self
                end
            	self.compareInfo[recv_data.data.compareTo.playerId] = recv_data.data.compareTo
                self.compareID = recv_data.data.compareTo.playerId
                --
                self:SetScore()
                self:SetRecommend()
                --
                DoEvent.ResponseEvent(Evt.Evt_PowerAccess_List)
            else  
                DoEvent.ResponseEvent(Evt.Evt_PowerAccess_List)
            end
        end
        Network.Send_A("hero@getCultivationScoreInfo", {playerId = pId}, Recv)
    else
        self.compareID = pId
        DoEvent.ResponseEvent(Evt.Evt_PowerAccess_List)
    end	
end

function PowerAccessCtrl:SetScore()
    self.score_recommend = {}
    local compareInfo = self:GetCompareInfoByID()

    local function GetPoint(minePt, otherPt)
        if otherPt == 0 then
            if minePt == 0 then
                return 0, 0
            else
                return 100, 0
            end
        else
            local a = minePt/otherPt
            if a >= 1 then
                return 100, math.floor(1/a*100)
            else
                return math.floor(a*100), 100
            end
        end
    end
    for id, info in pairs(self.mineInfo.items) do
        for i, v in ipairs(info.arrays) do
            local other_arr = compareInfo.items[id]["arrays"]
            local mine_pt = v.point
            local other_pt = other_arr[i].point
            v.score, other_arr[i].score = GetPoint(mine_pt, other_pt)
            if v.score ~= 0 and other_arr[i].score ~= 0 then -- 剔除双0的数据
                self.score_recommend[id.."_"..i] = v.score
            end
        end
    end
end

function PowerAccessCtrl:SetRecommend()
    local function GetTwoMinKey()
        if self.compareID == PlayerData.id then
            return "1_1", "1_2"
        else
            local key1, key2 = "1_1", "1_1"
            local min1, min2 = self.score_recommend[key1], self.score_recommend[key2]
            for k, v in pairs(self.score_recommend) do
                if min1 and min2 then
                    if v < min1 then
                        min2 = min1
                        min1 = v
                        key2 = key1
                        key1 = k
                    else
                        if v < min2 then
                            min2 = v
                            key2 = k
                        elseif v == min2 and min1 == min2 then
                            min2 = v
                            key2 = k
                        end
                    end
                else
                    min1, min2 = v, v
                    key1, key2 = k, k
                end
            end
            return key1, key2
        end
    end
    local key1, key2 = GetTwoMinKey()
    local t1 = string.split(key1, "_")
    local t2 = string.split(key2, "_")
    for k1, v1 in ipairs(self.mineInfo.items) do
        for k2, v2 in ipairs(v1.arrays) do
            if k1 == tonumber(t1[1]) and k2 == tonumber(t1[2]) or
                k1 == tonumber(t2[1]) and k2 == tonumber(t2[2]) then
                v2.recommend = true
            else
                v2.recommend = false
            end
        end
    end
end

function PowerAccessCtrl:GetCompareInfoByID(playerId)
    playerId = playerId or self.compareID
	return self.compareInfo[playerId]
end

function PowerAccessCtrl:GetMineInfo()
	return self.mineInfo
end

return PowerAccessCtrl