--押送部队
WYsbdMgr = WYsbdMgr or {}
WYsbdMgr.__name = "WYsbdMgr"

function WYsbdMgr.Init()
	WYsbdMgr.isActive = false
	WYsbdMgr.list       = {}
	WYsbdMgr.marklist1  = {}
	WYsbdMgr.marklist2  = {}
end

function WYsbdMgr.Start()
	WYsbdMgr.list       = {}
	WYsbdMgr.marklist1  = {}
	WYsbdMgr.marklist2  = {}
	WYsbdMgr.isActive = true
end

function WYsbdMgr.Over()
	WYsbdMgr.isActive = false
	WYsbdMgr.FreeYsbdList()
end

function WYsbdMgr.Free()
	WYsbdMgr.isActive = false
	WYsbdMgr.FreeYsbdList()
end

function WYsbdMgr.IsTouchInYsbd(touchType,touchpos)
    local touchpos = WViewMgr.GetDsnPos(touchpos)
    for var, model in pairs(WYsbdMgr.list) do
        if model:IsInYsbd(touchpos) then
           model:AddEventLua(touchType,touchpos)
           return true
        end
    end
    return false
end

function WYsbdMgr.HandYsbdLive(borrows,returns)
	if WYsbdMgr.isActive == false then return end
	for k,cityId in pairs(borrows) do
		for cityId,model in pairs(WYsbdMgr.list) do
			if model.data.cityid == cityId then
				model:BorrowYsbd()
			end
		end
	end

	for k,cityId in pairs(returns) do
		for k,model in pairs(WYsbdMgr.list) do
			if model.data.cityid == cityId then
				model:ReturnYsbd()
			end
		end
	end
end

function WYsbdMgr.InitYsbdList(escortTroop)
	WYsbdMgr.FreeYsbdList()

	for k,troop in pairs(escortTroop) do
		WYsbdMgr.list[troop.areaId] = WYsbdModel.new(troop)	
		WYsbdMgr.list[troop.areaId]:BorrowYsbd()
		WYsbdMgr.HandleMarkList1(troop.areaId)
	end
end

function WYsbdMgr.FreeYsbdList()
	for k,model in pairs(WYsbdMgr.list) do
		model:Free()
	end
	WYsbdMgr.list  = {}

	if WYsbdMgr.marklist1 then
		for k,model in pairs(WYsbdMgr.marklist1) do
			model.Free()
		end
	end
	WYsbdMgr.marklist1  = {}
end

function WYsbdMgr.PushYsbd(escortTroop)
	if escortTroop.leftNum == 0 then
		WYsbdMgr.Remove(escortTroop.areaId)
		return
	end
	if WYsbdMgr.list[escortTroop.areaId] == nil then
		WYsbdMgr.list[escortTroop.areaId] = WYsbdModel.new(escortTroop)	
		WYsbdMgr.list[escortTroop.areaId]:BorrowYsbd()
		WYsbdMgr.HandleMarkList1(escortTroop.areaId)
	end
end

function WYsbdMgr.PushYsbdRwd(data)
	local msg = ""
	for k,rwd in pairs(data.reward) do
		msg = msg..rwd.name..rwd.num
	end
	msg = string.format(Utils.GetString("world_info_killzybd"),data.armyName,msg)

	if WYsbdMgr.msgpnl == nil then 
		WYsbdMgr.msgpnl = wolf.UnitUIMgr:CreateUITemplate("world_zybd_reward")
		WYsbdMgr.msgpnl:NotReleaseByParent()
		WUIMgr.UICT:AddChild(WYsbdMgr.msgpnl)
	end

	local rootview = wolf.UnitUIMgr:GetUINode(WYsbdMgr.msgpnl, "rootview")
	wolf.UnitUIMgr:GetUINode(rootview, "lbmsg"):SetTextStr(msg)
    rootview:BreakPlay()
    rootview:Show()
    rootview:PlayHide()
end

