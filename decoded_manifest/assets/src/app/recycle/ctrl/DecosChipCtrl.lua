local DecosChipCtrl = class("DecosChipCtrl")

function DecosChipCtrl:ctor()
    self.decoList = {}
    self.decoListEx = {}
    self.decoChipList = {}
end

function DecosChipCtrl:Start()
    local function Response()
        self:ResponseDecoList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Deco_Chip, Response)
end

function DecosChipCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Deco_Chip)
end

function DecosChipCtrl:ResponseDecoList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            self.decoList = {}
            self.decoListEx = {}
            self.decoChipList = {}
            --
            self.decoTypeList = recv_data.data.setDesc
            for _, info in ipairs(self.decoTypeList) do
                self.decoList[info.setType] = {}
            end
            --
            for _, info in ipairs(recv_data.data.decorations) do
                local decoInfo = require("src.app.recycle.data.DecoChipInfo").new()
                decoInfo:SetData(info)
                if not self.decoList[decoInfo.info.setType] then
                    self.decoList[decoInfo.info.setType] = {}
                end
                table.insert(self.decoList[decoInfo.info.setType], decoInfo.info)
                table.insert(self.decoListEx, decoInfo.info)
                table.insert(self.decoChipList, decoInfo)
            end
            DoEvent.ResponseEvent(Evt.Evt_Recycle_Deco_Chip, {self.decoTypeList, self.decoList})
        else  
            DoEvent.ResponseEvent(Evt.Evt_Recycle_Deco_Chip)
        end
    end
    Network.Send_A("set@getCanDecomposeList", {}, Recv)
end

function DecosChipCtrl:GetDecoListEx()
    return self.decoListEx
end

function DecosChipCtrl:GetReturnedItem(vids)
    local _t = {}
    for _, vid in ipairs(vids) do
        if -1 ~= vid then
            for _, decoChipInfo in ipairs(self.decoChipList) do
                if vid == decoChipInfo.info.bagVid then
                    for _, returnInfo in ipairs(decoChipInfo.returnedItem) do
                        table.insert(_t, returnInfo)
                    end
                    break
                end
            end
        end
    end
    return _t
end

return DecosChipCtrl