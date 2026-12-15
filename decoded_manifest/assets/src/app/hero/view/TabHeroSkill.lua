local TabHeroSkill = class("TabHeroSkill")

function TabHeroSkill:ctor(ui)
	self.ui = ui
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.skill_point_change = nil
	self.skill_point = 0
	self.skill_remain_time = 0

	self.panel_title 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
	self.panel_skills 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_skills")
	self.panel_skill_pt = wolf.UnitUIMgr:GetUINode(self.ui, "panel_skill_pt")

	self.con_skill_txt  = wolf.UnitUIMgr:GetUINode(self.panel_skill_pt, "con_skill_txt")
	self.panel_star		= wolf.UnitUIMgr:GetUINode(self.panel_title, "panel_star")
	self.rich_name		= wolf.UnitUIMgr:GetUINode(self.panel_title, "rich_name")
	self.icon_arms		= wolf.UnitUIMgr:GetUINode(self.panel_title, "icon_arms")

	self.ui:Hide()
end

function TabHeroSkill:Start(hero_vid)
	self.hero_vid = hero_vid

	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not heroDef then return end
    Utils.ShowStar(self.panel_star, heroDef.star, false)
    local hero_name = heroDef.quality_sub_lv == 0 and heroDef.name or heroDef.name .. "+" .. heroDef.quality_sub_lv
    local lv_str = "   " .. Utils.GetString("san_slg_common_lv") .. " "
    -- local html_str = Utils.GenerateHtmlStr({hero_name, "new_ts1", 24}, {lv_str .. heroDef.lv, "new_common", 24})
    
    local html_str = Utils.GenerateHtmlStr({hero_name, "new_" .. Utils.GetQuality(heroDef.quality), 24}, 
                                           {"", "new_common", 24}, 
                                           {lv_str .. heroDef.lv, "new_" .. Utils.GetQuality(heroDef.quality), 24, 2})
    self.rich_name:SetTextStr(html_str)
    --
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(heroDef.role, "icon_bingzhong_"))

    self:GetSkillsInfo()

    if not self.skill_point_change then
	    local function RecvSkillPointChange()
	    	self.skill_point = HeroMgr.heroSkillCtrl:GetSkillPoint()
	    	if self.skill_point < ValueModify.GetValue(ValueModify.type.skillPoint) then
		        HeroMgr.heroSkillCtrl:ResetSkillPoint(ValueModify.GetValue(ValueModify.type.skillPoint))
		        self.skill_point = ValueModify.GetValue(ValueModify.type.skillPoint)
		        self:SetSkillPoint()
		        self:GetSkillsInfo()
		    end
	    end
	    self.skill_point_change = ValueModify.AddEventListen(ValueModify.type.skillPoint, RecvSkillPointChange)
	end
end

function TabHeroSkill:Over()
	self.ui:Hide()
	if self.skill_point_change then
	    ValueModify.RemoveEventListen(ValueModify.type.skillPoint, self.skill_point_change)
	    self.skill_point_change = nil
	end
end

function TabHeroSkill:GetSkillsInfo()
    DoEvent.RequestEvent(Evt.Evt_Heros_Skill_Info, function(hero_vid)
        self.skills_info = HeroMgr.heroSkillCtrl:GetSkillsInfo(hero_vid)
        self.skill_remain_time = HeroMgr.heroSkillCtrl:GetSkillRemainTime()
        self:UpdateSkillView(hero_vid)
        self.ui:Show()
    end, self.hero_vid)
end

