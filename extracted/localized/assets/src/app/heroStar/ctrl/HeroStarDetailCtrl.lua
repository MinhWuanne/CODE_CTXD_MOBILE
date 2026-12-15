local HeroStarDetailCtrl = class("HeroStarDetailCtrl")

function HeroStarDetailCtrl:ctor()
	self.list = {}
end

function HeroStarDetailCtrl:Start()
    local function Response(args)
        self:ResponseData(args[1], args[2])
    end
    DoEvent.AddListenEvent(Evt.Evt_HeroStar_Detail, Response)
end

function HeroStarDetailCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_HeroStar_Detail)
end

function HeroStarDetailCtrl:ResponseData(section, lv)
    if self.list[section] and self.list[section][lv] then
        DoEvent.ResponseEvent(Evt.Evt_HeroStar_Detail, self.list[section][lv])
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local heroStarDetail = (require "src.app.heroStar.data.HeroStarDetailData").new()
                heroStarDetail:SetData(recv_data.data)
                if not self.list[section] then
                	self.list[section] = {}
                end
                self.list[section][lv] = heroStarDetail
                --
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_Detail, self.list[section][lv])
            else  
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_Detail)
            end
        end
        Network.Send_A("heroStar@getSectionLvInfo", {sectionId = section, lv = lv}, Recv)
    end	
end

function HeroStarDetailCtrl:SetOnePtActivate(section, lv, itemId)
    -- self.list[section][lv]:SetOnePtActivate(itemId)
    for sectionId, _tInfo in pairs(self.list) do
        for pos, info in pairs(_tInfo) do
            if sectionId == section and pos == lv then
                info:SetOnePtActivate(itemId, true)
            else
                info:SetOnePtActivate(itemId)
            end
        end
    end
    --
    if self.list[section][lv]["activiteCnt"] == self.list[section][lv][nextLvCount] then
        HeroStarMgr.heroStarCtrl:SetUnLockLvCnt(section)
    end
end

function HeroStarDetailCtrl:IsCompLiner(section, lv, idx1, idx2)
    if not self.list[section] or not self.list[section][lv] then
        return false
    else
        return self.list[section][lv]:IsCompLiner(idx1, idx2)
    end
end

return HeroStarDetailCtrl