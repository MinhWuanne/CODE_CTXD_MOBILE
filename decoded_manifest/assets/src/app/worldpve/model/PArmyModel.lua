--部队
PArmyModel = class("PArmyModel")

--部队状态
PArmyModel.MOVE = "run"
PArmyModel.IDLE = "idle"

--部队身份
--HArmy:高身份部队:玩家自己部队和有官职的其他玩家部队(国王和2个品)
--LArmy:底身份部队:NPC和其他玩家(在世界活动的时候,当部队模型不够会牺牲LHero不显示)

function PArmyModel:ctor(data,menu)
	self.data 	  = PArmyData.new(data)
	self.view 	  = nil
	self.inscreen = false
	self.ismenu   = menu or false
	self.timer    = 0
	self.pos      = nil
	self.isred    = false                   --部队选中脚底的颜色
	self.harmy    = self:IsHArmy()
	if menu then
		self.view = WArmyView.new()
		self.view:UpdateData(data)
	end
end

--部队位置
function PArmyModel:UpdatePos(pos,update)
	if self.ismenu then return end
	--
	local pos  = pos or self:GetLocalPos()
	local rect = {x = pos.x-50, y = pos.y-80, width = 100, height = 160}
	self.pos = pos
	--
    self.inscreen = PViewMgr.IsRectInScreen(rect)
    if self.inscreen then
        if not self.view then
        	if self.harmy then
        		self.view = WPoolMgr.BorrowArmy2(PViewMgr.ArmyNd)
        	else
        		self.view = WPoolMgr.BorrowArmy1(PViewMgr.ArmyNd)
        	end
            if self.view then
            	self.view:UpdateData(self.data)
            	self.view:UpdatePos(self.pos)
        	end
        else
        	if self.view and update then
	        	self.view:UpdatePos(self.pos)
	    	end
        end
    else
        self:Free(false)
    end
end

function PArmyModel:UpdateData(data)
	self.data = PArmyData.new(data)
end

function PArmyModel:PushArmyData(data)
	self.data:PushArmyData(data)
end

function PArmyModel:SetMoveData(data)
	self.data:SetMoveData(data)
end

--设置部队菜单位置
function PArmyModel:SetArmyPos(pos)
	self.view:UpdatePos(pos)
end

--设置部队菜单位置
function PArmyModel:SetNameVisible(state)
	if self.view then
		self.view:SetNameVisible(state)
	end
end

--设置IDEL的状态
function PArmyModel:SetArmyIdle(tcity)
	local pos = PRoadMgr.GetCityPos(tcity)
	if self.view then
		self.view:UpdatePos(pos)
	end
    self.data.time     = 0
    self.data.timeper  = 0
    self.data.dir      = 5
    self.data.movedart = false
end

--更新部队血量
function PArmyModel:UpdateArmyHP(maxhp, hp)
	self.data.maxHp = maxhp
	self.data.hp    = hp
end

--设置部队状态
function PArmyModel:SetArmyState(dir, state)
	if self.view then
		self.view:SetHeroAction(dir, state, self.data.select)
	end
end

--设置部队选中状态
function PArmyModel:SelectArmy(state)
	if self.view then
		self.view:SelectHero(state)
	end
end

--设置特效(突进,穿越的特效)
function PArmyModel:SetDartEffect()
	if self.view then
		self.view:SetDartEffect(self.data,function()
			self:SetArmyIdle(self.data.tcity)
		end)
	end
end

--检查加速特效
function PArmyModel:CheckSpeedEffect()
	if self.data.isSpeedUp == true then
		if self.view then
			if self:IsMoving() then
				self.view:SetSpeedEffect(self.data)
			else
				self.view:DelSpeedEffect()
			end
		end
	else
		if self.view then
			self.view:DelSpeedEffect()
		end
	end
end

--归还部队
function PArmyModel:Free(release)
	if self.view then
		if release then
			self.view:Free()
			self.view = nil
		else
        	if self.harmy then
            	WPoolMgr.ReturnArmy2(self.view) 
            else
            	WPoolMgr.ReturnArmy1(self.view) 
        	end
			self.view = nil
		end
	end
end

--获取部队位置
function PArmyModel:GetLocalPos()
	local cityId = -1
	if self:IsMoving() then
		cityId = self.data.fcity
	else
		cityId = self.data.areaId
	end
	return PRoadMgr.GetCityPos(cityId)
end

--获取部队位置
function PArmyModel:GetLocalRect()
	local pos = PViewMgr.GetNodePos(self.pos)
	return cc.rect(pos.x-30,pos.y-30,60,60)
end

--设置父节点
function PArmyModel:SetParent(parent)
	if not self.view then return end
	return self.view:SetParent(parent)
end

--高身份玩家身份
function PArmyModel:IsHArmy()
	return self.data.isSelf or self.data.officialLevel == WTag.OFFICE_GW
end

--部队是否空闲状态
function PArmyModel:IsIdle()
	return self.data.state == WTag.UNIT_IDLE
