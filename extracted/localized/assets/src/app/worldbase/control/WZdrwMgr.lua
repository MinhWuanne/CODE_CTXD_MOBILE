--组队任务
WZdrwMgr = WZdrwMgr or {}
WZdrwMgr.__name = "WZdrwMgr"

function WZdrwMgr.Init()
	WZdrwMgr.tasklist    = {}   --大世界任务
	WZdrwMgr.marklist    = {}   --小地图队友
	WZdrwMgr.tgglist  	 = {}	--小地图任务

	WZdrwMgr.midmarklist = {}   --中地图队友
	WZdrwMgr.midtgglist  = {}	--中地图任务

	WZdrwMgr.openTeam    = false
	WZdrwMgr.leftTime    = 0
	WZdrwMgr.uiteam      = nil
	WZdrwMgr.isActive    = false
	WZdrwMgr.teamdata    = nil
	WZdrwMgr.tatoldata   = nil
	WZdrwMgr.unlock      = false
	WZdrwMgr.enable      = false
end

function WZdrwMgr.Start()
	WZdrwMgr.UpdateUnlock()
end

function WZdrwMgr.Over()
	WZdrwMgr.FreeTurnSuccess()
	WZdrwMgr.FreeIconList()
	WZdrwMgr.FreeMarkList()
	WZdrwMgr.FreeTaskList()
	WZdrwMgr.FreeTeamList()
	WZdrwMgr.FreeTggMark()
	WZdrwMgr.teamdata = nil
end

function WZdrwMgr.Free()
	WZdrwMgr.unlock = false
	WZdrwMgr.FreeTurnSuccess()
	WZdrwMgr.FreeIconList()
	WZdrwMgr.FreeMarkList()
	WZdrwMgr.FreeTaskList()
	WZdrwMgr.FreeTeamList()
	WZdrwMgr.FreeTggMark()
	WZdrwMgr.teamdata = nil
	WZdrwMgr.tatoldata = nil
	WZdrwMgr.enable = false
end

function WZdrwMgr.Update(delta)
	if WZdrwMgr.isActive == false then return end

	for areaId,model in pairs(WZdrwMgr.tasklist) do
		model:Update(delta)
	end
	local temp = {}

	--倒计时到了,没有在列表里面删除
	for areaId,model in pairs(WZdrwMgr.tasklist) do
		if model.init then
			temp[areaId] = model
		end
	end
	WZdrwMgr.tasklist = temp
end

function WZdrwMgr.IsTouchInZdrw(touchType,touchpos)
    local touchpos = WViewMgr.GetDsnPos(touchpos)
    for var, wevt in pairs(WZdrwMgr.tasklist) do
        if wevt:IsInZdrw(touchpos) then
           wevt:AddEventLua(touchType,touchpos)
           return true
        end
    end
    return false
end

function WZdrwMgr.InitZdrwIcon()
	WZdrwMgr.enable = VersionMgr.IsEnable(VersionMgr.FuncEnum.SDJX)
	if WZdrwMgr.enable == false or WZdrwMgr.unlock == false then return end

	WZdrwMgr.AddIconList()
end

function WZdrwMgr.InitTeamTask(data)
	WZdrwMgr.enable = VersionMgr.IsEnable(VersionMgr.FuncEnum.SDJX)
	if WZdrwMgr.enable == false then return end

	WZdrwMgr.isActive = true
	WZdrwMgr.tatoldata = data
	WZdrwMgr.FreeMarkList()
	WZdrwMgr.FreeTaskList()
	WZdrwMgr.FreeTeamList()
	WZdrwMgr.FreeTggMark()
	
	if data == nil or data.hasTeam ~= true then
		print("xp:zdrw-There is no task at present")
		WZdrwMgr.openTeam = false
		ChatMgr.SetTeamAvailable(false)
		print("无组队成员")
		return
	end

	if WZdrwMgr.unlock == false then return end
	
	print("有组队成员")
	ChatMgr.SetTeamAvailable(true)
	WZdrwMgr.openTeam = true
	WZdrwMgr.InitUnitList(data.member)	
	WZdrwMgr.InitTaskList(data.teamTasks)
	WZdrwMgr.UpdateRp2State(data.applyNum > 0)
end


