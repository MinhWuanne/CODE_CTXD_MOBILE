GeneralsEnterMgr = tableEx("GeneralsEnterMgr", GeneralsEnterMgr)

GeneralsEnterMgr.EnterType = {None = 0, Red = 1, Gold = 2, FinalGod = 3, Platinum = 6, Platinum1 = 7}

function GeneralsEnterMgr.Init()
	GeneralsEnterMgr.queMgr = require "src.app.generalsEnter.data.GeneralsEnterNetWorkQue"
end

function GeneralsEnterMgr.Free()
	GeneralsEnterMgr.queMgr.Clear()
	GeneralsEnterMgr.queMgr = nil
end

function GeneralsEnterMgr.Alloc()
	if GeneralsEnterMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(GeneralsEnterMgr.layout)
	end

end

function GeneralsEnterMgr.Enter( type )
	--clog()
    --local type = 3
    --print( "----------------  GeneralsEnterMgr.Enter type == " .. type )
    if type == GeneralsEnterMgr.EnterType.Red then
		if VersionMgr.IsEnable(VersionMgr.FuncEnum.CSH) then
			PageMgr.OpenMgr("GeneralsEnterMgr",{type})
		else
			GeneralsEnterMgr.EnterGeneralsMgr(type)
		end
	elseif type == GeneralsEnterMgr.EnterType.Gold then
		if VersionMgr.IsEnable(VersionMgr.FuncEnum.HZJ) then
			PageMgr.OpenMgr("GeneralsEnterMgr",{type})
		else
			GeneralsEnterMgr.EnterGeneralsMgr(type)
		end
	elseif type == GeneralsEnterMgr.EnterType.FinalGod then
		--print( "GeneralsEnterMgr.EnterType.FinalGod == " .. GeneralsEnterMgr.EnterType.FinalGod )
        PageMgr.OpenMgr("GeneralsEnterMgr",{type})    -- 这个函数会 调用 GeneralsEnterMgr 的Start 方法
	end
end

--
function GeneralsEnterMgr.Start(type)
	--print( "------------------ GeneralsEnterMgr.Start  type == " .. type )
    GeneralsEnterMgr.Alloc()
	GeneralsEnterMgr.dataMgr = require("src.app.generalsEnter.data.GeneralsEnterData").new()
	GeneralsEnterMgr.view    = require("src.app.generalsEnter.view.GeneralsEnterView").new(type)
	GeneralsEnterMgr.networkQueue,GeneralsEnterMgr.netId = GeneralsEnterMgr.queMgr.GetNetWorkQue()



	local titile = "red_generals"
	if type == GeneralsEnterMgr.EnterType.Gold then
		titile = "god_generals"
	elseif type == GeneralsEnterMgr.EnterType.FinalGod then
		titile = "final_god_generals"
	end

	UITitle.SetTitle("GeneralsEnterMgr", "generals_enter.layout", 0, titile, nil, nil, 2)
	-- UITitle.SetTitle("GeneralsEnterMgr","generals_enter.layout",0,titile)
	GeneralsEnterMgr.type = type
	GeneralsEnterMgr.LoadViewInfo()
end

function GeneralsEnterMgr.Over()
	if GeneralsEnterMgr.view then
		GeneralsEnterMgr.view:Over()
	end
	GeneralsEnterMgr.Alloc()
	GeneralsEnterMgr.networkQueue = GeneralsEnterMgr.queMgr.ClearNetWorkQue()
    GeneralsEnterMgr.netId = -1
    GeneralsEnterMgr.type = 0
end

function GeneralsEnterMgr.LoadViewInfo( )
	if GeneralsEnterMgr.type == GeneralsEnterMgr.EnterType.FinalGod then
		GeneralsEnterMgr.view:UpdateEnterView(nil)
	else
		local requestDatas = {name = "getListInfo",storeType = GeneralsEnterMgr.type}
		GeneralsEnterMgr.dataMgr:SetRequestParams(requestDatas)
		GeneralsEnterMgr.networkQueue[#GeneralsEnterMgr.networkQueue + 1] = GeneralsEnterMgr.ShowView
		GeneralsEnterMgr.dataMgr:LoadListDatas(GeneralsEnterMgr.netId)
	end

end

function GeneralsEnterMgr.ShowView( )
	local data = GeneralsEnterMgr.dataMgr:GetListDatas()
	if data then
        GeneralsEnterMgr.view:UpdateEnterView(data)
	end
end

function GeneralsEnterMgr.EnterExchangeMgr( type ) --切换界面
	--print( "------------------ GeneralsEnterMgr.EnterExchangeMgr  type == " .. type )
    --log()

    if( GeneralsEnterMgr.EnterType.Platinum1 == type ) then      --进入 金将转暗金将
    	local cb = function ( ... )
    		if GeneralsEnterMgr.dataMgr:GetCheckResult() then
    			PageMgr.OpenMgr("GeneralsConversionDarkgoldMgr",{type})
    		else
    			MessageInfo.ShowMsgError("generals_enter_exchange7_er")
    		end
    	end
    	local requestDatas = {name = "checkDarkGoldEnterList"}
		GeneralsEnterMgr.dataMgr:SetRequestParams(requestDatas)
		GeneralsEnterMgr.networkQueue[#GeneralsEnterMgr.networkQueue + 1] = cb
		GeneralsEnterMgr.dataMgr:CheckDarkGoldEnterList(GeneralsEnterMgr.netId)
        return
    end

    type = type or GeneralsEnterMgr.type
	if type == GeneralsEnterMgr.EnterType.FinalGod then
		type = GeneralsEnterMgr.EnterType.Platinum
	end

	PageMgr.OpenMgr("GeneralsConversionMgr",{type})
end

function GeneralsEnterMgr.EnterGeneralsMgr( type )
	--print( "------------------ GeneralsEnterMgr.EnterGeneralsMgr  type == ")
    --print( type )
	print(GeneralsEnterMgr.type)
	type = type or GeneralsEnterMgr.type
	if type == GeneralsEnterMgr.EnterType.Red then
		PageMgr.OpenMgr("RedGeneralsMgr")
	elseif type == GeneralsEnterMgr.EnterType.Gold then
		PageMgr.OpenMgr("GodGeneralsMgr")
	end
end

function GeneralsEnterMgr.EnterFinalGodGeneralsMgr( type )
	--print( "------------------ GeneralsEnterMgr.EnterFinalGodGeneralsMgr  type == " .. type )
    PageMgr.OpenMgr("FinalGodGeneralsMgr", {type})
end

function GeneralsEnterMgr.NetWorkDidEnd( net_id )
	if net_id ~= GeneralsEnterMgr.netId then
		return
	end
	if GeneralsEnterMgr.networkQueue[1] then
        local operate = GeneralsEnterMgr.networkQueue[1]
        table.remove(GeneralsEnterMgr.networkQueue,1)
        operate()
    end
end