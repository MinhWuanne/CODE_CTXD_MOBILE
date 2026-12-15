local HeroCtrl = class("HeroCtrl")

function HeroCtrl:ctor()
	self.heros_array = {}
    self.heros_array_n_army = {} -- 未上阵英雄列表
    self.herosArmyCnt = 0        -- 已上阵英雄数量

    self.heroData = Config.GetDataWithId("hero", "champ_id")
end

function HeroCtrl:Start()
    local function Response()
    	self:ResponseHeroList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_List, Response)
end

function HeroCtrl:Over()
    self.heros_array = {}
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_List)
end

function HeroCtrl:ResponseHeroList()
    if #self.heros_array == 0 then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
	            for _, hero_info in pairs(recv_data.data) do
	                local hero_def = (require "src.app.drawCard.data.HeroDef").new()
	                hero_def:SetData(hero_info)
                    -- self:ResetHeroQuality(hero_def)
	                table.insert(self.heros_array, hero_def)

                    if hero_def.army_id == 0 then
                        table.insert(self.heros_array_n_army, hero_def)
                    else
                        self.herosArmyCnt = self.herosArmyCnt + 1
                    end
	            end
                DoEvent.ResponseEvent(Evt.Evt_Heros_List, #self.heros_array)
            else  
                DoEvent.ResponseEvent(Evt.Evt_Heros_List, 0)
            end
        end
        Network.Send_A("hero@getHeros", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Heros_List, #self.heros_array)
    end	
end

function HeroCtrl:GetHeroDefByVid(hero_vid)
    local hero_def = nil
    for _, hero in pairs(self.heros_array) do
        if hero.hero_vid == hero_vid then
            hero_def = hero
            break
        end
    end
    return hero_def
end

function HeroCtrl:ResetHeroDefByInfo(hero_info)
    local hero_def = nil
    for i=1, #self.heros_array do
        hero_def = self.heros_array[i]
       if hero_def.hero_vid == hero_info.vid then
            self.heros_array[i]:SetData(hero_info)
            break
        end
    end
    return hero_def
end

function HeroCtrl:GetHeroIdxByVid(hero_vid)
    for idx, hero in pairs(self.heros_array) do
        if hero.hero_vid == hero_vid then
            return idx
        end
    end
    return -1
end

function HeroCtrl:GetVidByChampId(champ_id)
    for _, info in ipairs(self.heros_array) do
        if info.champ_id == champ_id then
            return info.hero_vid
        end
    end
end

function HeroCtrl:GetHerosList()
	return self.heros_array
end

function HeroCtrl:GetSkillsList()
    return self.heros_array.skill_array
end
-- 获取已上阵英雄数量
function HeroCtrl:GetHerosArmyCnt()
    return self.herosArmyCnt
end

-- 重置品质颜色
function HeroCtrl:ResetHeroQuality(hero_def)
    local hero_data = self.heroData[tostring(hero_def.champ_id)]
    hero_def.quality = tonumber(hero_data.aptitude)    
end

-- 获取未上阵英雄（重生用）
function HeroCtrl:GetHerosListNoneArmy()
    return self.heros_array_n_army
end
-- 移除已重生的英雄（重生用）
function HeroCtrl:RemoveHeroDefByVid(vid)
    for k, hero_def in ipairs(self.heros_array_n_army) do
        if hero_def.hero_vid == vid then
            table.remove(self.heros_array_n_army, k)
            break
        end
    end
end

return HeroCtrl