function WZdrwMgr.InitTaskList(msg)
	--声东击西
	if WZdrwMgr.enable == false then return end

	if msg[1] ~= nil then
		local data = msg[1].eastAttackWestTask
		if data == nil or data.hasWorldArea == false then
			print("xp:zdrw-There is no task at present")
			return
		end

		WZdrwMgr.leftTime = data.leftTime
		if data.worleArea1Id ~= nil then
			WZdrwMgr.tasklist[data.worleArea1Id] = WZdrwModel.new({areaId = data.worleArea1Id,leftTime = data.leftTime})
			WZdrwMgr.tasklist[data.worleArea1Id]:BorrowZdrw()
			WZdrwMgr.tgglist[data.worleArea1Id] = WZdrwMgr.NewTggMark(data.worleArea1Id)
		end
		if data.worleArea2Id ~= nil then
			WZdrwMgr.tasklist[data.worleArea2Id] = WZdrwModel.new({areaId = data.worleArea2Id,leftTime = data.leftTime})
			WZdrwMgr.tasklist[data.worleArea2Id]:BorrowZdrw()
			WZdrwMgr.tgglist[data.worleArea2Id] = WZdrwMgr.NewTggMark(data.worleArea2Id)
		end
		WZdrwMgr.AddIconList(data)
		WZdrwMgr.UpdateRp1State(data.canReward)
	else
		print("数值配置其他活动,暂时不支持")
	end

end

function WZdrwMgr.FreeTaskList()
	for k,model in pairs(WZdrwMgr.tasklist) do
		model:Free()
	end
	WZdrwMgr.tasklist = {}
end

function WZdrwMgr.HandZdrwLive(borrows,returns)
	if WZdrwMgr.enable == false then return end
	if WZdrwMgr.isActive == false then return end
	for k,areaId in pairs(borrows) do
		for k,model in pairs(WZdrwMgr.tasklist) do
			if model.areaId == areaId then
				model:BorrowZdrw()
			end
		end
	end

	for k,areaId in pairs(returns) do
		for k,model in pairs(WZdrwMgr.tasklist) do
			if model.areaId == areaId then
				model:ReturnZdrw()
			end
		end
	end
end

function WZdrwMgr.UpdateTeamList(data)
	local function GetModel()
		local model  = {}
		model.rtview = MainUI.GetTeamUI()
		model.box     = {}
		model.box[1]  = wolf.UnitUIMgr:GetUINode(model.rtview, "uiteam/pnTeam1")
		model.box[2]  = wolf.UnitUIMgr:GetUINode(model.rtview, "uiteam/pnTeam2")
		model.box[3]  = wolf.UnitUIMgr:GetUINode(model.rtview, "uiteam/pnTeam3")

		model.uiteam  = wolf.UnitUIMgr:GetUINode(model.rtview, "uiteam")
		model.rightui = wolf.UnitUIMgr:GetUINode(model.rtview, "rightpn")
		model.leftui  = wolf.UnitUIMgr:GetUINode(model.rtview, "leftpn")
		model.btnui   = wolf.UnitUIMgr:GetUINode(model.rtview, "btnclick")

		model.leftui:SetVisible(true)
		model.rightui:SetVisible(false)

		wolf.UnitUIMgr:GetUINode(model.rightui, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
			model.uiteam:Hide()
			model.uiteam:PlayShow()
			model.leftui:SetVisible(true)
			model.rightui:SetVisible(false)
			model.btnui:Show()
		end)
		
		wolf.UnitUIMgr:GetUINode(model.leftui, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
			model.uiteam:Show()
			model.uiteam:PlayHide()
			model.leftui:SetVisible(false)
			model.rightui:SetVisible(true)
			model.btnui:Hide()
		end)

		model.btnui:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
			if UnLockMgr.GetUnLockState(UnLock.ZDRW) then
				PageMgr.OpenMgr("TeamMgr")
			else
				MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.ZDRW))
			end
		end)

		model.UpdateMember = function(data)
			if #data == 0 then
				model.rtview:Hide()
			else
				model.rtview:Show()
				for k,member in ipairs(data) do
					wolf.UnitUIMgr:GetUINode(model.box[k], "ivname"):SetTextStr(member.playerName)
					print("member.pic"..member.pic)
					wolf.UnitUIMgr:GetUINode(model.box[k], "pnicon/clip/icon"):SetImageInfo(member.pic)
					model.box[k]:Show()
				end
				for k=#data+1,3 do
					model.box[k]:Hide()
				end
			end
		end
		model.SetVisible = function(state)
			if model.rtview ~= nil then
				model.rtview:SetVisible(state)
			end
		end
		model.Free = function()
			if model.rtview ~= nil then
				model.rtview:Hide()
			end
		end
		return model
	end

	if WZdrwMgr.uiteam == nil then
		WZdrwMgr.uiteam = GetModel()
	end
	if data ~= nil then
		WZdrwMgr.teamdata = data
		WZdrwMgr.uiteam.UpdateMember(data)
	end
