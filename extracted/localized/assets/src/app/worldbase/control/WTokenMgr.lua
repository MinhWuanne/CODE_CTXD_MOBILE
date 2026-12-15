--军令系统
WTokenMgr = WTokenMgr or {}
WTokenMgr.__name = "WTokenMgr"

function WTokenMgr.Init()
	WTokenMgr.tokenlist = {}        --结构类型:[type][cityid](所有军令集合)
	WTokenMgr.tokendata = {}        --军令数据列表
	WTokenMgr.tokencfg  = Config.GetData("token")
end

function WTokenMgr.Start() 
end

function WTokenMgr.Free()
	WTokenMgr.FreeTokenList()
end

function WTokenMgr.Over()
	WTokenMgr.FreeTokenList()
end

function WTokenMgr.GetTokenById(id)
	for k,v in pairs(WTokenMgr.tokencfg) do
		if tonumber(v.id) == tonumber(id) then
			return v
		end
	end
	print("error:token id not exist.id="..id)
end

function WTokenMgr.InitTokenList(toknlist)
	-- WLog("WTokenMgr.InitTokenList",toknlist)
	if PlayerData.player_lv < 11 then return end
	WTokenMgr.FreeTokenList()
	toknlist = WTokenMgr.CheckList(toknlist)
	WTokenMgr.InitTokenData(toknlist)
	WTipMgr.InitTokenList(toknlist)
	for k,data in pairs(toknlist) do
		if WTokenFunc[1][data.type] then
			WTokenMgr.AddUIToken(data)
		end
	end
	WTokenMgr.CheckJLBtn()
end

--删除所有令牌
function WTokenMgr.FreeTokenList()
	for tp,tokens in pairs(WTokenMgr.tokenlist) do
		for k,wtoken in pairs(tokens) do
			wtoken:Free()
		end
	end

	if WTokenMgr.jlbtn then
		MainUI.RemoveWorldEvents(WEvtMgr.TP.JL)
		WTokenMgr.jlbtn:Terminal()
		WTokenMgr.jlbtn = nil
	end

	WTokenMgr.CloseTokenConfirm()
	WTokenMgr.CloseTokenMenu2()
	WTokenMgr.CloseTokenMenu1()
	
	WTokenMgr.tokenlist  = {}
	WTokenMgr.tokendata  = {}
end

function WTokenMgr.Update(delta)
	for tp,tokens in pairs(WTokenMgr.tokenlist) do
		for k,wtoken in pairs(tokens) do
			wtoken:Udpate(delta)
		end
	end
end

--初始军令
function WTokenMgr.InitTokenData(toknlist)
	if toknlist then
		for k,v in pairs(toknlist) do
			WTokenMgr.tokendata[v.type.."-"..v.areaId] = v
		end
	end
end

--添加军令
function WTokenMgr.AddTokenData(data)
	if data then
		WTokenMgr.tokendata[data.type.."-"..data.areaId] = data
	end
end

--删除军令
function WTokenMgr.DelTokenData(data)
	if data then
		WTokenMgr.tokendata[data.type.."-"..data.areaId] = nil
	end
end

--排除倒计结束的数据
function WTokenMgr.CheckList(toknlist)
	local list = {}
	for k,data in pairs(toknlist) do
		if data.leftMilsec > 0 then
			table.insert(list,data)
		end
	end
	return list
end

--使用军令
function WTokenMgr.UseTokenFresh(data)
	WTokenMgr.DelUIToken(data.type,data.areaId)
	WTokenMgr.DelTokenData(data)
	WTokenMgr.CloseTokenMenu1()
	WTokenMgr.CheckJLBtn()
end

--推送军令
function WTokenMgr.PushToken(data)
	--WLog("WTokenMgr.PushToken",data)
	if PlayerData.player_lv < 11 then return end
	if data and WTokenFunc[1][data.type] then 
		if data.leftMilsec == 0 then
			WTokenMgr.DelUIToken(data.type,data.areaId)
			WTokenMgr.DelTokenData(data)
		else
			WTokenMgr.AddTokenData(data)
			WTokenMgr.AddUIToken(data)
		end
		WTokenMgr.CheckJLBtn()
	end
