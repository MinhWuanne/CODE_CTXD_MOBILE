--部队
WArmyModel = class("WArmyModel")

--部队状态
WArmyModel.MOVE = "run"
WArmyModel.IDLE = "idle"

--部队身份
--HArmy:高身份部队:玩家自己部队和有官职的其他玩家部队(国王和2个品)
--LArmy:底身份部队:NPC和其他玩家(在世界活动的时候,当部队模型不够会牺牲LHero不显示)

function WArmyModel:ctor(data,menu)
	self.data 	  = WArmyData.new(data)
	self.view 	  = nil
	self.inscreen = false
	self.ismenu   = menu or false
	self.timer    = 0
	self.pos      = nil
	self.isred    = false                   --部队选中脚底的颜色
	self.harmy    = self:IsHArmy()
	if menu then
		self:AddView(data)
	end
end

function WArmyModel:AddView( data )
	data = data or self.data
	self.view = WArmyView.new()
	self.view:UpdateData(data)
end

function WArmyModel:RemoveView( )
	if self.view then
		self.view:Free()
	end
	self.view = nil
end

--部队位置
function WArmyModel:UpdatePos(pos,update,flashPos,flashTime)
	if self.ismenu then return end
	--
	local pos  = pos or self:GetLocalPos()
	local rect = {x = pos.x-50, y = pos.y-80, width = 100, height = 160}
	self.pos = pos
	--
    self.inscreen = WViewMgr.IsRectInScreen(rect)
    if self.inscreen then
        if not self.view then
        	if self.harmy then
        		self.view = WPoolMgr.BorrowArmy2()
        	else
        		self.view = WPoolMgr.BorrowArmy1()
        	end
            if self.view then
            	self.view:UpdateData(self.data)
            	self.view:UpdatePos(self.pos,flashPos,flashTime)
        	end
        else
        	if self.view and update then
	        	self.view:UpdatePos(self.pos,flashPos,flashTime)
	    	end
        end
    else
        self:Free(false)
    end
end

function WArmyModel:UpdateData(data)
	self.data    = WArmyData.new(data)
end

function WArmyModel:PushArmyData(data)
	self.data:PushArmyData(data)
end

function WArmyModel:UpdateColiseumRank( rank )
	self.data:UpdateColiseumRank(rank)
	if self.view then
		self.view:UpdateName(self.data)
	end
end

function WArmyModel:SetMoveData(data)
	self.data:SetMoveData(data)
end

--设置部队菜单位置
function WArmyModel:SetArmyPos(pos)
	self.view:UpdatePos(pos)
end

--设置部队菜单位置
function WArmyModel:SetNameVisible(state)
	if self.view then
		self.view:SetNameVisible(state)
	end
end

--设置IDEL的状态
function WArmyModel:SetArmyIdle(tcity)
	local pos = WRoadMgr.GetCityPos(tcity)
	if self.view then
		self.view:UpdatePos(pos)
	end
    self.data.time     = 0
    self.data.timeper  = 0
    self.data.dir      = 5
    self.data.movedart = false
end

--更新部队血量
function WArmyModel:UpdateArmyHP(maxhp, hp)
	self.data.maxHp = maxhp
	self.data.hp    = hp
end

--设置部队状态
function WArmyModel:SetArmyState(dir, state)
	if self.view then
		self.view:SetHeroAction(dir, state, self.data.select)
	end
end

--设置部队选中状态
function WArmyModel:SelectArmy(state)
	if self.view then
		self.view:SelectHero(state)
	end
end

--设置特效(突进,穿越的特效)
function WArmyModel:SetDartEffect()
	if self.view then
		self.view:SetDartEffect(self.data,function()
			self:SetArmyIdle(self.data.tcity)
		end)
	end
end

--检查加速特效
function WArmyModel:CheckSpeedEffect()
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
function WArmyModel:Free(release)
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
function WArmyModel:GetLocalPos()
	local cityId = -1
	if self:IsMoving() then
		cityId = self.data.fcity
	else
		cityId = self.data.areaId
	end
	return WRoadMgr.GetCityPos(cityId)
end

--获取部队位置
function WArmyModel:GetLocalRect()
	local pos = WViewMgr.GetNodePos(self.pos)
	return cc.rect(pos.x-30,pos.y-30,60,60)
