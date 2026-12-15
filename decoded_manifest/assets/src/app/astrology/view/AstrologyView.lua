local AstrologyView = class("AstrologyView")

function AstrologyView:ctor(ui)
	self.ui = ui

	self.requestID = nil
	self.prayInfo = nil
	self.tAction = {}
	self.tTimer = {}
	self.lineList = {}
	self.BALLPOS = {
		cc.p(-312, 57),
		cc.p(-157, -58),
		cc.p(11, 47),
		cc.p(216, 122),
		cc.p(384, -19),
	}

	self.panel_pearls = wolf.UnitUIMgr:GetUINode(self.ui, "panel_pearls")
	self.panel_lines  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_lines")
	self.panel_cost   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cost")
	self.btn_record	  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_record")
	self.btn_preview  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_preview")
	self.btn_one	  = wolf.UnitUIMgr:GetUINode(self.panel_cost, "one/btn_one")
	self.btn_more	  = wolf.UnitUIMgr:GetUINode(self.panel_cost, "five/btn_more")

	UIbtn.MakeBtn(self.btn_one, "zhanxingtai_astrology_once", function()
		self:ConfirmAstrology(1, false)
	end)
	UIbtn.MakeBtn(self.btn_more, "zhanxingtai_astrology_five", function()
		local leftTimes = self.prayInfo.vipMaxNum + self.prayInfo.freeNum - self.prayInfo.buyNum
		self:ConfirmAstrology(leftTimes > 5 and 5 or leftTimes, false)
	end)
	self.btn_record:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
	end)
	self.btn_preview:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		AstrologyMgr.RecruitPreview()
	end)
end

function AstrologyView:Start()
    local function RefreshUI(prayInfo)
    	if not prayInfo then
            print("--- server error ---")
        else
        	self.prayInfo = prayInfo
        	self:UpdateUI()
			--
			self:RunBallAction()
			self:SetBallLines()
		    self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_HeroStar_pray, RefreshUI, AstrologyMgr.PrayType)
end

function AstrologyView:Over()
	self:RemoveBallAction()
	for _, timer in pairs(self.tTimer) do
		wolf.TimerMgr:GetInstance():RemoveTimer(timer)
	end
	self.tTimer = {}
	DoEvent.RemoveEvent(Evt.Evt_HeroStar_pray, self.requestID)
	--
	AstrologyMgr.ActivateTouch()
end

function AstrologyView:UpdateUI()
	self:UpdateCost()
end

function AstrologyView:UpdateCost()
	local cost_one = wolf.UnitUIMgr:GetUINode(self.panel_cost, "one")
	local cost_five = wolf.UnitUIMgr:GetUINode(self.panel_cost, "five")
	--
	wolf.UnitUIMgr:GetUINode(cost_one, "lbl_free"):SetVisible(self.prayInfo.freeNum>0)
	wolf.UnitUIMgr:GetUINode(cost_one, "lbl_dia"):SetVisible(self.prayInfo.freeNum<=0)
	wolf.UnitUIMgr:GetUINode(cost_one, "img_dia"):SetVisible(self.prayInfo.freeNum<=0)
	if self.prayInfo.freeNum <= 0 then
		wolf.UnitUIMgr:GetUINode(cost_one, "lbl_dia"):SetTextStr(self.prayInfo.diamond)
	end
	wolf.UnitUIMgr:GetUINode(cost_five, "lbl_dia"):SetTextStr(self.prayInfo.fivePrayCost)
	--
	local leftTimes = self.prayInfo.vipMaxNum + self.prayInfo.freeNum - self.prayInfo.buyNum
	wolf.UnitUIMgr:GetUINode(self.ui, "panel_tips/lbl_tips"):SetTextStr(string.format(Utils.GetString("zhanxingtai_cost_info_2"), leftTimes))
	if leftTimes <= 1 then
		wolf.UnitUIMgr:GetUINode(self.panel_cost, "five"):SetVisible(false)
		wolf.UnitUIMgr:GetUINode(self.panel_cost, "one"):SetLocalPos(cc.p(-60, -322))
	else
		wolf.UnitUIMgr:GetUINode(self.panel_cost, "five"):SetVisible(true)
		wolf.UnitUIMgr:GetUINode(self.panel_cost, "one"):SetLocalPos(cc.p(-345, -322))
	end
	leftTimes = (leftTimes > 5 or leftTimes == 0) and 5 or leftTimes
	UIbtn.MakeBtn(self.btn_more, string.format(Utils.GetString("zhanxingtai_astrology_five"), Utils.GetString("san_slg_num_"..leftTimes)))
end

function AstrologyView:RunBallAction()
	for i = 1, 5 do
		local ball = wolf.UnitUIMgr:GetUINode(self.panel_pearls, "pearl_"..i)
		local action = UIHelper.FloatUpAndDown(ball, math.random(50, 150)/10, math.random(15, 30)/10)
		table.insert(self.tAction, action)
	end
end

function AstrologyView:RemoveBallAction()
	for _, action in pairs(self.tAction) do
		wolf.DoActionMgr:GetInstance():RemoveAction(action)
		action = nil
	end
	self.tAction = {}
end