end

function WTokenMgr.AddUIToken(data)
	local tp,id = data.type,data.areaId
	if not WTokenMgr.tokenlist[tp] then
		WTokenMgr.tokenlist[tp] = {}
	end
	if not WTokenMgr.tokenlist[tp][id] then
		WTokenMgr.tokenlist[tp][id] = WTokenModel.new(data)
	end
	
	WTokenMgr.tokenlist[tp][id]:BorrowToken()
end

function WTokenMgr.DelUIToken(tp,cid)
	if WTokenMgr.tokenlist[tp] then 
		local token = WTokenMgr.tokenlist[tp][cid]
		if token then 
			token:Free()
			WTokenMgr.tokenlist[tp][cid] = nil
		end
	end
end

function WTokenMgr.HandTokenLive(borrows,returns)
	for k,cityId in pairs(borrows) do
		local model = WTokenMgr.tokenlist[cityId]
		if model then
			model:BorrowToken()
		end
	end

	for k,cityId in pairs(returns) do
		local model = WTokenMgr.tokenlist[cityId]
		if model then
			model:ReturnToken()
		end
	end
end

--删除时所有神兵令
function WTokenMgr.RemoveAllSBL()
	if WTokenMgr.tokenlist then
		local list = {}
		for tp,tokens in pairs(WTokenMgr.tokenlist) do
			for k,wtoken in pairs(tokens) do
				if wtoken:IsType(WTag.TOKEN_SBL) then
					wtoken:Free()
					table.insert(list,{wtoken.data.type,wtoken.data.cityid})
				end
			end
		end
		for k,value in pairs(list) do
			WTokenMgr.tokenlist[value[1]][value[2]] = nil
		end
	end
end

--国家任务变化
function WTokenMgr.UpdateNationTask(nationtask)
	if nationtask and nationtask.taskId then
		local data = nationtask["taskData"..nationtask.taskId]
	    if data.taskState == 3 or data.taskState == 0 then
	        WTokenMgr.FreeTokenList()
	        WTipMgr.FreeList()
	    end
	end
end

function WTokenMgr.GetCntDownTime(tp,id)
	if WTokenMgr.tokenlist[tp] then
		local wtkn = WTokenMgr.tokenlist[tp][id]
		if wtkn then
			return wtkn:GetCntDownTime()
		end
	end
	return 0
end

--显示CD军令列表
function WTokenMgr.ShowTokenMenu1(pos)
	local num = table.nums(WTokenMgr.tokendata)
	if num == 0 then return end

	WTokenMgr.tkmenu1 = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_token_menu.layout", true)
	WTokenMgr.tkpglist = {}

	wolf.UnitUIMgr:GetUINode(WTokenMgr.tkmenu1, "bg/bgbtn"):Hide()

	local rt  = wolf.UnitUIMgr:GetUINode(WTokenMgr.tkmenu1, "rootview")
	local ct  = num > 3 and 3 or num
	local tp  = wolf.UnitUIMgr:CreateUITemplate("world_token_box_"..ct)
	wolf.UnitUIMgr:GetUINode(tp, "bg1"):Show() 
	wolf.UnitUIMgr:GetUINode(tp, "bg2"):Hide() 
	local box = wolf.UnitUIMgr:GetUINode(tp, "box") 
	box:SetItemNum(num)
	
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		local item = evt:GetData_object()
		local ui   = item:GetUIControl()
		local idx  = item:GetIndex() + 1
		local keys = table.keys(WTokenMgr.tokendata)
		local data = WTokenMgr.tokendata[keys[idx]]

		local btn  = wolf.UnitUIMgr:GetUINode(ui, "rt/btn")
		btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
			WTokenMgr.CloseTokenMenu1()
			WViewMgr.MoveTo(WRoadMgr.GetCityPos(data.areaId),false)
		end)
		wolf.UnitUIMgr:GetUINode(ui, "rt/btn/num"):Hide()
		local name = wolf.UnitUIMgr:GetUINode(ui, "rt/btn/name")
		name:SetTextStr(Utils.GetString("world_token_"..data.type))

		local icon = wolf.UnitUIMgr:GetUINode(ui, "rt/btn/clip/icon")
		UIicon.SetIcon(icon, 18, data.pic)

		if WTokenFunc[2][data.type] == true then
			data.leftMilsec = WTipMgr.GetCntDownTime(data.type,data.areaId)
		else
			data.leftMilsec = WTokenMgr.GetCntDownTime(data.type,data.areaId)
		end
		--复活令不显示倒计时
		local pg = wolf.UnitUIMgr:GetUINode(ui, "rt/btn/pg")
		if pg then
			if data.type ~= WTag.TOKEN_FHL then
				pg:Show()
		        pg:SetProgressTime(data.leftMilsec / 1000)
		        pg:SetMaxNum(data.leftMilsec)
		        pg:SetCurNum(data.leftMilsec, true)
		        pg:SetCurNum(0, false)
		        table.insert(WTokenMgr.tkpglist,pg)
		        pg:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, WTokenMgr.CloseTokenMenu1)
		    else
		    	pg:Hide()
	        end
    	end
    end)
    box:RefreshItem()
   	
   	local ofs = ct == 3 and 50 or 70 
    tp:SetLocalPos(cc.p(-(ct*100+10)/2+ofs,-140))
    rt:AddChild(tp)
    rt:SetLocalPos(pos)

    tp:Hide()
	tp:PlayShow()
