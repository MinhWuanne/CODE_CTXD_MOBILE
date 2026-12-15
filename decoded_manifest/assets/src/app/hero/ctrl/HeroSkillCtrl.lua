local HeroSkillCtrl = class("HeroSkillCtrl")

function HeroSkillCtrl:ctor()
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.skill_point = 0
    self.skill_remain_time = 0
	self.skills_info = {}
end

function HeroSkillCtrl:Start()
    local function Response(hero_vid)
        self.hero_vid = hero_vid
    	self:ResponseHeroSkillsInfo(hero_vid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Skill_Info, Response)	
end

function HeroSkillCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Skill_Info)	
end

function HeroSkillCtrl:ResponseHeroSkillsInfo(hero_vid)
    if self.skills_info[hero_vid] and #self.skills_info[hero_vid].skills_list ~= 0 then
        DoEvent.ResponseEvent(Evt.Evt_Heros_Skill_Info, hero_vid)
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.skills_info[hero_vid] = {}
                self:SetSkillsInfo(hero_vid, recv_data)     
                DoEvent.ResponseEvent(Evt.Evt_Heros_Skill_Info, hero_vid)
            else
                DoEvent.ResponseEvent(Evt.Evt_Heros_Skill_Info)
            end
        end
        Network.Send_A("hero@getSkills", {vid = hero_vid}, Recv)
    end
end

function HeroSkillCtrl:SetSkillsInfo(hero_vid, recv_data)
    self.skill_point = recv_data.data.skillPoint
    self.skill_remain_time = recv_data.data.remainTime
    self.skills_info[hero_vid].cost = recv_data.data.cost
    self.skills_info[hero_vid].vipLv = recv_data.data.vipLv or 0
    self.skills_info[hero_vid].remainBuyTimes = recv_data.data.remainBuyTimes or 0

    local star_data = HeroMgr.heroStarCtrl:GetHeroStarData(hero_vid)
    if not star_data or #star_data.skills == 0 then
        if not star_data then star_data = {} end
        star_data.skills = {}
        for _, skill_info in pairs(recv_data.data.skills) do
            local skill_def = (require "src.app.drawCard.data.SkillDef").new()
            skill_def:SetData(skill_info)
            table.insert(star_data.skills, skill_def)
        end
    else
    	for k, skill_data in pairs(recv_data.data.skills) do
    		local skill_def = star_data.skills[k]
    		if not skill_def then return end
    		skill_def:SetData(skill_data)
    	end
    end
    self.skills_info[hero_vid].skills_list = star_data.skills
end

function HeroSkillCtrl:GetSkillsInfo(hero_vid)
	return self.skills_info[hero_vid]
end

function HeroSkillCtrl:GetSkillPoint()
    return self.skill_point
end

function HeroSkillCtrl:ResetSkillPoint(pt)
    self.skill_point = pt
end

function HeroSkillCtrl:GetSkillRemainTime()
    return self.skill_remain_time
end

return HeroSkillCtrl