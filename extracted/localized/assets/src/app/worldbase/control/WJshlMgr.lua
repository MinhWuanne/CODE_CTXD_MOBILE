--军师号令
WJshlMgr = WJshlMgr or {}
WJshlMgr.__name = "WJshlMgr"

function WJshlMgr.Init()
	WJshlMgr.list = {}
end

function WJshlMgr.Start()
	WJshlMgr.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_haoling")
	WJshlMgr.rtview:NotReleaseByParent()

	WJshlMgr.rtview:SetLocalPos(cc.p(0,-180))
	WUIMgr.UITM:AddChild(WJshlMgr.rtview)
	WJshlMgr.rtview:Hide()
end

function WJshlMgr.Over()
	WJshlMgr.FreeList()
end

function WJshlMgr.Free()
	WJshlMgr.FreeList()
end

function WJshlMgr.FreeList()
	if WJshlMgr.rtview then
		WJshlMgr.rtview:LeaveParent()
		WJshlMgr.rtview:UnActive()
		WJshlMgr.rtview = nil
	end
	WJshlMgr.maxTime = 0
	WJshlMgr.sumTime = 0

	for k,model in pairs(WJshlMgr.list) do
		model:ReturnJshl()
	end
	WJshlMgr.list = {}
end

function WJshlMgr.InitJshlList(result)
	if result == nil then return end
	WJshlMgr.maxTime = result.currTimes
	WJshlMgr.sumTime = result.sumTimes
	if result.orderList then
		for k,item in pairs(result.orderList) do
			WJshlMgr.list[item.areaId] = WJshlModel.new(item.areaId,item.type)
			WJshlMgr.list[item.areaId]:BorrowJshl()
			WMiniMgr.AddJshlMark(item.areaId,item.type)
		end
	end
end

function WJshlMgr.PushJshl(data)
	WLog("PushJshl",data)
	assert(data,"pushJshl data = nil")
	if data.state then
		if data.type == "NO_ORDER" then
			WJshlMgr.DelJshlMark(data.areaId)
			WMiniMgr.DelJshlMark(data.areaId)
			WMidMapMgr.DelJshlMark(data.areaId)
		else
			WJshlMgr.AddJshlMark(data.areaId,data.type)
			WMiniMgr.AddJshlMark(data.areaId,data.type)
			WMidMapMgr.AddJshlMark(data.areaId,data.type)
			WJshlMgr.ShowTip(data.areaId,data.name,data.type)
		end
	else
		WJshlMgr.DelJshlMark(data.areaId)
		WMiniMgr.DelJshlMark(data.areaId)
		WMidMapMgr.DelJshlMark(data.areaId)
	end
	WMenuMgr.CheckJSHLTimes()
end

function WJshlMgr.AddJshlMark(areaId,tp)
    WJshlMgr.DelJshlMark(areaId)
    WJshlMgr.list[areaId] = WJshlModel.new(areaId,tp)
    WJshlMgr.list[areaId]:BorrowJshl()
end

function WJshlMgr.DelJshlMark(areaId)
	if WJshlMgr.list[areaId] then
		WJshlMgr.list[areaId]:ReturnJshl()
		WJshlMgr.list[areaId] = nil
	end
end

