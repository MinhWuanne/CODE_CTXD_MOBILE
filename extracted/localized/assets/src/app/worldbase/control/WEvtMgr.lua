--世界事件管理
WEvtMgr = WEvtMgr or {}
WEvtMgr.__name = "WEvtMgr"

WEvtMgr.TP = {}
WEvtMgr.TP.TJL  = 10001  --通缉令
WEvtMgr.TP.GYL  = 10002  --官员令
WEvtMgr.TP.LXGC = 10003  --连续攻城
WEvtMgr.TP.SBL  = 10004  --神兵令
WEvtMgr.TP.JL   = 10005  --军令
WEvtMgr.TP.ZYBD = 10006  --资源部队
WEvtMgr.TP.KFYZ = 10007  --跨服远征
WEvtMgr.TP.ZDRW = 10008  --组队任务
WEvtMgr.TP.SJBS = 10009  --世界boss
function WEvtMgr.Init()
	WEvtMgr.isActive = false
end

function WEvtMgr.Start()
	WEvtMgr.etlist  = {}
	WEvtMgr.xsllist = {} --悬赏令列表
	WEvtMgr.isActive = true
end

function WEvtMgr.Over()
	WEvtMgr.isActive = false
	WEvtMgr.FreeEvts()
end

function WEvtMgr.FreeEvts()
	if WEvtMgr.etlist then
		for k,model in pairs(WEvtMgr.etlist) do
			model:Free()
		end
	end
	WEvtMgr.is_init = false
	WEvtMgr.etlist  = {}
	WEvtMgr.xsllist = {}
end

function WEvtMgr.Free()
	WEvtMgr.isActive = false
	WEvtMgr.FreeEvts()
end

function WEvtMgr.GetEvtList()
	return WEvtMgr.etlist 
end

function WEvtMgr.IsTouchInEvt(touchType,touchpos)
    local touchpos = WViewMgr.GetDsnPos(touchpos)
    for var, wevt in pairs(WEvtMgr.etlist) do
        if wevt:IsInEvt(touchpos) then
           wevt:AddEventLua(touchType,touchpos)
           return true
        end
    end
    return false
end
function WEvtMgr.Update(delta)
	if WEvtMgr.isActive == false then return end

	for cityId,model in pairs(WEvtMgr.etlist) do
		model:Update(delta)
	end

	local temp = {}

	--倒计时到了,没有在列表里面删除
	for cityId,model in pairs(WEvtMgr.etlist) do
		if model.init then
			temp[cityId] = model
		end
	end
	WEvtMgr.etlist = temp

end

function WEvtMgr.HandEvtLive(borrows,returns)
	if WEvtMgr.isActive == false then return end
	for k,cityId in pairs(borrows) do
		for k,model in pairs(WEvtMgr.etlist) do
			if model.data.cityid == cityId then
				model:BorrowEvt()
			end
		end
	end

	for k,cityId in pairs(returns) do
		for k,model in pairs(WEvtMgr.etlist) do
			if model.data.cityid == cityId then
				model:ReturnEvt()
			end
		end
	end
end

function WEvtMgr.InitEventList(arealist)
	WEvtMgr.FreeEvts()
	local unlock = UnLockMgr.GetUnLockState(UnLock.CCSJ)
	WEvtMgr.is_init = true
	if unlock then
		for k,v in pairs(arealist) do
			local events = v.areaEvents
			if #events > 0 then
				for k,evt in pairs(events) do
					evt.areaId = v.areaId
					WEvtMgr.etlist[evt.id] = WEvtModel.new(evt,WEvtMgr.ShowReward)	
					WEvtMgr.etlist[evt.id]:SetVisible(unlock)
					WEvtMgr.etlist[evt.id]:BorrowEvt()
					WEvtMgr.UpdateXSL(evt,WTag.XSL_ADD)
				end
			end
		end
		if WEvtMgr.templist then
			for k,v in pairs(WEvtMgr.templist) do
				WEvtMgr.etlist[k] = v
			end
		end
		WEvtMgr.templist = nil
	end
