local EquipmentListCtrl = class("EquipmentListCtrl")

function EquipmentListCtrl:ctor()
    self.list = {}
    self.cnt = 0
end

function EquipmentListCtrl:Start()
    local function Response()
        self:ResponseTreasureList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Equip_List, Response)
end

function EquipmentListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Equip_List)
end

function EquipmentListCtrl:ResponseTreasureList()
    if 0 ~= #self.list then
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Equip_List, #self.list)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.list = recv_data.data
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Equip_List, #self.list)
            else
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Equip_List)
            end
    	end
    	Network.Send_A("equip@getEquipChips", {}, Recv)
    end
end

function EquipmentListCtrl:GetItemDefByVid( vid )
    local item = nil
    for i=1,#self.list do
        item = self.list[i]
        if item.bagVid == vid then
            break
        end
    end
    return item
end

function EquipmentListCtrl:GetSoulCnt(_tVid)
    local cnt = 0
    for _, vid in ipairs(_tVid) do
        if -1 ~= vid then
            local data = self:GetItemDefByVid(vid)
            cnt = cnt + data.transferNum 
        end
    end
    return cnt
end

function EquipmentListCtrl:GetEquipList()
    return self.list
end

function EquipmentListCtrl:GetTreasureDefByVid(bagVid)
    for _, v in ipairs(self.list) do
        if v.bagVid == bagVid then
            return v
        end
    end
    return nil
end

function EquipmentListCtrl:RemoveSoulDefByVid(bagVid)
    for k, v in ipairs(self.list) do
        if v.bagVid == bagVid then
            table.remove(self.list, k)
            break
        end
    end
end


return EquipmentListCtrl