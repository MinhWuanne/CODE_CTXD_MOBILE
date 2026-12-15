--红将任务
WHjrwMgr = WHjrwMgr or {}
WHjrwMgr.__name = "WHjrwMgr"

function WHjrwMgr.Init()
	WHjrwMgr.isActive = false
end

function WHjrwMgr.Start()
end

function WHjrwMgr.Over()
	WHjrwMgr.isActive = false
	WHjrwMgr.FreeList()
end

function WHjrwMgr.Free()
	WHjrwMgr.isActive = false
	WHjrwMgr.FreeList()
end

function WHjrwMgr.FreeList()
	if WHjrwMgr.list then
		for k,model in pairs(WHjrwMgr.list) do
			model:Free()
		end
	end
	WHjrwMgr.list = {}

	if WHjrwMgr.iconlist then
		for k,model in pairs(WHjrwMgr.iconlist) do
			model.Free()
		end
	end
	WHjrwMgr.iconlist  = {}

	if WHjrwMgr.marklist1 then
		for k,model in pairs(WHjrwMgr.marklist1) do
			model.Free()
		end
	end
	WHjrwMgr.marklist1  = {}
end

function WHjrwMgr.IsTouchInEvt(touchType,touchpos)
	if WHjrwMgr.list ~= nil then
	    local touchpos = WViewMgr.GetDsnPos(touchpos)
	    for var, wevt in pairs(WHjrwMgr.list) do
	        if wevt:IsInEvt(touchpos) then
	           wevt:AddEventLua(touchType,touchpos)
	           return true
	        end
	    end
	end
    return false
end

function WHjrwMgr.Update(delta)
	if WHjrwMgr.isActive == false then return end
	for cityId,model in pairs(WHjrwMgr.list) do
		model:Update(delta)
	end
end

function WHjrwMgr.HandHjrwLive(borrows,returns)
	if WHjrwMgr.isActive == false then return end
	for k,cityId in pairs(borrows) do
		for k,model in pairs(WHjrwMgr.list) do
			if model.cityid == cityId then
				model:BorrowHjrw()
			end
		end
	end

	for k,cityId in pairs(returns) do
		for k,model in pairs(WHjrwMgr.list) do
			if model.cityid == cityId then
				model:ReturnHjrw()
			end
		end
	end
end

function WHjrwMgr.InitHjrwList(tasklist)
	WHjrwMgr.FreeList()
	
	WHjrwMgr.list       = {}
	WHjrwMgr.iconlist   = {}
	WHjrwMgr.marklist1  = {}

	if tasklist == nil then 
		print("tasklist = nil")
		return 
	end
	for k,data in pairs(tasklist) do
		WHjrwMgr.HandleIconList(data)
		if data.visible == true then
			WHjrwMgr.list[data.heroId] = WHjrwModel.new(data)
			WHjrwMgr.list[data.heroId]:BorrowHjrw()
			WHjrwMgr.HandleMarkList1(data)
		end
	end
	WHjrwMgr.isActive = true
end

function WHjrwMgr.Remove(heroId)
	if WHjrwMgr.list[heroId] then
		WHjrwMgr.list[heroId]:Free()
		WHjrwMgr.list[heroId] = nil
	end
	if WHjrwMgr.iconlist[heroId] then
		WHjrwMgr.iconlist[heroId].Free()
		WHjrwMgr.iconlist[heroId] = nil
	end
	if WHjrwMgr.marklist1[heroId] then
		WHjrwMgr.marklist1[heroId].Free()
		WHjrwMgr.marklist1[heroId] = nil
	end
	if WHjrwMgr.marklist2 ~= nil and WHjrwMgr.marklist2[heroId] then
		WHjrwMgr.marklist2[heroId].Free()
		WHjrwMgr.marklist2[heroId] = nil
	end
end

function WHjrwMgr.PushHjrw(data)
	WHjrwMgr.Remove(data.heroId)
	WHjrwMgr.HandleIconList(data)
	if data.visible == false then
		return
	end
	WHjrwMgr.list[data.heroId] = WHjrwModel.new(data)
	WHjrwMgr.list[data.heroId]:BorrowHjrw()
	WHjrwMgr.HandleMarkList1(data)
	WHjrwMgr.HandleMarkList2(data)
end

function WHjrwMgr.PushHjrwEnd(data)
	WHjrwMgr.Remove(data.heroId)
end

