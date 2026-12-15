local ItemCtrl = class("ItemCtrl")

function ItemCtrl:ctor()
    self.itemInfo = {}

    self.itemInfoID = nil
end

function ItemCtrl:Start()
    local function Response(bagVid)
        self:ResponseItemInfo(bagVid)
    end
    DoEvent.AddListenEvent(Evt.Evt_BagView_ItemInfo, Response)
end

function ItemCtrl:Over()
    if self.itemInfoID then
        Network.Remove_B(self.itemInfoID)
        self.itemInfoID = nil
    end
    DoEvent.RemoveListenEvent(Evt.Evt_BagView_ItemInfo)
end

function ItemCtrl:ResponseItemInfo(bagVid)
    if not self.itemInfo[bagVid] then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local item_info = require("src.app.bag.data.ItemData").new(recv_data.data)
                self.itemInfo[bagVid] = item_info
                DoEvent.ResponseEvent(Evt.Evt_BagView_ItemInfo, item_info)
            else
                DoEvent.ResponseEvent(Evt.Evt_BagView_ItemInfo)
            end
        end
        self.itemInfoID = Network.Send_B("getItemDetailInfo", {bagVid = bagVid}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_BagView_ItemInfo, self.itemInfo[bagVid])
    end
end

function ItemCtrl:GetItemInfo(bagVid)
    return self.itemInfo[bagVid]
end

function ItemCtrl:ResetItemNum(bagVid, num)
    self.itemInfo = {}
end

return ItemCtrl