end

--部队是否移动
function PArmyModel:IsMoving()
	return self.data.state == WTag.UNIT_MOVE
end

--部队是否排队
function PArmyModel:IsBattle()
	return self.data.state ==  WTag.UNIT_BATTLE
end

--部队是否战斗
function PArmyModel:IsFight()
	return self.data.state ==  WTag.UNIT_FIGHT
end

--部队是否待命
function PArmyModel:IsWait()
	return self.data.state == WTag.UNIT_WAIT 
end

--部队是否募兵
function PArmyModel:IsLevying()
	return self.data.state == WTag.UNIT_LEVY 
end

--部队是否出击
function PArmyModel:IsDueling()
	return self.data.state == WTag.UNIT_DUEL 
end

--部队是否处于排队,战斗,出击的状态
function PArmyModel:IsAtk()
	return self.data.state >= WTag.UNIT_BATTLE and self.data.state <= WTag.UNIT_DUEL
end

--部队是否可进城
function PArmyModel:IsIntoCity()
	return self.data.state == WTag.UNIT_WAIT or self.data.state == WTag.UNIT_BATTLE 
			or self.data.state == WTag.UNIT_FIGHT or self.data.state == WTag.UNIT_DUEL 
end


--部队是否是满血
function PArmyModel:IsEnoughHp()
	return self.data.maxHp == self.hp 
end

--部队是否是有血
function PArmyModel:IsLive()
	return self.data.hp > 0 
end

--部队状态
function PArmyModel:GetState()
	return self.data.state
end

--状态变换友情提示
function PArmyModel:CheckFriendTip()
	if not PageMgr.IsInBtlMacro() then return end
	if PlayerData.player_lv > UnLockMgr.FTIP_LEVEL then return end

	--1.待命->排队
	if self.data.lstate == WTag.UNIT_WAIT then
		if self.data.state == WTag.UNIT_BATTLE then
--			BattleMacroMgr.OnArmyFriendTip(self.data, WTag.WAIT_BATTLE)
			BattleMgr.OnArmyFriendTip(self.data, WTag.WAIT_BATTLE)

		end
	end

	--2.排队->出击
	if self.data.lstate == WTag.UNIT_BATTLE then
		if self.data.state == WTag.UNIT_DUEL then
--			BattleMacroMgr.OnArmyFriendTip(self.data, WTag.BATTLE_DUEL)
			BattleMgr.OnArmyFriendTip(self.data, WTag.BATTLE_DUEL)
		end
	end

	--3.出击->排队
	if self.data.lstate == WTag.UNIT_DUEL then
		if self.data.state == WTag.UNIT_BATTLE then
--			BattleMacroMgr.OnArmyFriendTip(self.data, WTag.DUEL_BATTLE)
			BattleMgr.OnArmyFriendTip(self.data, WTag.DUEL_BATTLE)
		end
	end

	--4.排队->战斗
	if self.data.lstate == WTag.UNIT_BATTLE then
		if self.data.state == WTag.UNIT_FIGHT then
--			BattleMacroMgr.OnArmyFriendTip(self.data, WTag.BATTLE_FIGHT)
			BattleMgr.OnArmyFriendTip(self.data, WTag.BATTLE_FIGHT)
		end
	end
end

--部队状态变化是否关闭DragView
function PArmyModel:CheckDragView()
	if self.data.state ~= WTag.UNIT_IDLE then
		PDragMgr.CloseDrag(false,self.data.armyId)
	end
end

--部队是可支援(只有非战斗、非出击、非排队状态下，且兵力大于0的武将为高亮可选择状态)
function PArmyModel:IsSend()
	if self:IsAtk() then
		return false,Utils.GetString(Utils.GetRoleState(self.data.state)) 
	else
		if self:IsLive() then
			return true,""
		end
		return false,Utils.GetString("world_info_xlbz")
	end
end

--部队是否是满血
function PArmyModel:PlaySound()
	local armytype = PArmyMgr.GetArmyType(self.data.maintid)
	if tonumber(armytype) == 2 then
		AudioMgr.PlaySound(AudioMgr.NPCSound.MoveQiBing,false)
	else
		AudioMgr.PlaySound(AudioMgr.NPCSound.MoveBuBing,false)
	end
end

--设置名字
function PArmyModel:SetNodeName(name)
	self.view:SetNodeName(name)
end

--设置名字
function PArmyModel:SetVisible(state)
	if self.view then
		self.view:SetVisible(state)
	end
end

--设置光效
function PArmyModel:SetHeroLight(isred)
	if self.isred ~= isred then
		self.isred = isred
		if self.view then
			self.view:SetHeroLight(isred)
		end
	end
end

--加载英雄资源
function PArmyModel:LoadRes()
    if self.view then
        self.view:LoadRes(self.data)
    end
end

--加载英雄资源
function PArmyModel:FreeRes()
    if self.view then
        self.view:FreeRes()
    end
end