end

--关闭CD军令列表
function WTokenMgr.CloseTokenMenu1()
	if WTokenMgr.tkpglist then
		for k,pg in pairs(WTokenMgr.tkpglist) do
			pg:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
		end
		WTokenMgr.tkpglist = {}
	end

	if WTokenMgr.tkmenu1 then
		wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/world_token_menu.layout")
		WTokenMgr.tkmenu1 = nil
	end
end

--显示CD军令入口
function WTokenMgr.CheckJLBtn()
	if table.nums(WTokenMgr.tokendata) == 0 then
		print("tokendata num = 0") 
		WTokenMgr.CloseTokenMenu1()
		MainUI.RemoveWorldEvents(WEvtMgr.TP.JL)
		return 
	end
	if MainUI.GetWorldEventNode(WEvtMgr.TP.JL) then 
		print("jlb btn has show = 0") 
		return 
	end
	WTokenMgr.jlbtn = WTokenView.new()
	WTokenMgr.jlbtn:UpdateName(Utils.GetString("world_title_junling"),"jianghun")
	WTokenMgr.jlbtn:UpdateTime("")
	local view = WTokenMgr.jlbtn:GetRtView()
	MainUI.AddWorldEvents(WEvtMgr.TP.JL,view)
	WTokenMgr.jlbtn.btnClick:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
		WTokenMgr.ShowTokenMenu1(WTokenMgr.jlbtn:GetWorldPos())
    end)
end

