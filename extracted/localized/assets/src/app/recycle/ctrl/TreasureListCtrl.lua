local TreasureListCtrl = class("TreasureListCtrl")

function TreasureListCtrl:ctor()
    self.list = {}
    self.cnt = 0
end

function TreasureListCtrl:Start()
    local function Response()
        self:ResponseTreasureList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Treasure_List, Response)
end

function TreasureListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Treasure_List)
end

function TreasureListCtrl:ResponseTreasureList()
    if 0 ~= #self.list then
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Treasure_List, #self.list)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.list = NEquipmentData.FilterAddList(recv_data.data.treasureList, "heroVid")
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Treasure_List, #self.list)
            else
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Treasure_List)
            end
    	end
    	Network.Send_A("treasure@getCanRebornList", {}, Recv)
    end
end

function TreasureListCtrl:GetTreasureList()
    return self.list
end

function TreasureListCtrl:GetTreasureDefByVid(bagVid)
    for _, v in ipairs(self.list) do
        if v.bagVid == bagVid then
            return v
        end
    end
    return nil
end

function TreasureListCtrl:RemoveTreasureDefByVid(bagVid)
    for k, v in ipairs(self.list) do
        if v.bagVid == bagVid then
            table.remove(self.list, k)
            break
        end
    end
end


return TreasureListCtrl