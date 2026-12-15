local HeroStarCtrl = class("HeroStarCtrl")

function HeroStarCtrl:ctor()
	self.list = {}
end

function HeroStarCtrl:Start()
    local function Response()
        self:ResponseData()
    end
    DoEvent.AddListenEvent(Evt.Evt_HeroStar_List, Response)
end

function HeroStarCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_HeroStar_List)
end

function HeroStarCtrl:ResponseData()
    if #self.list == 0 then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
	            for _, info in pairs(recv_data.data) do
	                local heroStar = (require "src.app.heroStar.data.HeroStarData").new()
	                heroStar:SetData(info)
	                table.insert(self.list, heroStar)
	            end
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_List, self.list)
            else  
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_List)
            end
        end
        Network.Send_A("heroStar@getAllSectionInfo", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_HeroStar_List, self.list)
    end	
end

function HeroStarCtrl:SetUnLockLvCnt(section)
    for _, info in ipairs(self.list) do
        if section == info.section then
            info.curr = info.curr + 1
            if info.curr > info.sum then
                info.curr = info.sum
            end
            break
        end
    end
end

function HeroStarCtrl:GetPreUnLockLvCnt(section)
    if section == 1 then
        return ""
    else
        for _, info in ipairs(self.list) do
            if section-1 == info.section then
                return "("..info.curr..'/'..info.sum..")"
            end
        end
    end
end

function HeroStarCtrl:ResetStarInfo()
    self.list = {}
end

return HeroStarCtrl
