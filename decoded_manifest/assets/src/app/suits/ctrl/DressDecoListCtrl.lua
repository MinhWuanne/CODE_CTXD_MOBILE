local DressDecoListCtrl = class("DressDecoListCtrl")
-- 可穿戴的饰品列表(未用)
function DressDecoListCtrl:ctor()
    self.decoTypeList = {} -- 饰品类型列表
    self.decoList = {}     -- 饰品列表
end

function DressDecoListCtrl:Start()
    local function Response(pos)
        self:ResponseDecoList(pos)
    end
    DoEvent.AddListenEvent(Evt.Evt_Suits_Deco_List, Response)
end

function DressDecoListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Suits_Deco_List)
end

function DressDecoListCtrl:ResponseDecoList(pos)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            self.decoTypeList = recv_data.data.setDesc
            --
            for _, info in ipairs(recv_data.data.decorations) do
                local decoInfo = require("src.app.suits.data.DressDecoInfo").new()
                decoInfo:SetData(info)
                if not self.decoList[decoInfo.setType] then
                    self.decoList[decoInfo.setType] = {}
                end
                table.insert(self.decoList[decoInfo.setType], decoInfo)
            end
            DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_List, self.decoList[pos])
        else  
            DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_List)
        end
    end
    Network.Send_A("set@getCanLoadDecorations", {position = pos}, Recv)
end

function DressDecoListCtrl:GetDecoTypeList()
    return self.decoTypeList
end

function DressDecoListCtrl:GetDecoListByType(decoType)
    return self.decoList[decoType]
end

return DressDecoListCtrl