end

--设置父节点
function WArmyModel:SetParent(parent)
	if not self.view then return end
	return self.view:SetParent(parent)
end

--高身份玩家身份
function WArmyModel:IsHArmy()
	return self.data.isSelf or self.data.officialLevel == WTag.OFFICE_GW
end

--部队是否空闲状态
function WArmyModel:IsIdle()
	return self.data.state == WTag.UNIT_IDLE
end

--部队是否移动
function WArmyModel:IsMoving()
	return self.data.state == WTag.UNIT_MOVE
end

--部队是否排队
function WArmyModel:IsBattle()
	return self.data.state ==  WTag.UNIT_BATTLE
end

--部队是否战斗
function WArmyModel:IsFight()
	return self.data.state ==  WTag.UNIT_FIGHT
end

--部队是否待命
function WArmyModel:IsWait()
	return self.data.state == WTag.UNIT_WAIT 
end

--部队是否募兵
function WArmyModel:IsLevying()
	return self.data.state == WTag.UNIT_LEVY 
end

--部队是否出击
function WArmyModel:IsDueling()
	return self.data.state == WTag.UNIT_DUEL 
end

--部队是否处于排队,战斗,出击的状态
function WArmyModel:IsAtk()
	return self.data.state >= WTag.UNIT_BATTLE and self.data.state <= WTag.UNIT_DUEL
end

--部队是否可进城
function WArmyModel:IsIntoCity()
	return self.data.state == WTag.UNIT_WAIT or self.data.state == WTag.UNIT_BATTLE 
			or self.data.state == WTag.UNIT_FIGHT or self.data.state == WTag.UNIT_DUEL 
end


--部队是否是满血
function WArmyModel:IsEnoughHp()
	return self.data.maxHp == self.hp 
end

--部队是否是有血
function WArmyModel:IsLive()
	return self.data.hp > 0 
end

--部队状态
function WArmyModel:GetState()
	return self.data.state
end

--更新部队
function WArmyModel:UpdateLegionName(data)
	if self.view then
		self.view:UpdateLegionName(data.legionLead,data.legionName)
	end
end

--状态变换友情提示
function WArmyModel:CheckFriendTip()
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
function WArmyModel:CheckDragView()
	if self.data.state ~= WTag.UNIT_IDLE then
		WDragMgr.CloseDrag(false,self.data.armyId)
	end
end

--部队是可支援(只有非战斗、非出击、非排队状态下，且兵力大于0的武将为高亮可选择状态)
function WArmyModel:IsSend()
	if self:IsAtk() then
		return false,Utils.GetString(Utils.GetRoleState(self.data.state)) 
	else
		if self:IsLive() then
			return true,""
		end
		return false,Utils.GetString("world_info_xlbz")
	end
end

--部队声音
function WArmyModel:PlaySound()
	local armytype = WArmyMgr.GetArmyType(self.data.maintid)
	if tonumber(armytype) == 2 then
		AudioMgr.PlaySound(AudioMgr.NPCSound.MoveQiBing,false)
	else
		AudioMgr.PlaySound(AudioMgr.NPCSound.MoveBuBing,false)
	end
end

--设置名字
function WArmyModel:SetNodeName(name)
	self.view:SetNodeName(name)
end

--设置部队team标记
function WArmyModel:SetTeamVisible(visible)
	if self.view then
		self.view:SetTeamVisible(visible)
	end
end

--设置名字
function WArmyModel:SetVisible(state)
	if self.view then
		self.view:SetVisible(state)
	end
end

--设置光效
function WArmyModel:SetHeroLight(isred)
	if self.isred ~= isred then
		self.isred = isred
		if self.view then
			self.view:SetHeroLight(isred)
		end
	end
end

function WArmyModel:SetBuff( data )
	self.data:SetBuffData(data)
	if self.view then
		self.view:RefreshBuff(data)
	end
end

function WArmyModel:SetFlashBuff( enable )
	self.data.flash = enable
	if self.view then
		self.view:SetFlashBuff(enable)
	end
end
--加载英雄资源
function WArmyModel:LoadRes()
    if self.view then
        self.view:LoadRes(self.data)
    end
end

--加载英雄资源
function WArmyModel:FreeRes()
    if self.view then
        self.view:FreeRes()
    end
end