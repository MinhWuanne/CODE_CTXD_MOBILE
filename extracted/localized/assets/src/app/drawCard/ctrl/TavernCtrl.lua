local TavernCtrl = class("TavernCtrl")

function TavernCtrl:ctor()
    self.heros = {}
end

function TavernCtrl:Start()
    DoEvent.AddListenEvent(Evt.Evt_Draw_Card_Tavern_Get_Info, function(args) self:_ResponseTavernGetInfo(args) end)
end

function TavernCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Draw_Card_Tavern_Get_Info)
end

function TavernCtrl:_ResponseTavernGetInfo(args)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.heros[args.nation] = {}
            for _, heroInfo in pairs(recv_data.data.heroList) do
                local heroDef = (require "src.app.drawCard.data.HeroDef").new()
                heroDef:SetData(heroInfo)
                heroDef.chipMax = heroInfo.chipMax
                heroDef.chipNum = heroInfo.chipNum
                table.insert(self.heros[args.nation], 1,heroDef)
            end
            
            DoEvent.ResponseEvent(Evt.Evt_Draw_Card_Tavern_Get_Info, self.heros[args.nation])
        end
    end

    Network.Send_A("getPlayerHeroInfo", {["nation"] = args.nation}, Recv)
end

return TavernCtrl