function TabHeroSkill:UpdateSkillView(hero_vid)
	if not self.ui then return end
	if self.hero_vid ~= hero_vid then return end
	self.skill_point = HeroMgr.heroSkillCtrl:GetSkillPoint()
	self:SetSkillPoint()
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not heroDef then return end
	for i = 1, 6 do
		local skill_def = self.skills_info.skills_list[i]
		if not skill_def then return end
		local skill_item = self.panel_skills:GetChildByName(i)

		local skill_name = wolf.UnitUIMgr:GetUINode(skill_item, "label_name")
		local con_up = wolf.UnitUIMgr:GetUINode(skill_item, "con_up")
		local skill_icon = wolf.UnitUIMgr:GetUINode(skill_item, "solider_skill_icon")
		local panel_forbid = wolf.UnitUIMgr:GetUINode(skill_icon, "panel_forbid")
		local common_icon = wolf.UnitUIMgr:GetUINode(skill_icon, "common_item_90")
		local pt = wolf.UnitUIMgr:GetUINode(skill_item, "point")

		panel_forbid:SetVisible(skill_def.star > heroDef.star)
		-- pt:SetVisible(skill_def.canUpgrade)
		pt:SetVisible(false)
		skill_name:SetTextStr(skill_def.name)

		if skill_def.star > heroDef.star then
			con_up:SetIndex(0)
        	local str = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_star_unlock"), skill_def.star)
			wolf.UnitUIMgr:GetUINode(con_up:GetControlByIndex(0), "label_lock"):SetTextStr(str)
		else
			con_up:SetIndex(1)
			wolf.UnitUIMgr:GetUINode(con_up:GetControlByIndex(1), "label_cost"):SetTextStr(skill_def.cost[1].num)
        	local btn_up = wolf.UnitUIMgr:GetUINode(con_up:GetControlByIndex(1), "btn_up")

        	if i == 1 then
        		HeroMgr.SetSkillUp1Btn(btn_up)
        	end
	        -- if heroDef.lv <= skill_def.lv or skill_def.cost[1].num < ValueModify.GetValue(ValueModify.type.gold) then
	        --     UIbtn.ForbidBtnLarge(btn_up)
	        -- else
	        --     UIbtn.ActiveBtnLarge(btn_up)
	        -- end

	        local function Upgrade()
	            if skill_def.lv >= heroDef.lv then
	                MessageInfo.ShowMsgError("skillLv_not_exceed_soliderLv")
	            elseif skill_def.cost[1].num > ValueModify.GetValue(ValueModify.type.gold) then
	                MessageInfo.ShowMsgError("equip_strength_coin_shortage")
	            elseif self.skill_point <= 0 then
	                MessageInfo.ShowMsgError("soldier_skill_point_shortage")                
	            else 
	                HeroMgr.UpgradeSkill(self.hero_vid, skill_def.id, function(hero_vid)
	                    UIHelper.RunImageAction(wolf.UnitUIMgr:GetUINode(skill_item, "img_shengli"))
	                    self:UpdateSkillView(hero_vid)
	                end)
	            end
	        end
	        btn_up:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Upgrade)
		end
	    skill_def.champId = heroDef.champ_id
	    UIicon.SetItem(common_icon, UIicon.SoliderSkillData(skill_def))
	end
end

function TabHeroSkill:SetSkillPoint()
    if self.skill_point == 0 then
        self.con_skill_txt:SetIndex(2)
        local cd = wolf.UnitUIMgr:GetUINode(self.con_skill_txt:GetControlByIndex(2), "cd")
        cd:SetProgressTime(math.abs(self.skill_remain_time) / 1000)
        cd:SetMaxNum(math.abs(self.skill_remain_time))
        cd:SetCurNum(0, false)

        local btn_add = wolf.UnitUIMgr:GetUINode(self.con_skill_txt:GetControlByIndex(2), "btn_add")
        local function AddSkill()
            local msg_data = Common.DialogBox_Str(
                "hero_buy_skill_point", 
                Common.DialogBox_num(20),
                Common.DialogBox_pic(12, self.skills_info.cost))

            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("chapter_buy_token", msg_data, nil--[[txt2]], nil, function()
                	self:BuySkillPoints()
                end))
        end
        btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, AddSkill)
    elseif self.skill_point > 0 and self.skill_point < 20 then
        self.con_skill_txt:SetIndex(1)
        local label_num = wolf.UnitUIMgr:GetUINode(self.con_skill_txt:GetControlByIndex(1), "label_num")
        local cd = wolf.UnitUIMgr:GetUINode(self.con_skill_txt:GetControlByIndex(1), "cd")
        label_num:SetTextStr(self.skill_point)
        cd:SetProgressTime(math.abs(self.skill_remain_time) / 1000)
        cd:SetMaxNum(math.abs(self.skill_remain_time))
        cd:SetCurNum(0, false)
    elseif self.skill_point == 20 then
        self.con_skill_txt:SetIndex(0)
    end
end

function TabHeroSkill:BuySkillPoints()
	if ValueModify.GetValue(ValueModify.type.diamond) < self.skills_info.cost then
		local msg_data = Common.DialogBox_Str("sacrifice_tip_charge")
		Utils.Delay(function() PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("", msg_data, nil, nil, function()
                	-- Utils.Delay(function() PageMgr.OpenMgr("ChargeMgr", Common.Pack(ChargeMgr.types.Charge)) end, 0.25)
                end), nil, true) end, 0.25)
	else
	    local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	            self.skill_point = 20
	            self:SetSkillPoint()
	        end
	    end
	    Network.Send_A("hero@buySkills", {}, Recv)
	end
end

return TabHeroSkill