end

function WZdrwMgr.FreeTeamList()
	if WZdrwMgr.uiteam ~= nil then
		WZdrwMgr.uiteam.Free()
		WZdrwMgr.uiteam = nil
	end
end

function WZdrwMgr.DelTeamMember(unitId)
	if WZdrwMgr.uiteam ~= nil then
		WZdrwMgr.uiteam.Free()
		WZdrwMgr.uiteam = nil
	end
end

--声东击西红点
function WZdrwMgr.UpdateRp1State(visible)
	if WZdrwMgr.uiicion ~= nil then
		WZdrwMgr.uiicion.SetRpVisible(visible)
	end
end

--申请红点
function WZdrwMgr.UpdateRp2State(visible)
	MainUI.GetTeamRp():SetVisible(visible)
end

function WZdrwMgr.AddIconList(msg)
	local function NewIcon(data)
		local model  = {}
		model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_event_xsl")
		model.btn    = wolf.UnitUIMgr:GetUINode(model.rtview, "btn")
		model.lbtime = wolf.UnitUIMgr:GetUINode(model.btn, "lbtime")
		model.lbname = wolf.UnitUIMgr:GetUINode(model.btn, "lbname")
		model.ivrp   = wolf.UnitUIMgr:GetUINode(model.btn, "ivrp")

		wolf.UnitUIMgr:GetUINode(model.btn, "img"):SetImageFileInfo("Data/Art/UI_new/icon_item.plist") 
		wolf.UnitUIMgr:GetUINode(model.btn, "img"):SetImageInfo("juedou")
		model.lbname:SetTextStr("world_zdrw_1")

		wolf.UnitUIMgr:GetUINode(model.btn, "lbcnt"):SetVisible(data ~= nil)
		if data ~= nil then
			wolf.UnitUIMgr:GetUINode(model.btn, "lbcnt"):SetTextStr(data.curCount.."/"..data.maxCount)
		end

		wolf.UnitUIMgr:GetUINode(model.btn, "img"):SetLocalScale(cc.p(0.65,0.65))
		model.lbtime:Hide()
		
		MainUI.AddWorldEvents(WEvtMgr.TP.ZDRW,model.rtview)
		model.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
			PageMgr.OpenView("src.app.team.view.TeamTaskView", Common.Pack(1))
		end)
		model.Free = function ()
			model.lbtime = nil
			MainUI.RemoveWorldEvents(WEvtMgr.TP.ZDRW)
       	end
       	model.SetRpVisible = function(visible)
       		model.ivrp:SetVisible(visible)
       	end
        return model
	end
	WZdrwMgr.FreeIconList()
   	WZdrwMgr.uiicion = NewIcon(msg)
end

function WZdrwMgr.FreeIconList()
   	if WZdrwMgr.uiicion ~= nil then
   		WZdrwMgr.uiicion.Free()
   		WZdrwMgr.uiicion = nil
   	end
end

function WZdrwMgr.InitUnitList(data)
	WZdrwMgr.UpdateTeamList(data)
	if data == nil then return end
	for idx,player in ipairs(data) do
		for k,unit in pairs(player.unitList) do
			local data      = {}
			data.unitId     = unit.unitId
			data.unitPic    = unit.unitPic
			data.unitInArea = unit.unitInArea
			data.unitName   = unit.unitName
			data.office     = (idx == 1)
			data.teamtp     = (idx == 1) and WTag.TEAM_LEAD or WTag.TEAM_MEMB
			data.uuid       = player.uniqueId.."_"..unit.unitId
			WZdrwMgr.marklist[data.uuid] = WZdrwMgr.NewMiniMark(data)
		end
		if player.uniqueId == PlayerData.uniqueId then
			print("您加入了队伍")
			WArmyMgr.OnArmyTeamInOut(WTag.JOIN_TEAM)
		end
	end
end

function WZdrwMgr.UpdateMiniMark(unitId,pos)
	if WZdrwMgr.enable == false then return end
	if WZdrwMgr.marklist[unitId] ~= nil then
   		WZdrwMgr.marklist[unitId].UpdatePos(pos)
   	end
end