function AstrologyView:SetBallLines()
	for i = 1, 4 do
		local j = i + 1
		local line = require("src.app.technologyNew.view.TechnologyLine").new()
		line:SetTechBarImg(string.format("jiangxinglu_zhanxingtai_guangzhu_%d_1", i), string.format("jiangxinglu_zhanxingtai_guangzhu_%d_2", i))
		line:Start(self.BALLPOS[i], self.BALLPOS[j], true)
		self.panel_lines:AddChild(line:GetTechBarObj())
		line:GetTechBarObj():SetLocalPos(self.BALLPOS[i])
		line:SetLineLength(0)
		table.insert(self.lineList, line)
	end
	-- self:UpdateLineLength(1, 3)
end

function AstrologyView:GetColor(idx)
	local _t = {"lvse", "lanse", "zise", "chengse"}
	return _t[idx]
end

function AstrologyView:UpdateLineLength(sIdx, eIdx, callback)
	local ball = wolf.UnitUIMgr:GetUINode(self.panel_pearls, "pearl_"..sIdx)
	if sIdx < eIdx then
		local timer = nil
		local function Callback()
			wolf.TimerMgr:GetInstance():RemoveTimer(timer)
			timer = nil
	    	--
			local len = 0
			local line = self.lineList[sIdx]
			local function RunTime()
				if len >= line.size then
					local timer = table.remove(self.tTimer, 1)
					wolf.TimerMgr:GetInstance():RemoveTimer(timer)
					timer = nil
					--
					ball:SetImageFileInfo(string.format("Data/Art/UI_new/ui_jiangxinglu.plist"))
			    	ball:SetImageInfo(string.format("jiangxinglu_zhanxingtai_guangzhu_qiu_%s_1", sIdx))
			    	ball:SetImageScale(1)
			    	--
					self:UpdateLineLength(sIdx+1, eIdx, callback)
					if sIdx+1 >= eIdx then
						local img_bomb = wolf.UnitUIMgr:GetUINode(self.panel_pearls, "img_bomb")
						img_bomb:SetLocalPos(self.BALLPOS[eIdx])
						UIHelper.RunImageDB(img_bomb, callback)
					end
					return
				end
				len = len + 15
				line:SetLineLength(len)
			end
			self.tTimer[#self.tTimer+1] = wolf.TimerMgr:GetInstance():CreateTimer(RunTime, 0.03, false)
		end
		timer = wolf.TimerMgr:GetInstance():CreateTimer(Callback, 0.5, true)
		--
		ball:SetImageFileInfo(string.format("Data/Art/DragonBones/jiangxinglu/jiangxinglu.xml"))
    	ball:SetImageInfo(string.format("export/%s/%s", self:GetColor(sIdx), self:GetColor(sIdx)))
	    ball:GetImage():GetDragonBones():AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
			-- ball:SetImageFileInfo(string.format("Data/Art/UI_new/ui_jiangxinglu.plist"))
	  --   	ball:SetImageInfo(string.format("jiangxinglu_zhanxingtai_guangzhu_qiu_%s_1", sIdx))
	  --   	ball:SetImageScale(1)
	    end)
	    ball:SetImageScale(1.25)
	end
end

function AstrologyView:ConfirmAstrology(times, immediately)
	local cost = (1 == times) and self.prayInfo.diamond or self.prayInfo.fivePrayCost
	-- if cost > ValueModify.GetValue(ValueModify.type.diamond) then
	-- 	MessageInfo.ShowMsgError("zhanxingtai_astrology_error_2")
	-- elseif self.prayInfo.buyNum >= self.prayInfo.vipMaxNum then
	-- 	MessageInfo.ShowMsgError("zhanxingtai_astrology_error_1")
	-- else
	local function Callback()
		AstrologyMgr.ForbidTouch()
		AstrologyMgr.DoPray(times, function(rewards, eIdx)
			local function Callback()
				self.prayInfo = AstrologyMgr.astrologyCtrl:GetPrayInfo(AstrologyMgr.PrayType)
				self:UpdateCost()
				self:RunBallAction()
				for _, line in ipairs(self.lineList) do
					line:SetLineLength(0)
				end
				--
				self.left_times = self.prayInfo.vipMaxNum + self.prayInfo.freeNum - self.prayInfo.buyNum
			    local function btn_fuc(times, force)
			        self:ConfirmAstrology(times, true)
			    end
			    local function cost_func(idx, times)
			        return AstrologyMgr.astrologyCtrl:GetCostByTimes(AstrologyMgr.PrayType, times)
			    end
			    PageMgr.OpenView("src.app.sacrifice.view.SacrificeRewardsView", Common.Pack(rewards, btn_fuc, self.left_times, cost_func), Common.Pack(AstrologyMgr.reward_root))
				--
				AstrologyMgr.ActivateTouch()
			end
			if immediately then
				Callback()
			else
				self:DoAction(eIdx, Callback)
			end
		end)
	end
	if times > self.prayInfo.freeNum then
   		CostLimitMgr.CostDiamond(CostLimitMgr.Type.SacrificeHeroStar, cost, Callback)
   	else
   		Callback()
   	end
	-- end
end

function AstrologyView:DoAction(eIdx, callback)
	self:RemoveBallAction()
	for i, pos in ipairs(self.BALLPOS) do
		wolf.UnitUIMgr:GetUINode(self.panel_pearls, "pearl_"..i):SetLocalPos(pos)
	end
	self:UpdateLineLength(1, eIdx, callback)
end

return AstrologyView