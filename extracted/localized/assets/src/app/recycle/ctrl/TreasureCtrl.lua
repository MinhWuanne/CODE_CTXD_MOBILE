local TreasureCtrl = class("TreasureCtrl")

function TreasureCtrl:ctor()
    self.list = {}
    self.infoList = {}
    self.cnt = 0
end

function TreasureCtrl:Start()
    local function Response()
        self:ResponseTreasureList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Treasure, Response)
end

function TreasureCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Treasure)
end

function TreasureCtrl:ResponseTreasureList()
    if 0 ~= #self.list then
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Treasure, #self.list)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.list = recv_data.data
                for _, v in ipairs(self.list) do
                    table.insert(self.infoList, v.info)
                end
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Treasure, #self.list)
            else
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Treasure)
            end
    	end
    	Network.Send_A("treasure@getTreasureChips", {}, Recv)
    end
end

function TreasureCtrl:GetTreasureList()
    return self.list
end

function TreasureCtrl:GetTreasureInfoList()
    return self.infoList
end


function TreasureCtrl:GetTreasureDefByVid(bagVid)
    for _, v in ipairs(self.list) do
        if v.info.bagVid == bagVid then
            return v
        end
    end
    return nil
end

function TreasureCtrl:GetRewards( sel_bagVid )
    self.rewards = {}
    for idx=1,#sel_bagVid do

        if sel_bagVid[idx] ~= -1 then
            for i=1,#self.list do
                local vid = self.list[i].info.bagVid
                if vid == sel_bagVid[idx] then
                    for _, info in ipairs(self.list[i].tranferList) do
                        self.rewards[#self.rewards + 1] = info
                    end
                    break
                end
            end
        end
    end
    return self.rewards
end

function TreasureCtrl:RemoveTreasureDefByVid(bagVid)

    for idx=1,#bagVid do
        if bagVid[idx] ~= -1 then
            for i=1,#self.list do
                local vid = self.list[i].info.bagVid
                if vid == bagVid[idx] then
                    table.remove(self.list, i)
                    table.remove(self.infoList, i)
                    break
                end
            end
        end
    end
end


return TreasureCtrl