function WJshlMgr.SendJshl(areaId,tp,func)
    local function Recv(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then
        	if func then func() end
        end
    end
    Network.Send_A_2(WPack("world@castOrder"), {areaId = areaId, type = tp}, Recv)
end

function WJshlMgr.HandJshlLive(borrows,returns)
	for k,cityId in pairs(borrows) do
		local model = WJshlMgr.list[cityId]
		if model then
			model:BorrowJshl()
		end
	end

	for k,cityId in pairs(returns) do
		local model = WJshlMgr.list[cityId]
		if model then
			model:ReturnJshl()
		end
	end
end

--获取军师号令
function WJshlMgr.GetJshlMark(cityid,tp,scale)
    local pic = ""
    local label = nil
    if tp == WTag.JSHL_DEF then
        pic = "junshi_map_icon_jianshou"
    elseif tp == WTag.JSHL_ATK then
        pic = "junshi_map_icon_gongzhan"
    elseif tp == WTag.JSHL_RETREAT then
    	pic = "shijie_map_icon_che"
    	label = display.newText()
     	label:SetAnchorPoint(cc.p(0.5,0.5))
    	label:SetLocalPos(cc.p(0,5))
    	label:SetRenderLayer(6)
    	local attr = label:GetTextData()
    	attr:SetFontTemplate("new_common")
    	attr:SetFontSize(20)
    	attr:SetText(Utils.GetString("world_jnhl_12"))
    	label:SetText(attr)
    elseif tp == WTag.JSHL_CLUMP then
    	pic = "shijie_map_icon_ju"
    	label = display.newText()
     	label:SetAnchorPoint(cc.p(0.5,0.5))
    	label:SetLocalPos(cc.p(0,5))
    	label:SetRenderLayer(6)
    	local attr = label:GetTextData()
    	attr:SetFontTemplate("new_common")
    	attr:SetFontSize(20)
    	attr:SetText(Utils.GetString("world_jnhl_13"))
    	label:SetText(attr)
    end
    local jshlmark = display.newFrame()
    jshlmark:NotReleaseByParent()
    jshlmark:SetFileInfo("Data/Art/UI_new/func_common_other.plist") 
    jshlmark:SetFrame(pic)
    jshlmark:SetLocalPos(cc.p(0,-200))
    jshlmark:SetLocalScale(cc.p(scale,scale))

    if label then 
    	jshlmark:AddChild(label)
    end
    return jshlmark
end

--获取军师号令
function WJshlMgr.GetJshlTimes()
    return table.nums(WJshlMgr.list).."/"..(WJshlMgr.sumTime or 0)
end

--获取地点号令状态
function WJshlMgr.GetTpByAreaId(areaId)
	if not WJshlMgr.list then 
		return nil 
	end
	if WJshlMgr.list[areaId] then
		return WJshlMgr.list[areaId].tp
	end
	return nil
end

--设置地点号令状态
function WJshlMgr.SetTpByAreaId(areaId,tp)
	if WJshlMgr.list[areaId] then
		WJshlMgr.list[areaId].tp = tp
	end
end

--显示军师号令提示
function WJshlMgr.ShowTip(cityid,name,tp)
	if WJshlMgr.rtview == nil then return end
	
	local lbmsg = wolf.UnitUIMgr:GetUINode(WJshlMgr.rtview, "rt")
	local msg0 = tp == nil
	if tp == WTag.JSHL_ATK then
		msg0 = "world_jnhl_6"
	elseif tp == WTag.JSHL_DEF then
		msg0 = "world_jnhl_7"
	elseif tp == WTag.JSHL_RETREAT then
		msg0 = "world_jnhl_9"
	elseif tp == WTag.JSHL_CLUMP then
		msg0 = "world_jnhl_11"
	end
	local msg1 = string.format(Utils.GetString(msg0),WCityMgr.GetCityName(cityid))
	local msg2 = Utils.GenerateHtmlStr({Utils.GetString("world_jnhl_5")..name..":","new_white2",24},{msg1,"new_red2",24})
	local ivbg = wolf.UnitUIMgr:GetUINode(WJshlMgr.rtview, "ivbg")
	
	lbmsg:SetTextStr(msg2) 
	lbmsg:SetAnchorPoint(cc.p(0.5,0.5))
	ivbg:SetAnchorPoint(cc.p(0.5,0.5))
	WJshlMgr.rtview:SetLocalScale(cc.p(0.5,0.5))

	WJshlMgr.rtview:RemoveAllAction()
	WJshlMgr.rtview:Show()

    local a = wolf.DoEaseOut:Create(wolf.DoScaleTo:Create(0.05, 1.2),0.05)
    local b = wolf.DoScaleTo:Create(0.1, 1)
    local c = wolf.DoDelayTime:Create(5)
    local d = wolf.DoCallFunc:Create(callback)
    local e = wolf.DoSequence:Create(a,b,c)
    WJshlMgr.rtview:RunAction(e)
    e:AddEventLua(Evt.Evt_Core_DoAction_Over,function( ... )
    	WJshlMgr.rtview:Hide()
    end)
end