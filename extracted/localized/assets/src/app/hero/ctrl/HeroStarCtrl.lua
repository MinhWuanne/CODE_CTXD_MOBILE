local HeroStarCtrl = class("HeroStarCtrl")

function HeroStarCtrl:ctor()
    self.hero_vid = HeroMgr.HERO_VID_NONE
	self.upgrade_star_data = {}
end

function HeroStarCtrl:Start()
    local function Response(args)
        local hero_vid, resetData = args[1], args[2]
        self.hero_vid = hero_vid
        if resetData then
            self:ResetStarData(hero_vid)
        end
    	self:ResponseHeroStarInfo(hero_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Star_Info, Response)	
end

function HeroStarCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Star_Info)
end

function HeroStarCtrl:ResponseHeroStarInfo(hero_vid)
    if self.upgrade_star_data[hero_vid] and #self.upgrade_star_data[hero_vid].conditions ~= 0 then
        DoEvent.ResponseEvent(Evt.Evt_Heros_Star_Info, hero_vid)
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
                if not hero_def then return end
                hero_def:SetData(recv_data.data.heroInfo)

                self.upgrade_star_data[hero_vid] = {}

                self:RecvUpgradeConditionData(recv_data)
                self:RecvSkillsData(recv_data)

                self.upgrade_star_data[hero_vid].upgrade_fate = recv_data.data.links
                self.upgrade_star_data[hero_vid].generic_piece_num = recv_data.data.chipNum

                DoEvent.ResponseEvent(Evt.Evt_Heros_Star_Info, hero_vid)
            else
                DoEvent.ResponseEvent(Evt.Evt_Heros_Star_Info)
            end
        end
        Network.Send_A("hero@getHeroStarInfo", {["vid"] = hero_vid}, Recv)	
    end
end

function HeroStarCtrl:RecvSkillsData(recv_data)    
    self.upgrade_star_data[self.hero_vid].skills = {}
    if recv_data.data.skills and #recv_data.data.skills ~= 0 then
        for _, skill_info in pairs(recv_data.data.skills) do
            local skill_def = (require "src.app.drawCard.data.SkillDef").new()
            skill_def:SetData(skill_info)
            table.insert(self.upgrade_star_data[self.hero_vid].skills, skill_def)
        end
    end
end

function HeroStarCtrl:RecvUpgradeConditionData(recv_data)
    self.upgrade_star_data[self.hero_vid].conditions = {}
    self.upgrade_star_data[self.hero_vid].upstar_index = 1
    for i, conditions_info in ipairs(recv_data.data.conditions.loadItems) do
        local condition_def = (require "src.app.hero.model.UpgradeConditionDef").new()
        condition_def:SetData(conditions_info)
        condition_def.can_load = true
        table.insert(self.upgrade_star_data[self.hero_vid].conditions, condition_def)

        if condition_def.load_num >= condition_def.material.num then
            self.upgrade_star_data[self.hero_vid].upstar_index = self.upgrade_star_data[self.hero_vid].upstar_index + 1
        end
    end

    for i = 1, #recv_data.data.conditions.consumeItems - 1 do
        local conditions_info = recv_data.data.conditions.consumeItems[i]
        condition_def = (require "src.app.hero.model.UpgradeConditionDef").new()
        condition_def:SetData(conditions_info)
        condition_def.can_load = false
        table.insert(self.upgrade_star_data[self.hero_vid].conditions, condition_def)
    end

    if #recv_data.data.conditions.consumeItems > 0 then
        self.upgrade_star_data[self.hero_vid].upgrade_copper_cost = recv_data.data.conditions.consumeItems[#recv_data.data.conditions.consumeItems].needItem.num
    else
        self.upgrade_star_data[self.hero_vid].upgrade_copper_cost = 0
    end
end

function HeroStarCtrl:GetHeroStarData(hero_vid)
	return self.upgrade_star_data[hero_vid]
end

function HeroStarCtrl:ResetStarData(hero_vid)
    self.upgrade_star_data[hero_vid] = nil
end

return HeroStarCtrl