end

function WEvtMgr.UnlockPush()
	local unlock = UnLockMgr.GetUnLockState(UnLock.CCSJ)
	if unlock and WEvtMgr.etlist then
		for k,model in pairs(WEvtMgr.etlist) do
			model:SetVisible(true)
		end
	end
end

--事件显示的条件:
--1.倒计时 2.数量 3.visible:当前玩家是否领取,领取过就不显示
function WEvtMgr.PushEvents(event)
	WEvtMgr.Remove(event.id)
	WEvtMgr.UpdateXSL(event,WTag.XSL_DEL)
	WMidMapMgr.UpdateCityEvt(event,WTag.XSL_DEL)
	if event.num == 0 or event.leftMillis == 0 or event.visible == false then
		if event.type == WTag.XSRW_EVT then
			WMiniMgr.RemoveXsrwMarks()
		end
		return
	end
	if not WEvtMgr.is_init then
		WEvtMgr.templist = WEvtMgr.templist or {}
		WEvtMgr.templist[event.id] = WEvtModel.new(event,WEvtMgr.ShowReward)
		WEvtMgr.templist[event.id]:SetVisible(UnLockMgr.GetUnLockState(UnLock.CCSJ))
		WEvtMgr.templist[event.id]:BorrowEvt()
		return
	end
	WEvtMgr.etlist[event.id] = WEvtModel.new(event,WEvtMgr.ShowReward)
	WEvtMgr.etlist[event.id]:SetVisible(UnLockMgr.GetUnLockState(UnLock.CCSJ))
	WEvtMgr.etlist[event.id]:BorrowEvt()
	WEvtMgr.UpdateXSL(event,WTag.XSL_ADD)
	WMidMapMgr.UpdateCityEvt(event,WTag.XSL_ADD)
end

function WEvtMgr.ShowReward(rwddata,wevent)
	PageMgr.OpenView("src.app.worldbase.view.WEvtRwdView", Common.Pack({rwddata,wevent,function() 
		PageMgr.CloseView()
		wevent:Free()
	end}))
end

function WEvtMgr.Remove(eventId)
	if WEvtMgr.etlist[eventId] then
		WEvtMgr.etlist[eventId]:Free()
		WEvtMgr.etlist[eventId] = nil
	end
end

function WEvtMgr.UpdateXSL(event,handle)
	if event.type == 3 or event.type == WTag.CFT_PHA_EVT or event.type == WTag.CFT_TOK_EVT or event.type == WTag.CFT_BUF_EVT then 
		WEvtMgr.xsllist[event.id] = false
		WMiniMgr.UpdateXsrwMark(event.id,event.areaId,handle)
	end
end

function WEvtMgr.RemoveXSLs()
	if WEvtMgr.xsllist then
		for k,v in pairs(WEvtMgr.xsllist) do
			if v then
				WEvtMgr.Remove(v)
			end
		end
	end
	WEvtMgr.xsllist = {}
end


function WEvtMgr.SetVisible(state)
	if WEvtMgr.etlist then
		for k,model in pairs(WEvtMgr.etlist) do
			model:SetVisible(state)
		end
	end
end

function WEvtMgr.LoadRes()
	print("WEvtMgr.LoadRes")
	for k,model in pairs(WEvtMgr.etlist) do
		model:LoadRes()
	end
end

function WEvtMgr.FreeRes()
	for k,model in pairs(WEvtMgr.etlist) do
		model:FreeRes()
	end
end

-- function WEvtMgr.Test1()
-- 	local data = {
-- 		visible = true,
-- 		pic = "diamond",
-- 		leftMillis = 899993,
-- 		id = 64,
-- 		type = 6,
-- 		itemType = 1,
-- 		areaId = 313,
-- 		num = 300,
-- 	}
-- 	WEvtMgr.PushEvents(data)
-- end