function WZdrwMgr.GetTeamType(uuid)
	print("uuid "..uuid)
	print(WZdrwMgr.marklist)
	if WZdrwMgr.marklist[uuid] then
   		return WZdrwMgr.marklist[uuid].data.teamtp
   	else
   		return WTag.TEAM_OUT
   	end
end

function WZdrwMgr.NewMiniMark(data)
	local model  = {}
	model.data   = data
	model.mark   = display.newFrame()
	model.mark:NotReleaseByParent()
	model.mark:SetFileInfo("Data/Art/UI_new/world/world_army.plist") 
	model.mark:SetFrame(data.office == true and "zudui_icon_duizhang" or "zudui_icon_duiyuan")
	model.mark:SetLocalScale(cc.p(0.6,0.6))

	local pos = WRoadMgr.GetCityPos(data.unitInArea)
	model.mark:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_SML.x,pos.y/WCoe.MAP_BIG_SML.y))

	WMiniMgr.ZYBD_VIEW:AddChild(model.mark)

	model.Free = function()
		if model.mark ~= nil then
			model.mark:UnActive()
			model.mark = nil
		end
		WZdrwMgr.marklist[data.uuid] = nil
	end

	model.UpdatePos = function(pos)
		if model.mark ~= nil then
			model.mark:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_SML.x,pos.y/WCoe.MAP_BIG_SML.y))
		end
	end
	return model
end


function WZdrwMgr.DelMiniMark(unitId)
	local list = {}
	for uuid,mark in pairs(WZdrwMgr.marklist) do
		local isfind = string.find(uuid,unitId.."_")
		if isfind then
			mark.Free()
			table.insert(list,uuid)
		end
	end
	for key,uuid in pairs(list) do
		WZdrwMgr.marklist[uuid] = nil
	end

	if WZdrwMgr.teamdata ~= nil then
		for k,unit in pairs(WZdrwMgr.teamdata) do
			if unit.uniqueId == unitId then
				table.remove(WZdrwMgr.teamdata,k)
				WZdrwMgr.UpdateTeamList(WZdrwMgr.teamdata)
				return
			end
		end
	end
end

function WZdrwMgr.FreeMarkList()
	for uuid,mark in pairs(WZdrwMgr.marklist) do
		mark.Free()
	end
	WZdrwMgr.marklist = {}
end

function WZdrwMgr.NewTggMark(areaId)
	local model  = {}
	model.data   = data
	model.mark   = display.newFrame()
	model.mark:NotReleaseByParent()
	model.mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
	model.mark:SetFrame("map_dian_4")

	local pos = WRoadMgr.GetCityPos(areaId)
	model.mark:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_SML.x,pos.y/WCoe.MAP_BIG_SML.y))
	WMiniMgr.ZYBD_VIEW:AddChild(model.mark)

	model.Free = function()
		if model.mark ~= nil then
			model.mark:UnActive()
			model.mark = nil
		end
		WZdrwMgr.tgglist[areaId] = nil
	end
	return model
end

function WZdrwMgr.FreeTggMark()
	for areaid,model in pairs(WZdrwMgr.tgglist) do
		model.Free()
	end
	WZdrwMgr.tgglist = {}
end

function WZdrwMgr.OnArmyMove(uuid,pos)
	if WZdrwMgr.enable == false then return end
	if WZdrwMgr.marklist[uuid] ~= nil then
		WZdrwMgr.marklist[uuid].UpdatePos(pos)
	end
end

--离开队伍
function WZdrwMgr.OnTeamMemberOut(data)
	if WZdrwMgr.enable == false then return end
	WZdrwMgr.DelMiniMark(data.outPlayerUniqueId)

	if data.outPlayerUniqueId == PlayerData.uniqueId then
		WZdrwMgr.FreeMarkList()
		WZdrwMgr.FreeTaskList()
		WZdrwMgr.FreeTeamList()
		WZdrwMgr.FreeTggMark()
		ChatMgr.SetTeamAvailable(false)
		WArmyMgr.OnArmyTeamInOut(WTag.TEAM_OUT)
		print("您离开了队伍")
	end
end

