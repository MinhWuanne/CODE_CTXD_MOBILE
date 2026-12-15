BagMgr = tableEx("BagMgr", BagMgr)

BagMgr.ITEM_VID_NONE = -1

BagMgr.TabType = {
    Type_All = 0,
    Type_Consumble = 1,
    Type_Equipment = 2,
    Type_Material = 3,
    Type_Chip = 4,
    Type_Deco = 5,
    Type_Gem = 6,
    Type_UnKnown = 9999,
}

function BagMgr.Alloc()
    BagMgr.layout_main = nil
    BagMgr.ui_sell = nil
    BagMgr.ui_use = nil
    BagMgr.ui_merge = nil

    BagMgr.bagView = nil
    BagMgr.BagCtrl = nil
    BagMgr.ItemCtrl = nil
end

function BagMgr.Init()
end

function BagMgr.Free()
end

function BagMgr.Start(tab_idx)
    BagMgr.layout_main = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/bag.layout")

    BagMgr.ui_bag = wolf.UnitUIMgr:GetUINode(BagMgr.layout_main, "layout/root")
    BagMgr.ui_sell = wolf.UnitUIMgr:GetUINode(BagMgr.layout_main, "layout_sell/root")
    BagMgr.ui_use = wolf.UnitUIMgr:GetUINode(BagMgr.layout_main, "layout_use/root")
    BagMgr.ui_merge = wolf.UnitUIMgr:GetUINode(BagMgr.layout_main, "layout_merge/root")

    BagMgr.BagCtrl = require("src.app.bag.ctrl.BagCtrl").new()
    BagMgr.BagCtrl:Start()
    BagMgr.ItemCtrl = require("src.app.bag.ctrl.ItemCtrl").new()
    BagMgr.ItemCtrl:Start()

    BagMgr.ShowBagView(tab_idx)
end

function BagMgr.Over()
    if BagMgr.bagView then
        BagMgr.bagView:Over()
        BagMgr.BagCtrl:Over()
        BagMgr.ItemCtrl:Over()
    end
    if BagMgr.layout_main then
        wolf.UnitUIMgr:GetInstance():RemoveUI(BagMgr.layout_main)
    end
    BagMgr.Alloc()
end

function BagMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/bag.layout")
    BagMgr.Alloc()
end

function BagMgr.ShowBagView(tab_idx)
    BagMgr.bagView = (require "src.app.bag.view.BagView").new(BagMgr.ui_bag)
    BagMgr.bagView:Start(tab_idx)
    UITitle.SetTitle("BagMgr", "bag.layout", 3, "title_beibao")
end

---------------------------------------------------------------------------

function BagMgr.SellItem(item_vid, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MessageInfo.ShowMsgError("bag_item_sold")
            
            BagMgr.BagCtrl:ResetBagItemNum(item_vid, num)
            BagMgr.ItemCtrl:ResetItemNum(item_vid, num)

            if callback then
                callback()
            end
        end
    end

    Network.Send_A("sell", {["bagVid"] = item_vid, ["num"] = num}, Recv)
end

function BagMgr.UseItem(item_vid, num, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            if #recv_data.data.rewardList < 1 then
                MessageInfo.ShowMsgError(recv_data.data.errorMsg)
                return
            end

            BagMgr.BagCtrl:ResetBagItemNum(item_vid, num)
            BagMgr.ItemCtrl:ResetItemNum(item_vid, num)
        
            if nil ~= callback then
                callback(item_vid, num)
                if nil ~= recv_data.data.rewardList and #recv_data.data.rewardList > 0 then
                    local list = {}
                    for _, v in ipairs(recv_data.data.rewardList) do
                        local _t = {}
                        if 201 == v.type then
                            _t.type = v.to.type
                            _t.itemId = v.to.itemId
                            _t.name = v.to.name
                            _t.pic = v.to.pic
                            _t.quality = v.to.quality
                            _t.num = v.to.num
                        else
                            _t = v
                        end
                        table.insert(list, _t)
                    end
                    Utils.ShowRewards(list)
                end
            end
        end
    end

    Network.Send_A("use", {["bagVid"] = item_vid, ["num"] = num}, Recv)
end

function BagMgr.ComposeChips(bagVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            BagMgr.BagCtrl:ResetBagItemNum(bagVid, num)
            BagMgr.ItemCtrl:ResetItemNum(bagVid, num)

            local _t = {}
            _t.type = recv_data.data.transfered.type
            _t.itemId = recv_data.data.transfered.itemId
            _t.pic = recv_data.data.transfered.pic
            _t.quality = recv_data.data.transfered.quality
            _t.name = recv_data.data.transfered.name
            _t.num = recv_data.data.transfered.num
        
            if nil ~= callback then
                callback(_t)
            end
        end
    end
    Network.Send_A("bag@composeChips", {["bagVid"] = bagVid}, Recv)
end