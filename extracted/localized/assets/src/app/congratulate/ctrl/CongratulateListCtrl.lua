local CongratulateListCtrl = class("CongratulateListCtrl")

function CongratulateListCtrl:ctor()
    self.list = {}
end

function CongratulateListCtrl:Start()
    local function Response()
        self:RequestList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Congratulate_List, Response)   
end

function CongratulateListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Congratulate_List)
end

function CongratulateListCtrl:RequestList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.list = {}
            for _, info in ipairs(recv_data.data) do
                local blessCtrl = (require "src.app.congratulate.data.CongratulateListData").new()
                blessCtrl:SetData(info)
                table.insert(self.list, blessCtrl)
            end
            -- self:SortList()
            --
            DoEvent.ResponseEvent(Evt.Evt_Congratulate_List, self.list)
        else
            DoEvent.ResponseEvent(Evt.Evt_Congratulate_List)
        end
    end
    Network.Send_A("bless@getList", {}, Recv)      
end

function CongratulateListCtrl:SortList()
    local _t1, _t2 = {}, {}
    for _, info in ipairs(self.list) do
        if not info.isReceived then
            table.insert(_t1, info)
        else
            table.insert(_t2, info)
        end
    end
    table.insertto(_t1, _t2)
    self.list = _t1
end

function CongratulateListCtrl:GetInfoByID(blessVid)
    for _, info in ipairs(self.list) do
        if blessVid == info.vid then
            return info
        end
    end
end

function CongratulateListCtrl:GetInfoByIdx(idx)
    return self.list[idx]
end

function CongratulateListCtrl:GetListMaxCnt()
    return #self.list
end

function CongratulateListCtrl:GetIdxByID(blessVid)
    for idx, info in ipairs(self.list) do
        if blessVid == info.vid then
            return idx
        end
    end
    return 0
end

function CongratulateListCtrl:SetRewardStatusByID(blessVid)
    for _, info in ipairs(self.list) do
        if blessVid == info.vid then
            info.isReceived = true
        end
    end
    -- self:SortList()
end

function CongratulateListCtrl:GetRewardStatusByID(blessVid, champId)
    for _, info in ipairs(self.list) do
        if blessVid == info.vid then
            return info.isReceived
        end
    end
    return false
end

function CongratulateListCtrl:SetBlessStatusByID(blessVid)
    for _, info in ipairs(self.list) do
        if blessVid == info.vid then
            info.isDoBless = true
        end
    end
end

function CongratulateListCtrl:GetBlessStatusByID(blessVid)
    for _, info in ipairs(self.list) do
        if blessVid == info.vid then
            return info.isDoBless
        end
    end
    return false
end

return CongratulateListCtrl