WRydMgr = WRydMgr or {}
WRydMgr.__name = "WRydMgr"--世界软引导

WRydMgr.ID = {}
WRydMgr.ID.GUANZHAN   = 10
WRydMgr.ID.RENWU      = 11

function WRydMgr.Init()
	WRydMgr.handlist = {}
	WRydMgr.tasklist = {}
	WRydMgr.rwjxlist = {}
end

function WRydMgr.Start()
end

function WRydMgr.Over()
	WRydMgr.FreeList()
end

function WRydMgr.Free()
	WRydMgr.FreeList()
end

function WRydMgr.ShowHandRyd(name,ui,msg)
	WRydMgr.CloseHandRyds()
	WRydMgr.CloseRwjxRyds()
	if GuideMgr.IsInGuide() == true then return end
	if PlayerData.player_lv >= UnLockMgr.STIP_LEVEL then return end
	WRydMgr.handlist[name] = WPoolMgr.BorrowRyd(ui)
	WRydMgr.handlist[name]:SetMsg(msg)
end

function WRydMgr.CloseHandRyd(name)
	local rydview = WRydMgr.handlist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	WRydMgr.handlist[name] = nil
end

function WRydMgr.CloseHandRydById(id)
	if id == nil then return end
	local function IsHave(key,id)
		local var = string.split(key, '-')
        if tostring(var[2]) == tostring(id) then
            return true
        end
        return false
	end

	local list = {}
	for k,v in pairs(WRydMgr.handlist) do
		if IsHave(k,id) == true then
			table.insert(list,k)
		end
	end
	for k,v in pairs(list) do
		local rydview = WRydMgr.handlist[v]
		if rydview then
			WPoolMgr.ReturnRyd(rydview)
		end
		WRydMgr.handlist[v] = nil
	end
end

function WRydMgr.CloseHandRyds()
	if WRydMgr.handlist then
		for k,view in pairs(WRydMgr.handlist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	WRydMgr.handlist = {}
end


function WRydMgr.ShowTaskRyd(name,ui,msg,right)
	WRydMgr.CloseTaskRyd(name)
	if GuideMgr.IsInGuide() == true then return end
	WRydMgr.tasklist[name] = WPoolMgr.BorrowRyd(ui,right)
	if WRydMgr.tasklist[name] then
		WRydMgr.tasklist[name]:SetMsg(msg)
	end
end

function WRydMgr.CloseTaskRyd(name)
	local rydview = WRydMgr.tasklist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	WRydMgr.tasklist[name] = nil
end

function WRydMgr.CloseTaskRyds()
	if WRydMgr.tasklist then
		for k,view in pairs(WRydMgr.tasklist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	WRydMgr.tasklist = {}
end

function WRydMgr.ShowRwjxRyd(name,ui,msg,right)
	WRydMgr.CloseHandRyds()
	WRydMgr.CloseRwjxRyd(name)
	if GuideMgr.IsInGuide() == true then return end
	WRydMgr.rwjxlist[name] = WPoolMgr.BorrowRyd(ui,right)
	if WRydMgr.rwjxlist[name] then
		WRydMgr.rwjxlist[name]:SetMsg(msg)
	end
end

function WRydMgr.CloseRwjxRyd(name)
	local rydview = WRydMgr.rwjxlist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	WRydMgr.rwjxlist[name] = nil
end

function WRydMgr.CloseRwjxRyds()
	if WRydMgr.rwjxlist then
		for k,view in pairs(WRydMgr.rwjxlist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	WRydMgr.rwjxlist = {}
end

function WRydMgr.IsHaveRydInWld()
	if WRydMgr.rwjxlist and table.nums(WRydMgr.rwjxlist) > 0 then
		return true
	end
	if WRydMgr.handlist and table.nums(WRydMgr.handlist) > 0 then
		return true
	end
	if WRydMgr.tasklist and table.nums(WRydMgr.tasklist) > 0 then
		return true
	end
	return false
end

function WRydMgr.FreeList()
	WRydMgr.CloseHandRyds()
	WRydMgr.CloseTaskRyds()
	WRydMgr.CloseRwjxRyds()
end







