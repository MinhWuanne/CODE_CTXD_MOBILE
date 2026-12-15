local ArenaCelebrateCtrl = class("ArenaCelebrateCtrl")

function ArenaCelebrateCtrl:ctor()
    self.list = {}
end

function ArenaCelebrateCtrl:Start()
    local function Response(uniqueId)
        self:ResponseInfo(uniqueId)
    end
    DoEvent.AddListenEvent(Evt.Evt_Cross_Arena_Celebrate, Response)
end

function ArenaCelebrateCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Cross_Arena_Celebrate)
end

function ArenaCelebrateCtrl:ResponseInfo(uniqueId)
    -- if #self.list[uniqueId] then
    --     DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Celebrate, self.list[uniqueId])
    -- else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local celebrateDef = require("src.app.areanCelebrate.data.ArenaCelebrateData").new()
                celebrateDef:SetData(recv_data.data)
                self.list[uniqueId] = celebrateDef
                DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Celebrate, self.list[uniqueId])
            else
                DoEvent.ResponseEvent(Evt.Evt_Cross_Arena_Celebrate)
            end
        end
        Network.Send_A("celebration@enterFeast", {uniqueId = uniqueId}, Recv)
    -- end
end

function ArenaCelebrateCtrl:GetCelebrateInfoById(uniqueId)
    return self.list[uniqueId]
end

function ArenaCelebrateCtrl:GetWineList(uniqueId)
    return self.list[uniqueId]:GetValidWineList()
end

function ArenaCelebrateCtrl:GetValidWine(uniqueId)
    return self.list[uniqueId]:GetValidWine()
end

function ArenaCelebrateCtrl:AddWineNumById(uniqueId, itemId, num)
    self.list[uniqueId]:AddWineNumById(itemId, num)
end

function ArenaCelebrateCtrl:AddQGXZNum(uniqueId, num)
    self.list[uniqueId]:AddQGXZNum(num)
end

function ArenaCelebrateCtrl:SetWineChange(uniqueId, data)
    local info = self.list[uniqueId]
    info.popularValue = data.popularValue
    info.popularRank  = data.popularRank
    for _, wine in ipairs(data.wine) do
        info:SetWineNumById(wine.itemId, wine.num)
    end
end

return ArenaCelebrateCtrl