local TreasureHallCtrl = class("TreasureHallCtrl")

function TreasureHallCtrl:ctor()
	self.hallInfoList = {}     -- 数组
    self.hallInfoIDList = {}   -- ID为key
end

function TreasureHallCtrl:Start()
    local function Response()
    	self:ResponseHallInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Treasure_Hall_Info, Response)
end

function TreasureHallCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Treasure_Hall_Info)
end

function TreasureHallCtrl:ResponseHallInfo()
    if table.nums(self.hallInfoList) == 0 then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                for _, info in ipairs(recv_data.data) do
                    local hallInfo = (require "src.app.treasureHall.data.TreasureHallData").new()
                    hallInfo:SetData(info)
                    if not self.hallInfoIDList[hallInfo.group] then
                        self.hallInfoIDList[hallInfo.group] = {}
                    end
                    table.insert(self.hallInfoIDList[hallInfo.group], hallInfo)
                end
                --
                for id, info in pairs(self.hallInfoIDList) do
                    table.insert(self.hallInfoList, info)
                end
                --
                DoEvent.ResponseEvent(Evt.Evt_Treasure_Hall_Info, table.nums(self.hallInfoList))
            else  
                DoEvent.ResponseEvent(Evt.Evt_Treasure_Hall_Info)
            end
        end
        Network.Send_A("precious@enterHouse", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Treasure_Hall_Info, table.nums(self.hallInfoList))
    end	
end

------------------------------------------------------------------------------------------

function TreasureHallCtrl:GetTreasureHallList()
    return self.hallInfoList
end

function TreasureHallCtrl:GetFirstUnActivePage()
    for idx, tInfo in ipairs(self.hallInfoList) do
        for _, info in ipairs(tInfo) do
            if not info.isActivated then
                return idx, info.id
            end
        end
    end
    return #self.hallInfoList, nil
end

function TreasureHallCtrl:GetInfoByPage(page)
    if not page then
        return nil
    elseif page < 0 or page > #self.hallInfoList then
        return nil
    else
        return self.hallInfoList[page]
    end
end

function TreasureHallCtrl:SetHallInfoActivated(group, id)
    for _, info in ipairs(self.hallInfoIDList[group]) do
        if id == info.id then
            info.isActivated = true
            return
        end
    end
end

return TreasureHallCtrl