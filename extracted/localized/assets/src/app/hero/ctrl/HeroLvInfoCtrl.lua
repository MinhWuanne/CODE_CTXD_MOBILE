local HeroLvInfoCtrl = class("HeroLvInfoCtrl")

function HeroLvInfoCtrl:ctor()
	self.upgrade_lv_data = {}	
end

function HeroLvInfoCtrl:Start()
    local function Response(hero_vid)
    	self:ResponseHeroLvInfo(hero_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Lv_Info, Response)
end

function HeroLvInfoCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Lv_Info)
end

function HeroLvInfoCtrl:ResponseHeroLvInfo(hero_vid)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
            hero_def:SetData(recv_data.data.heroInfo)
            
            self.upgrade_lv_data.materials = {}
            for _, material_info in pairs(recv_data.data.conditions.consumeItems) do
                local material_def = (require "src.app.hero.model.UpgradeLvMaterialDef").new()
                material_def:SetData(material_info)
                table.insert(self.upgrade_lv_data.materials, material_def)
            end
			DoEvent.ResponseEvent(Evt.Evt_Heros_Lv_Info, hero_vid)
        else
            DoEvent.ResponseEvent(Evt.Evt_Heros_Lv_Info)
        end
    end
    Network.Send_A("hero@getHeroLevelInfo", {["vid"] = hero_vid}, Recv)	
end

function HeroLvInfoCtrl:GetHeroLvData()
	return self.upgrade_lv_data
end

return HeroLvInfoCtrl