--给其他成员添加加入成员的推送信息
function WZdrwMgr.OnTeamMemberJoin(data)
	if WZdrwMgr.enable == false then return end
	for idx,player in ipairs(data.member) do
		for k,unit in pairs(player.unitList) do
			local data          = {}
			data.uuid           = player.uniqueId.."_"..unit.unitId
			if WZdrwMgr.marklist[data.uuid] == nil then
				data.unitId     = unit.unitId
				data.unitPic    = unit.unitPic
				data.unitInArea = unit.unitInArea
				data.unitName   = unit.unitName
				data.office     = (idx == 1)
				data.teamtp     = (idx == 1) and WTag.TEAM_LEAD or WTag.TEAM_MEMB
				data.uuid       = player.uniqueId.."_"..unit.unitId
				WZdrwMgr.marklist[data.uuid] = WZdrwMgr.NewMiniMark(data)
			end
		end
	end
	WZdrwMgr.UpdateTeamList(data.member)
end

--轮次变化,刷新任务
function WZdrwMgr.TeamTaskChange(data)
	if WZdrwMgr.enable == false then return end
	WZdrwMgr.FreeTaskList()
	WZdrwMgr.FreeTggMark()
	WZdrwMgr.FreeMarkList2()
	WZdrwMgr.ShowTurnSuccess()
	local msg = {[1] = data}

	WZdrwMgr.InitTaskList(msg)
	
	if WZdrwMgr.parent then
		WZdrwMgr.InitMarkList2(WZdrwMgr.parent)
	end
end

function WZdrwMgr.ShowTurnSuccess()
	WZdrwMgr.uisuc = wolf.UnitUIMgr:CreateUITemplate("world_zdrw_suc")
	WZdrwMgr.uisuc:NotReleaseByParent()
	WZdrwMgr.uisuc:Hide()
	WZdrwMgr.uisuc:SetLocalPos(cc.p(0,0))
	WUIMgr.UICT:AddChild(WZdrwMgr.uisuc)

	WZdrwMgr.uisuc:Show()
	WZdrwMgr.uisuc:SetLocalAlpha(0)
	local action = wolf.DoSequence:Create(wolf.DoFadeIn:Create(0.5), wolf.DoDelayTime:Create(1), wolf.DoFadeOut:Create(0.5))
	action:AddEventLua(Evt.Evt_Core_DoAction_Over, function ()
		WZdrwMgr.FreeTurnSuccess()
	end)
	WZdrwMgr.uisuc:RunAction(action)
end

function WZdrwMgr.FreeTurnSuccess()
	if WZdrwMgr.uisuc ~= nil then
		WZdrwMgr.uisuc:UnActive()
		WZdrwMgr.uisuc = nil
	end
end

--中地图逻辑----
function WZdrwMgr.InitMarkList2(parent)
	WZdrwMgr.parent = parent
	WZdrwMgr.midtgglist = {}
    if WZdrwMgr.tasklist ~= nil then
        for areaId,taskmodel in pairs(WZdrwMgr.tasklist) do
        	WZdrwMgr.HandleMarkList2(taskmodel.areaId)
        end
    end
end

function WZdrwMgr.HandleMarkList2(areaId)
	local function NewMark()
		local model  = {}
		model.mark   = display.newFrame()
		model.mark:NotReleaseByParent()
		model.mark:SetFileInfo("Data/Art/UI_new/icon_item.plist") 
		model.mark:SetFrame("juedou")
		model.mark:SetLocalScale(0.5)

		local pos1 = WRoadMgr.GetCityPos(areaId)
		local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_MID.x,pos1.y/WCoe.MAP_BIG_MID.y)
		model.mark:SetLocalPos(pos2)
		WZdrwMgr.parent:AddChild(model.mark)

		model.Free = function()
			if model.mark ~= nil then
				model.mark:UnActive()
				model.mark = nil
			end

			if WZdrwMgr.midtgglist[areaId] ~= nil then
				WZdrwMgr.midtgglist[areaId] = nil
			end
		end
		return model
	end

	if WZdrwMgr.parent ~= nil and WZdrwMgr.midtgglist ~= nil then
		WZdrwMgr.midtgglist[areaId] = NewMark()
	end
end

function WZdrwMgr.FreeMarkList2()
	for uuid,mark in pairs(WZdrwMgr.midtgglist) do
		mark.Free()
	end
	WZdrwMgr.parent = nil
	WZdrwMgr.midtgglist = {}
end

function WZdrwMgr.UnlockPush()
	if WZdrwMgr.enable == false then return end
	WZdrwMgr.unlock = true
	if WZdrwMgr.tatoldata ~= nil then
		WZdrwMgr.InitTeamTask(WZdrwMgr.tatoldata)
	end
end

function WZdrwMgr.UpdateUnlock()
	WZdrwMgr.unlock = UnLockMgr.GetUnLockState(UnLock.SDJX)
end