function WHjrwMgr.HandleIconList(data)
	local function NewIcon(data)
		local model  = {}
		model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_event_xsl")
		model.btn    = wolf.UnitUIMgr:GetUINode(model.rtview, "btn")
		model.lbtime = wolf.UnitUIMgr:GetUINode(model.btn, "lbtime")
		model.lbname = wolf.UnitUIMgr:GetUINode(model.btn, "lbname")
		model.lbcnt  = wolf.UnitUIMgr:GetUINode(model.btn, "lbcnt")

		model.lbname:SetTextStr(data.heroName)
		model.lbcnt:SetTextStr(data.progress)
		MainUI.AddWorldEvents(data.heroId,model.rtview)
		model.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
			print(data)
			if data.type == WTag.HERO_RED_TASK then
		    	if data.storeType == 3 then
		    		PageMgr.OpenMgr("GeneralsConversionMgr",Common.Pack(1,data.heroId))
		    	else
		    		PageMgr.OpenMgr("RedGeneralsMgr",Common.Pack(data.heroId))
		    	end
		    		
		    	return
			end
			if data.type == WTag.HERO_GOLD_TASK then
				if data.storeType == 4 then
					PageMgr.OpenMgr("GeneralsConversionMgr",Common.Pack(2,data.heroId))
		    	else
		    		PageMgr.OpenMgr("GodGeneralsMgr",Common.Pack(data.heroId))
		    	end
				return
			end
		end)
       	
       	model.Free = function ()
			if model.timer ~= nil then
				wolf.TimerMgr:GetInstance():RemoveTimer(model.timer)
				model.timer = nil
			end
			model.lbtime = nil
			MainUI.RemoveWorldEvents(data.heroId)
       	end

        model.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
            data.refreshTime = data.refreshTime - 1000
            if model.lbtime then
                if data.refreshTime > 0 then  
                    model.lbtime:SetTextStr(Utils.Time2MS(data.refreshTime/1000))
                else
                	model.lbtime:Hide()
                end
            end
        end, 1, false)

        return model
	end
   	WHjrwMgr.iconlist[data.heroId] = NewIcon(data)
end

function WHjrwMgr.HandleMarkList1(data)
	local function NewMark()
		local model  = {}
		model.heroId = data.heroId
		model.mark   = display.newFrame()
		model.mark:NotReleaseByParent()
		model.mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 

		if data.type == WTag.HERO_GOLD_TASK then
			model.mark:SetFrame("shijie_map_icon_jin")
		else
			model.mark:SetFrame("shijie_map_icon_hong")
		end

		local ivicon   = display.newFrame()
		ivicon:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
		ivicon:SetFrame("hong")
		ivicon:SetLocalPos(cc.p(0,3))
		model.mark:AddChild(ivicon)

		local size = model.mark:GetRect()
		local pos1 = WRoadMgr.GetCityPos(data.areaId)
		local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_SML.x,pos1.y/WCoe.MAP_BIG_SML.y)
		model.mark:SetLocalPos(cc.pAdd(pos2,cc.p(0,size.h/2)))
		WMiniMgr.ZYBD_VIEW:AddChild(model.mark)

		model.Free = function()
			if model.mark ~= nil then
				model.mark:UnActive()
				model.mark = nil
			end

			if WHjrwMgr.marklist1[model.heroId] ~= nil then
				WHjrwMgr.marklist1[model.heroId] = nil
			end
		end
		return model
	end
   	WHjrwMgr.marklist1[data.heroId] = NewMark()
end

function WHjrwMgr.InitMarkList2(parent)
	WHjrwMgr.parent = parent
	WHjrwMgr.marklist2 = {}
    if WHjrwMgr.list ~= nil then
        for k,hjrw in pairs(WHjrwMgr.list) do
        	WHjrwMgr.HandleMarkList2(hjrw.data)
        end
    end
end

function WHjrwMgr.FreeMarkList2()
	WHjrwMgr.parent = nil
    if WHjrwMgr.marklist2 ~= nil then
        for k,model in pairs(WHjrwMgr.marklist2) do
        	model.Free()
        end
        WHjrwMgr.marklist2 = {}
    end
end

function WHjrwMgr.HandleMarkList2(data)
	local function NewMark()
		local model = {}
		model.heroId = data.heroId
		model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_map_evt", true)
		model.rtview:NotReleaseByParent()
		model.ivIcon = wolf.UnitUIMgr:GetUINode(model.rtview , "ivIcon")
		model.ivIcon:SetImageFileInfo("Data/Art/UI_new/pic_hero_120.plist")
		model.ivIcon:SetImageInfo(data.heroPic)

		local pos1 = WRoadMgr.GetCityPos(data.areaId)
		local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_MID.x-20,pos1.y/WCoe.MAP_BIG_MID.y-20)
		model.rtview:SetLocalPos(pos2)
		WHjrwMgr.parent:AddChild(model.rtview)

		model.Free = function ()
			if model.rtview ~= nil then
				model.rtview:UnActive()
				model.rtview = nil
			end
			if WHjrwMgr.marklist2[model.heroId] ~= nil then
				WHjrwMgr.marklist2[model.heroId] = nil
			end
		end
		return model
	end 
	if data ~= nil and WHjrwMgr.parent ~= nil and WHjrwMgr.marklist2 ~= nil then
		WHjrwMgr.marklist2[data.heroId] = NewMark()
	end
end

function WHjrwMgr.Test()
	local data1 = {}
	data1.visible = true
	data1.heroId=44
	data1.areaId=9
	data1.refreshTime=16465456 
	data1.pic="lvbu"
	data1.dialogue=12031
	data1.heroName = "吕布"
	data1.progress = "2/8"

	local data2 = {}
	data2.visible = true
	data2.heroId=44
	data2.areaId=8
	data2.refreshTime=16465456 
	data2.pic="diaochan"
	data2.dialogue=12031
	data2.heroName = "曹操"
	data2.progress = "2/8"

	WHjrwMgr.InitHjrwList({data1,data2})
end
