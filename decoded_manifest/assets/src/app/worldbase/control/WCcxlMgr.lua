--主城血量变化
WCcxlMgr = WCcxlMgr or {}
WCcxlMgr.__name = "WCcxlMgr"
WCcxlMgr.arealist = {[101]="san_slg_wei",[201]="san_slg_shu",[301]="san_slg_wu",[1]="san_slg_yuan"}

function WCcxlMgr.Init()
	WCcxlMgr.ccxllist  = {}
	WCcxlMgr.marklist  = {}
	WCcxlMgr.iconmodel = nil
end

function WCcxlMgr.Free()
	WCcxlMgr.FreeList()
end

function WCcxlMgr.Start()
end

function WCcxlMgr.Over()
	WCcxlMgr.FreeList()
end

function WCcxlMgr.InitList()
	for areaId,state in pairs(WCcxlMgr.arealist) do
        WCcxlMgr.ccxllist[areaId] = WCcxlModel.new(areaId,100,100)
        WCcxlMgr.ccxllist[areaId]:BorrowCcxl()
        WCcxlMgr.HandleMarkList(areaId)
    end
end

function WCcxlMgr.FreeList()
    if WCcxlMgr.ccxllist ~= nil then
        for k,model in pairs(WCcxlMgr.ccxllist) do
            model:ReturnCcxl()
        end
    end

    if WCcxlMgr.marklist ~= nil then
        for k,model in pairs(WCcxlMgr.marklist) do
            model.Free()
        end
    end
    WCcxlMgr.marklist = {}
    WCcxlMgr.ccxllist = {}

    if WCcxlMgr.iconmodel ~= nil then
    	WCcxlMgr.iconmodel.Free()
    	WCcxlMgr.iconmodel = nil
    end
end

function WCcxlMgr.HandCcxlLive(borrows,returns)
    if WGroupMgr.IsInEpt() == true then
        for k,areaId in pairs(borrows) do
            if WCcxlMgr.ccxllist[areaId] ~= nil then
                WCcxlMgr.ccxllist[areaId]:BorrowCcxl()
            end
        end
        for k,areaId in pairs(returns) do
            if WCcxlMgr.ccxllist[areaId] ~= nil then
                WCcxlMgr.ccxllist[areaId]:ReturnCcxl()
            end
        end
    end
end

function WCcxlMgr.HandleMarkList(areaId)
	local function NewMark()
		local model  = {}
		model.mark   = display.newFrame()
		model.mark:NotReleaseByParent()
		model.mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
		model.mark:SetFrame(areaId == 1 and "shijie_map_icon_gong" or "shijie_map_icon_shou")

		local ivicon = display.newFrame()
		ivicon:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
		ivicon:SetFrame(areaId == 1 and "btn_map_gongji" or "btn_map_fangyu")
		ivicon:SetLocalPos(cc.p(0,3))
		model.mark:AddChild(ivicon)

		local size = model.mark:GetRect()
		local pos1 = WRoadMgr.GetCityPos(areaId)
		local pos2 = cc.p(pos1.x/WCoe.MAP_BIG_SML.x,pos1.y/WCoe.MAP_BIG_SML.y)
		model.mark:SetLocalPos(cc.pAdd(pos2,cc.p(0,size.h/2)))
		WMiniMgr.ZYBD_VIEW:AddChild(model.mark)

		model.Free = function()
			if model.mark ~= nil then
				model.mark:UnActive()
				model.mark = nil
			end

			if WHjrwMgr.marklist and WHjrwMgr.marklist[areaId] ~= nil then
				WHjrwMgr.marklist[areaId] = nil
			end
		end
		return model
	end
   	WCcxlMgr.marklist[areaId] = NewMark()
end

function WCcxlMgr.ShowOverEffect(areaId)
	local map = {[101] = "img_force_1",[201] = "img_force_2",[301] = "img_force_3",[1] = "img_force_7"}
	WCcxlMgr.resultview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_kfyz_result.layout")
	WCcxlMgr.resultview:Hide()

	local lbmsg  = wolf.UnitUIMgr:GetUINode(WCcxlMgr.resultview, "rootview/lbmsg")
	local pnbg   = wolf.UnitUIMgr:GetUINode(WCcxlMgr.resultview, "rootview/pnbg")
	local bkbtn  = wolf.UnitUIMgr:GetUINode(WCcxlMgr.resultview, "rootview/bkbtn")
	local ivicon = wolf.UnitUIMgr:GetUINode(WCcxlMgr.resultview, "rootview/icon")
	if areaId == 1 then
		lbmsg:SetTextStr(string.format(Utils.GetString("world_info_guomiewang2"),Utils.GetString(WCcxlMgr.arealist[areaId])))
	else
		lbmsg:SetTextStr(string.format(Utils.GetString("world_info_guomiewang1"),Utils.GetString(WCcxlMgr.arealist[areaId])))
	end
	ivicon:SetImageInfo(map[areaId])

	bkbtn:Hide()
	lbmsg:Hide()
	pnbg:Hide()

	WCcxlMgr.resultview:PlayShow()
	WCcxlMgr.resultview:AddEventLua(Evt.Evt_Core_UI_Show_Over,function()
		bkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
		if WCcxlMgr.resultview then
				wolf.UnitUIMgr:GetInstance():RemoveUI(WCcxlMgr.resultview)
				WCcxlMgr.resultview = nil
			end
		end)

		pnbg:PlayShow()
		pnbg:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
			lbmsg:Hide()
			lbmsg:PlayShow()
			WViewMgr.ShakeScreen(WTag.SHAKE_SCREEN_STRONG,0.15)
			lbmsg:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
				bkbtn:Show()
			end)
		end)
	end)
end

function WCcxlMgr.PushAreaHpChange(data,isinit)
	if WCcxlMgr.ccxllist[data.areaId] then
		print("PushAreaHpChange:".." "..data.areaId.." "..data.areaHp.." "..data.areaMaxHp)
		WCcxlMgr.ccxllist[data.areaId]:UpdateHp(data.areaHp,data.areaMaxHp)

		if isinit == false and data.areaHp == 0 then
			WCcxlMgr.ShowOverEffect(data.areaId)
		end
		if data.areaHp == 0 then
			WCityMgr.GetCityById(data.areaId):BeAreaRuins()
		end
	end
end



