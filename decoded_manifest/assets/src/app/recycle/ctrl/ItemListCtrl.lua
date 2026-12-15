local ItemListCtrl = class("ItemListCtrl")

function ItemListCtrl:ctor()
    self.list = {}
    self.cnt = 0
end

function ItemListCtrl:Start()
    local function Response()
        self:ResponseTreasureList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Item_List, Response)
end

function ItemListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Item_List)
end
--bag@decomposeBag
--Evt_Recycle_Equip_List
--Evt_Recycle_Item_List
function ItemListCtrl:ResponseTreasureList()
    if 0 ~= #self.list then
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Item_List, #self.list)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.list = recv_data.data
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Item_List, #self.list)
            else
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Item_List)
            end
    	end
    	Network.Send_A("bag@getSomeTypeInfo", {}, Recv)
    end
end

function ItemListCtrl:GetItemDefByVid( vid )
    local item = nil
    for i=1,#self.list do
        item = self.list[i]
        if item.info.bagVid == vid then
            break
        end
    end
    return item
end

function ItemListCtrl:GetSoulCnt(_tVid)
    local rewards = {}
    for _, vid in ipairs(_tVid) do
        if -1 ~= vid then
            local data = self:GetItemDefByVid(vid)
            rewards = self:AddItemReturnCnt( data.returnedItem, rewards, data.info.num)
        end
    end
    return rewards
end

function ItemListCtrl:AddItemReturnCnt( items,rewards,num )
    for i=1,#items do
        local item = items[i]
        local type = item.type
        local id = item.itemId
        local key = type.."_"..id
        if rewards[key] then
            rewards[key].num = rewards[key].num + item.num * num
        else
            rewards[key] = {["type"] = type,["id"] = id,["pic"] = item.pic}
            rewards[key].num = item.num * num
        end
    end
    return rewards
end

function ItemListCtrl:GetEquipList()
    return self.list
end

function ItemListCtrl:GetTreasureDefByVid(bagVid)
    for _, v in ipairs(self.list) do
        if v.info.bagVid == bagVid then
            return v
        end
    end
    return nil
end

function ItemListCtrl:RemoveSoulDefByVid(bagVid)
    for k, v in ipairs(self.list) do
        if v.info.bagVid == bagVid then
            table.remove(self.list, k)
            break
        end
    end
end


return ItemListCtrl