--显示user军令列表
function WTokenMgr.ShowTokenMenu2(areaId)
	if nil == WTokenMgr.tokendata then 
		return 
    end
    if 0 == table.nums(WTokenMgr.tokendata) then 
    	return 
	end
    
    local list = {}
	for k,token in pairs(WTokenMgr.tokendata) do
		if token.areaId == areaId then
			table.insert(list,token)
		end
	end

	local num = table.nums(list)
	if num == 0 then return end

	WTokenMgr.pglist2 = {}

	local ct  = num > 3 and 3 or num
	WTokenMgr.tkmenu2  = wolf.UnitUIMgr:CreateUITemplate("world_token_box_"..ct)
	WTokenMgr.tkmenu2:NotReleaseByParent()

	wolf.UnitUIMgr:GetUINode(WTokenMgr.tkmenu2, "bg1"):Hide() 
	wolf.UnitUIMgr:GetUINode(WTokenMgr.tkmenu2, "bg2"):Hide() 
	local box = wolf.UnitUIMgr:GetUINode(WTokenMgr.tkmenu2, "box") 
	box:SetItemNum(num)
	box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		local item = evt:GetData_object()
		local ui   = item:GetUIControl()
		local idx  = item:GetIndex() + 1
		local keys = table.keys(list)
		local data = list[keys[idx]]

		local btn  = wolf.UnitUIMgr:GetUINode(ui, "rt/btn")
		btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
			if data.type == WTag.TOKEN_SBL or data.type == WTag.TOKEN_GYL then
				local name = WCityMgr.GetCityName(data.areaId)
				WSendMgr.Start(data.type,data.areaId,name) 
			end
		end)

		wolf.UnitUIMgr:GetUINode(ui, "rt/btn/num"):Hide()
		local name = wolf.UnitUIMgr:GetUINode(ui, "rt/btn/name")
		name:SetTextStr(Utils.GetString("world_token_"..data.type))

		local icon = wolf.UnitUIMgr:GetUINode(ui, "rt/btn/clip/icon")
		UIicon.SetIcon(icon, 18, data.pic)

		if WTokenFunc[2][data.type] == true then
			data.leftMilsec = WTipMgr.GetCntDownTime(data.type,data.areaId)
		else
			data.leftMilsec = WTokenMgr.GetCntDownTime(data.type,data.areaId)
		end

		--复活令不显示倒计时
		local pg = wolf.UnitUIMgr:GetUINode(ui, "rt/btn/pg")
		if pg then
			if data.type ~= WTag.TOKEN_FHL then
				pg:Show()
		        pg:SetProgressTime(data.leftMilsec / 1000)
		        pg:SetMaxNum(data.leftMilsec)
		        pg:SetCurNum(data.leftMilsec, true)
		        pg:SetCurNum(0, false)
		        table.insert(WTokenMgr.pglist2,pg)
		        pg:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function()
		        	WTokenMgr.CloseTokenMenu2()
		        	WTokenMgr.ShowTokenMenu2(areaId)
		        end)
		    else
		    	pg:Hide()
	        end
    	end
    end)
    box:RefreshItem()
    WTokenMgr.tkmenu2:SetLocalPos(cc.p(0,200))
    WUIMgr.UILB1:AddChild(WTokenMgr.tkmenu2)
end

--关闭CD军令列表
function WTokenMgr.CloseTokenMenu2()
	if WTokenMgr.pglist2 then
		for k,pg in pairs(WTokenMgr.pglist2) do
			pg:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
		end
		WTokenMgr.pglist2 = {}
	end

	if WTokenMgr.tkmenu2 then
		WTokenMgr.tkmenu2:UnActive()
		WTokenMgr.tkmenu2 = nil
	end
end

--显示军令确认页面
function WTokenMgr.ShowTokenConfirm(tp)
	local cityid    = BattleMgr.GetCityBattleAreaId()
	WTokenMgr.cfmui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_token_confirm.layout", true)
    wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/token/ivbg"):UseShader(ShaderType.to_color, true, "60,28,101,1") 
    wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/btnclose"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,WTokenMgr.CloseTokenConfirm)

    wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/btnok/btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
        WMenuMgr.UseToken(tp,cityid,WTokenMgr.CloseTokenConfirm)
    end)

    local data = WTokenMgr.GetTokenById(tp)
    local name = WCityMgr.GetCityName(cityid)
    local msg = Utils.GenerateHtmlStr(
        {Utils.GetString("world_info_qdsy1"), "new_common_24", 25},
        {name, "new_talk", 25},
        {Utils.GetString("world_info_qdsy2"), "new_common_24", 25},
        {data.name.."?", "new_common_24", 25}
    )
    wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/lbdetail"):SetTextStr(msg) 
    wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/token/lbname"):SetTextStr(data.name) 
    wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/token/lbdesc"):SetTextStr(data.intro)

    local ivtk = wolf.UnitUIMgr:GetUINode(WTokenMgr.cfmui, "rootview/token/ivtoken")
    ivtk:SetImageInfo(data.pic) 
    ivtk:SetLocalPos(cc.p(45+15,155+15))
    ivtk:SetLocalScale(cc.p(1.2,1.2))
end

--关闭军令确认页面
function WTokenMgr.CloseTokenConfirm()
   if WTokenMgr.cfmui then
		wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/world_token_confirm.layout")
		WTokenMgr.cfmui = nil
	end
end

function WTokenMgr.CloseTokenConfirm()
   if WTokenMgr.cfmui then
		wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/world_token_confirm.layout")
		WTokenMgr.cfmui = nil
	end
end