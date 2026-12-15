local AstrologyCtrl = class("AstrologyCtrl")

function AstrologyCtrl:ctor()
	self.list = {}
end

function AstrologyCtrl:Start()
    local function Response(prayType)
        self:ResponseData(prayType)
    end
    DoEvent.AddListenEvent(Evt.Evt_HeroStar_pray, Response)
end

function AstrologyCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_HeroStar_pray)
end

function AstrologyCtrl:ResponseData(prayType)
    if self.list[prayType] then
        DoEvent.ResponseEvent(Evt.Evt_HeroStar_pray, self.list[prayType])
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	for _, info in ipairs(recv_data.data.prayList) do
	                local astrologyData = (require "src.app.astrology.data.AstrologyData").new()
	                astrologyData:SetData(info)
	                self.list[astrologyData.type] = astrologyData
            	end
                --
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_pray, self.list[prayType])
            else  
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_pray)
            end
        end
        Network.Send_A("pray@getList", {}, Recv)
    end
end

function AstrologyCtrl:GetPrayInfo(prayType)
    return self.list[prayType]
end

function AstrologyCtrl:SetPrayInfo(prayType, data)
    local info = self.list[prayType]
    if info then
        info:SetData(data)
    end
end

function AstrologyCtrl:GetCostByTimes(prayType, times)
    if 1 == times then
        return self.list[prayType].diamond
    else
        return self.list[prayType].fivePrayCost
    end
end

return AstrologyCtrl