local HeroFateCtrl = class("HeroFateCtrl")

function HeroFateCtrl:ctor()
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.hero_fate_list = {}
end

function HeroFateCtrl:Start()
    local function Response(hero_vid)
		self.hero_vid = hero_vid
    	self:ResponseHeroFateInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Fate_Info, Response)
end

function HeroFateCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Fate_Info)
end

function HeroFateCtrl:ResponseHeroFateInfo()
    if self.hero_fate_list[self.hero_vid] then
        DoEvent.ResponseEvent(Evt.Evt_Heros_Fate_Info, self.hero_vid)
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	self.hero_fate_list[self.hero_vid] = {}
                for _, v in ipairs(recv_data.data) do
                	local fateDef = (require "src.app.hero.model.FateData").new()
                	fateDef:SetData(v)
                	table.insert(self.hero_fate_list[self.hero_vid], fateDef)
                end
                DoEvent.ResponseEvent(Evt.Evt_Heros_Fate_Info, self.hero_vid)
            else
                DoEvent.ResponseEvent(Evt.Evt_Heros_Fate_Info)
            end
        end
        Network.Send_A("hero@getLinkInfo", {["heroVid"] = self.hero_vid}, Recv)	
    end
end

function HeroFateCtrl:GetFateListByVid(hero_vid)
	return self.hero_fate_list[hero_vid]
end

function HeroFateCtrl:GetFateByVid(hero_vid, idx)
    local list = self:GetFateListByVid(hero_vid)
    return list[idx]
end

function HeroFateCtrl:GetFateLinksByVId(hero_vid, idx)
    local fateDef = self:GetFateByVid(hero_vid, idx)
    return fateDef.links
end

function HeroFateCtrl:GetFateLinksById(hero_vid, champ_id, idx)
    local links = self:GetFateLinksByVId(hero_vid, idx)
    local _t = {}
    for _, v in ipairs(links) do
        if v.champId ~= champ_id then
            table.insert(_t, v)
        end
    end
    return _t
end

function HeroFateCtrl:ResetFateByVid(hero_vid)
    self.hero_fate_list[hero_vid] = nil
end

return HeroFateCtrl