function WYsbdMgr.HandleMarkList1(areaId)
	local function NewMark()
		local model  = {}
		model.mark   = display.newFrame()
		model.mark:NotReleaseByParent()
		model.mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
		model.mark:SetFrame("shijie_map_icon_man")

		local lbforce = display.newText()
		local attr = lbforce:GetTextData()
		attr:SetFontTemplate("new_common")
		attr:SetFontSize(18)
		attr:SetHorAligment(1)
		attr:SetText(Utils.GetString("nation_task_man"))
		lbforce:SetText(attr)
		lbforce:SetLocalPos(cc.p(-2,3))
		model.mark:AddChild(lbforce)

		local size = model.mark:GetRect()
		local pos1 = WRoadMgr.GetCityPos(areaId)
		local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_SML.x,pos1.y/WCoe.MAP_BIG_SML.y)
		model.mark:SetLocalPos(cc.pAdd(pos2,cc.p(0,size.h/2)))
		WMiniMgr.YSBD_VIEW:AddChild(model.mark)

		model.Free = function()
			if model.mark ~= nil then
				model.mark:UnActive()
				model.mark = nil
			end

			if WYsbdMgr.marklist1[areaId] ~= nil then
				WYsbdMgr.marklist1[areaId] = nil
			end
		end
		return model
	end
   	WYsbdMgr.marklist1[areaId] = NewMark()
end

function WYsbdMgr.InitMarkList2(parent)
	WYsbdMgr.parent = parent
	WYsbdMgr.marklist2 = {}
    if WYsbdMgr.list ~= nil then
        for areaId,model in pairs(WYsbdMgr.list) do
        	WYsbdMgr.HandleMarkList2(areaId)
        end
    end
end

function WYsbdMgr.FreeMarkList2()
	WYsbdMgr.parent = nil
    if WYsbdMgr.marklist2 ~= nil then
        for k,model in pairs(WYsbdMgr.marklist2) do
        	model.Free()
        end
        WYsbdMgr.marklist2 = {}
    end
end

function WYsbdMgr.HandleMarkList2(areaId)
	local function NewMark()
		local model  = {}
		model.mark   = display.newFrame()
		model.mark:NotReleaseByParent()
		model.mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
		model.mark:SetFrame("shijie_map_icon_man")
		model.mark:SetLocalScale(1.2)

		local lbforce = display.newText()
		local attr = lbforce:GetTextData()
		attr:SetFontTemplate("new_common")
		attr:SetFontSize(18)
		attr:SetHorAligment(1)
		attr:SetText(Utils.GetString("nation_task_man"))
		lbforce:SetText(attr)
		lbforce:SetLocalPos(cc.p(-2,3))
		model.mark:AddChild(lbforce)

		local pos1 = WRoadMgr.GetCityPos(areaId)
		local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_MID.x,pos1.y/WCoe.MAP_BIG_MID.y)
		model.mark:SetLocalPos(pos2)
		WYsbdMgr.parent:AddChild(model.mark)

		model.Free = function()
			if model.mark ~= nil then
				model.mark:UnActive()
				model.mark = nil
			end

			if WYsbdMgr.marklist2[areaId] ~= nil then
				WYsbdMgr.marklist2[areaId] = nil
			end
		end
		return model
	end

	if WYsbdMgr.parent ~= nil and WYsbdMgr.marklist2 ~= nil then
		WYsbdMgr.marklist2[areaId] = NewMark()
	end
end

function WYsbdMgr.Remove(areaId)
	if WYsbdMgr.list[areaId] then
		WYsbdMgr.list[areaId]:Free()
		WYsbdMgr.list[areaId] = nil
	end
	if WYsbdMgr.marklist1[areaId] then
		WYsbdMgr.marklist1[areaId].Free()
		WYsbdMgr.marklist1[areaId] = nil
	end
	if WYsbdMgr.marklist2 ~= nil and WYsbdMgr.marklist2[areaId] then
		WYsbdMgr.marklist2[areaId].Free()
		WYsbdMgr.marklist2[areaId] = nil
	end
end