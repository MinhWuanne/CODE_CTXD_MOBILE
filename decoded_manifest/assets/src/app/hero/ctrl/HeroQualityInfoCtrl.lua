local HeroQualityInfoCtrl = class("HeroQualityInfoCtrl")

function HeroQualityInfoCtrl:ctor()
	self.upgrade_quality_data = {}
    self.universalPieceItem = {}
end

function HeroQualityInfoCtrl:Start()
    local function Response(args)
		self.hero_vid = args[1]
        local isRest = args[2]
        if isRest then
            self:ResetQualityDataByVid(self.hero_vid)
        end
    	self:ResponseHeroQualityInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Heros_Quality_Info, Response)	
end

function HeroQualityInfoCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Heros_Quality_Info)
end

function HeroQualityInfoCtrl:ResponseHeroQualityInfo()
    if self.upgrade_quality_data[self.hero_vid] and #self.upgrade_quality_data[self.hero_vid].attribute_rewards ~= 0 then
        DoEvent.ResponseEvent(Evt.Evt_Heros_Quality_Info, self.hero_vid)
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
                if not hero_def then return end
                hero_def:SetData(recv_data.data.heroInfo)

                self.upgrade_quality_data[self.hero_vid] = {}
                self.upgrade_quality_data[self.hero_vid].desc = recv_data.data.desc or ""

                self:RecvUpgradeConditionData(recv_data)
                self:RecvUpgradeOwnerData(recv_data)

                if recv_data.data.generalChip then
                    self.upgrade_quality_data[self.hero_vid].generalChip = recv_data.data.generalChip
                    self.universalPieceItem[recv_data.data.generalChip.itemId] = recv_data.data.generalChip
                end

                self.upgrade_quality_data[self.hero_vid].attribute_rewards = {}
                self.upgrade_quality_data[self.hero_vid].name = {}
                self.upgrade_quality_data[self.hero_vid].intro = {}
                self.upgrade_quality_data[self.hero_vid].skillType = {}
                self.upgrade_quality_data[self.hero_vid].max_quality = #recv_data.data.tupoList
                for _, attribute_info in pairs(recv_data.data.tupoList) do
                    -- local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
                    -- attribute_def:SetData(attribute_info.reward)
                    -- table.insert(self.upgrade_quality_data[self.hero_vid].attribute_rewards, attribute_def)
                    table.insert(self.upgrade_quality_data[self.hero_vid].intro, attribute_info.intro)
                    table.insert(self.upgrade_quality_data[self.hero_vid].name, attribute_info.name)
                    table.insert(self.upgrade_quality_data[self.hero_vid].skillType, attribute_info.skillType)
                end
                DoEvent.ResponseEvent(Evt.Evt_Heros_Quality_Info, self.hero_vid)
            else
                DoEvent.ResponseEvent(Evt.Evt_Heros_Quality_Info)
            end
        end
        Network.Send_A("hero@getHeroQualityInfo", {["vid"] = self.hero_vid}, Recv)
    end
end

function HeroQualityInfoCtrl:RecvUpgradeConditionData(recv_data)
    if #recv_data.data.cost > 0 then
        self.upgrade_quality_data[self.hero_vid].upgrade_material = {}
        self.upgrade_quality_data[self.hero_vid].upgrade_copper_cost = 0
        local count = 1
        for _, cost in ipairs(recv_data.data.cost) do
            if cost.type == SanItemType.TYPE_COPPER then
                self.upgrade_quality_data[self.hero_vid].upgrade_copper_cost = cost.num
            else
                self.upgrade_quality_data[self.hero_vid].upgrade_material[count] = cost
                count = count + 1
            end
            -- if cost.type == SanItemType.TYPE_MATERIAL then
            --     self.upgrade_quality_data[self.hero_vid].upgrade_material[1] = cost
            -- elseif cost.type == SanItemType.TYPE_CHIP then
            --     self.upgrade_quality_data[self.hero_vid].upgrade_material[2] = cost
            -- elseif cost.type == SanItemType.TYPE_COPPER then
            --     self.upgrade_quality_data[self.hero_vid].upgrade_copper_cost = cost.num
            -- end
        end
    else
        self.upgrade_quality_data[self.hero_vid].upgrade_material = {}
        self.upgrade_quality_data[self.hero_vid].upgrade_copper_cost = 0
    end
end

function HeroQualityInfoCtrl:RecvUpgradeOwnerData(recv_data)
    if #recv_data.data.hasItem > 0 then
        local count = 1
        for _, hasItem in ipairs(recv_data.data.hasItem) do
            -- if hasItem.type == SanItemType.TYPE_MATERIAL then
            --     self.upgrade_quality_data.hasItem = hasItem.num
            -- elseif hasItem.type == SanItemType.TYPE_CHIP then
            --     self.upgrade_quality_data[self.hero_vid].upgrade_material[2].hasNum = hasItem.num
            -- end
            if hasItem.type ~= SanItemType.TYPE_COPPER then
                self.upgrade_quality_data[self.hero_vid].upgrade_material[count].hasNum = hasItem.num
                count = count + 1
            end
        end
    else
        self.upgrade_quality_data.hasItem = 0
        for i,v in ipairs(self.upgrade_quality_data[self.hero_vid].upgrade_material) do
            v.hasNum = 0
        end
        -- self.upgrade_quality_data[self.hero_vid].upgrade_material[2].hasNum = 0
    end
end

function HeroQualityInfoCtrl:GetHeroQualityData(hero_vid)
	return self.upgrade_quality_data[hero_vid]
end

function HeroQualityInfoCtrl:ResetQualityDataByVid(hero_vid)
    self.upgrade_quality_data[hero_vid] = nil
end

function HeroQualityInfoCtrl:GetMaterialMaxCnt(hero_vid,index)
    return self.upgrade_quality_data[hero_vid].upgrade_material[index].hasNum or 0
end

function HeroQualityInfoCtrl:GetUniversalPiece(itemId)
    return self.universalPieceItem[itemId] or {}
end

function HeroQualityInfoCtrl:SetUniversalPiece(itemId, num)
    if self.universalPieceItem[itemId] then
        self.universalPieceItem[itemId].num = self.universalPieceItem[itemId].num - num
        if self.universalPieceItem[itemId].num < 0 then
            self.universalPieceItem[itemId].num = 0
        end
    end
end

function HeroQualityInfoCtrl:SetHeroPieceNum(hero_vid, num)
    local upgrade_material = self.upgrade_quality_data[hero_vid].upgrade_material
    for i,v in ipairs(upgrade_material) do
        if SanItemType.TYPE_CHIP == v.type then
            v.hasNum = v.hasNum + num
            break
        end
    end
end

return HeroQualityInfoCtrl