local DecoRebornCtrl = class("DecoRebornCtrl")

function DecoRebornCtrl:ctor()
end

function DecoRebornCtrl:Start()
    local function Response()
        self:ResponseDecoList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Deco_Reborn, Response)
end

function DecoRebornCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Deco_Reborn)
end

function DecoRebornCtrl:ResponseDecoList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            self.decoList = {}
            --
            self.decoTypeList = recv_data.data.setDesc
            for _, info in ipairs(self.decoTypeList) do
                self.decoList[info.setType] = {}
            end
            --
            for _, info in ipairs(recv_data.data.decorations) do
                local decoInfo = require("src.app.suits.data.DressDecoInfo").new()
                decoInfo:SetData(info)
                if not self.decoList[decoInfo.setType] then
                    self.decoList[decoInfo.setType] = {}
                end
                table.insert(self.decoList[decoInfo.setType], decoInfo)
            end
            DoEvent.ResponseEvent(Evt.Evt_Recycle_Deco_Reborn, {self.decoTypeList, self.decoList})
        else  
            DoEvent.ResponseEvent(Evt.Evt_Recycle_Deco_Reborn)
        end
    end
    Network.Send_A("set@getCanRebornList", {}, Recv)
end

function DecoRebornCtrl:GetDecoInfoByVid(vid)
    for _, _tInfo in pairs(self.decoList) do
        for _, info in ipairs(_tInfo) do
            if vid == info.bagVid then
                return info
            end
        end
    end
end

return DecoRebornCtrl