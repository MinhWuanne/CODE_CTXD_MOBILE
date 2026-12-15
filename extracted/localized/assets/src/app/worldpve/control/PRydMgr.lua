PRydMgr = PRydMgr or {}
PRydMgr.__name = "PRydMgr"

PRydMgr.ID = {}
PRydMgr.ID.GUANZHAN   = 10
PRydMgr.ID.RENWU      = 11

PRydMgr.FeatLvRyd1     = 5
PRydMgr.FeatLvRyd2     = 10

PRydMgr.MisnLvRyd1     = 8
PRydMgr.MisnLvRyd2     = 9
PRydMgr.MisnLvRyd3     = 10
PRydMgr.MisnLvRyd4     = 11

function PRydMgr.Init()
	PRydMgr.handlist = {}
	PRydMgr.tasklist = {}
	PRydMgr.rwjxlist = {}
	PRydMgr.featlist = {}
end

function PRydMgr.Start()
end

function PRydMgr.Over()
	PRydMgr.FreeList()
end

function PRydMgr.Free()
	PRydMgr.FreeList()
end

function PRydMgr.ShowHandRyd(name,ui,msg)
	PRydMgr.CloseHandRyds()
	PRydMgr.CloseRwjxRyds()
	if GuideMgr.IsInGuide() == true then return end
	PRydMgr.handlist[name] = WPoolMgr.BorrowRyd(ui)
	PRydMgr.handlist[name]:SetMsg(msg)
end

function PRydMgr.CloseHandRyd(name)
	local rydview = PRydMgr.handlist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	PRydMgr.handlist[name] = nil
end

function PRydMgr.CloseHandRydById(id)
	if id == nil then return end
	local function IsHave(key,id)
		local var = string.split(key, '-')
        if tostring(var[2]) == tostring(id) then
            return true
        end
        return false
	end

	local list = {}
	for k,v in pairs(PRydMgr.handlist) do
		if IsHave(k,id) == true then
			table.insert(list,k)
		end
	end
	for k,v in pairs(list) do
		local rydview = PRydMgr.handlist[v]
		if rydview then
			WPoolMgr.ReturnRyd(rydview)
		end
		PRydMgr.handlist[v] = nil
	end
end

function PRydMgr.CloseHandRyds()
	if PRydMgr.handlist then
		for k,view in pairs(PRydMgr.handlist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	PRydMgr.handlist = {}
end


function PRydMgr.ShowTaskRyd(name,ui,msg,right)
	PRydMgr.CloseHandRyds()
	PRydMgr.CloseTaskRyd(name)
	if GuideMgr.IsInGuide() == true then return end
	PRydMgr.tasklist[name] = WPoolMgr.BorrowRyd(ui,right)
	if PRydMgr.tasklist[name] then
		PRydMgr.tasklist[name]:SetMsg(msg)
	end
end

function PRydMgr.CloseTaskRyd(name)
	local rydview = PRydMgr.tasklist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	PRydMgr.tasklist[name] = nil
end

function PRydMgr.CloseTaskRyds()
	if PRydMgr.tasklist then
		for k,view in pairs(PRydMgr.tasklist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	PRydMgr.tasklist = {}
end

function PRydMgr.ShowRwjxRyd(name,ui,msg,right)
	PRydMgr.CloseHandRyds()
	PRydMgr.CloseRwjxRyd(name)
	if GuideMgr.IsInGuide() == true then return end
	PRydMgr.rwjxlist[name] = WPoolMgr.BorrowRyd(ui,right)
	if PRydMgr.rwjxlist[name] then
		PRydMgr.rwjxlist[name]:SetMsg(msg)
	end
end

function PRydMgr.CloseRwjxRyd(name)
	local rydview = PRydMgr.rwjxlist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	PRydMgr.rwjxlist[name] = nil
end

function PRydMgr.CloseRwjxRyds()
	if PRydMgr.rwjxlist then
		for k,view in pairs(PRydMgr.rwjxlist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	PRydMgr.rwjxlist = {}
end

function PRydMgr.ShowFeatRyd(name,ui,msg,right)
	PRydMgr.CloseHandRyds()
	PRydMgr.CloseFeatRyd(name)
	if GuideMgr.IsInGuide() == true then return end
	PRydMgr.featlist[name] = WPoolMgr.BorrowRyd(ui,right)
	if PRydMgr.featlist[name] then
		PRydMgr.featlist[name]:SetMsg(msg)
	end
end

function PRydMgr.CloseFeatRyd(name)
	local rydview = PRydMgr.featlist[name]
	if rydview then
		WPoolMgr.ReturnRyd(rydview)
	end
	PRydMgr.featlist[name] = nil
end

function PRydMgr.CloseFeatRyds()
	if PRydMgr.featlist then
		for k,view in pairs(PRydMgr.featlist) do
			WPoolMgr.ReturnRyd(view)
		end
	end
	PRydMgr.featlist = {}
end

function PRydMgr.IsHaveRydInWld()
	if PRydMgr.rwjxlist and table.nums(PRydMgr.rwjxlist) > 0 then
		return true
	end
	if PRydMgr.handlist and table.nums(PRydMgr.handlist) > 0 then
		return true
	end
	if PRydMgr.tasklist and table.nums(PRydMgr.tasklist) > 0 then
		return true
	end
	if PRydMgr.featlist and table.nums(PRydMgr.featlist) > 0 then
		return true
	end
	return false
end

function PRydMgr.FreeList()
	PRydMgr.CloseHandRyds()
	PRydMgr.CloseTaskRyds()
	PRydMgr.CloseRwjxRyds()
	PRydMgr.CloseFeatRyds()
end







