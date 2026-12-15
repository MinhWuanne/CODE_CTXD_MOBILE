--游戏第一对象PScene
--管理好自己的MGR->>MGR
PScene = class("PScene")

--初始化
--name:目标场景
--args:传给MainMgr的参数
function PScene:ctor(name,args)
	--名称
	self.name  = name
	--参数
	self.args  = args
	--Mgrs
	self.stack = {}
	--当前Mgr
	self.cmgr  = nil
end

--push mgr
function PScene:PushMgr(pmgr)
	if self.cmgr ~= nil then
		self:StartActive(self.cmgr,false)
	end
	table.insert(self.stack,pmgr)
	self.cmgr = pmgr
end

--pop mgr free:是否恢复页面调用FreeMM
function PScene:PopMgr(cb,free)
	local pmgr = nil
	print("pg:popmgr len-:"..(#self.stack))
	if #self.stack > 0 then
		pmgr = self.stack[#self.stack]
		print("pg:popmgr:"..tostring(pmgr:IsMainMgr()))
		if pmgr:IsMainMgr() == false then
			print("pg:popmgr Over"..pmgr.name)
			pmgr:Over()
			table.remove(self.stack)
		end
	end
	
	if #self.stack > 0 then
		self.cmgr = self.stack[#self.stack] 
		self:StartActive(self.cmgr,true,free)
		if self.cmgr.active ~= PCore.ACTIVE.OVER or free == false then
			UITitle.ShowTitle(self.cmgr.name, self.cmgr.mode)
		end
	else
		self.cmgr = nil
	end
end

--活动状态
function PScene:StartActive(mgr,isback,free)
	local active = mgr.active
	--返回处理
	if isback then
		if active == PCore.ACTIVE.OVER then
			if not mgr:IsMainMgr() then
				if free == nil then 
					free = true 
				end
				if free == true then
					PResc.FreeMemory(function()
						mgr:Start()
					end,"",false)
				else
					mgr:Start()
				end
			end
		end
		if active == PCore.ACTIVE.HIDE then
			if (mgr:IsMainMgr() == true and mgr:IsOverLife() == true) or mgr:IsPagePaused() == true then
				self:OpenSelfMgr()
			else
				mgr:IntentWithFreeMm()
				mgr:Show()
			end
		end
	--离开处理
	else
		if active == PCore.ACTIVE.OVER then
			if not mgr:IsMainMgr() then
				mgr:Over(PCore.CLOSE_AUTO)
			end
		end
		if active == PCore.ACTIVE.HIDE then
			mgr:Hide(PCore.CLOSE_AUTO)
		end
	end
end

--获取当前mgr
function PScene:GetCurMgr()
	return self.cmgr
end

--加载场景
function PScene:LoadScene(callback1,callback2)
	AppSystem.LoadScene(self.name, callback1, function()
		if callback2 then callback2() end
		PCore.OnSceneLoadedEvt()
	end)
end

--打开主Mgr
function PScene:OpenMainMgr(name)
	self.mmgr = PMgr.new(name,self.args,true)
	self.cmgr  = self.mmgr
	if #self.stack == 0 then
		self:PushMgr(self.mmgr)
	else
		self.stack[1] = self.mmgr
	end
end

--关闭主Mgr
function PScene:CloseMainMgr()
	print("close mmgr:"..tostring(self.mmgr))
	local result = false
	if self.mmgr ~= nil then
		self.mmgr:Over()
		self.mmgr = nil
		result = true
	end
	return result
end

--获取MainMgr
function PScene:GetMainMgr()
	if #self.stack > 0 and self.stack[1] then
		return self.stack[1]
	end
	return nil
end

--获取MainMgr的名字
function PScene:GetMainMgrName()
	if #self.stack > 0 and self.stack[1] then
		return self.stack[1].name
	end
	return nil
end

--关闭栈中所有的Mgr
function PScene:CloseMgrs()
	if self.stack and #self.stack > 0 then
		for idx=#self.stack, 1, -1 do 
	        self.stack[idx]:CloseViews()
	        self.stack[idx]:Over()
	    end
	    self.stack = {}
	end
end

--关闭栈中非Main Mgrs
function PScene:CloseMgrsExcludeMain() 
	if self.stack then
		for idx=#self.stack, 1, -1 do 
	        self.stack[idx]:CloseViews()
	        if self.stack[idx]:IsMainMgr() == false then
				self.stack[idx]:Over()
				self.stack[idx] = nil
			else
				self.cmgr = self.stack[idx] 
	        end
	    end
	end
end

--清理当前场景栈内容
function PScene:ClearStackExcludeMain()
	if self.stack then
		for idx=#self.stack, 1, -1 do 
	        if self.stack[idx]:IsMainMgr() == true then
	        	self.cmgr = self.stack[idx] 
	        else
	        	self.stack[idx] = nil
	        end
	    end
	end
end

--删除栈中的Mgr(不调用下个Mgr的Start)
function PScene:CloseStackMgr(name)
    for idx=#self.stack, 1, -1 do 
        local mgr = self.stack[idx]
        if mgr.name == name then
            mgr:Over()
            table.remove(self.stack,idx)
            if #self.stack > 0 then
				self.cmgr = self.stack[#self.stack] 
			end
            return 
        end
    end
    print("pg:没有找到指定Mgr"..name)
end

--关闭当前栈中的Mgr中所有的view
function PScene:CloseMgrViews(mgrname)
    for idx=#self.stack, 1, -1 do 
        local mgr = self.stack[idx]
        if mgr.name == mgrname then
            mgr:CloseViews()
            return
        end
    end
    print("pg:没有找到指定Mgr"..mgrname)
end

--返回到指定的Mgr
function PScene:BackToMgr(name,args)
    if not PCore.curScene then return end
    local mgrlist = PCore.curScene.stack
    for idx=#mgrlist, 1, -1 do 
        local mgr = mgrlist[idx]
        self.cmgr = mgr
        if mgr.name == name then
        	if not mgr.ismain then
       			mgr:Start(args)
       		else
       			mgr:Intent() 
       			mgr:Show()
       		end
       		return
        else
        	mgr:Over()
            table.remove(self.stack,idx)
        end
    end
end

--释放
function PScene:Free()
	if self.stack and #self.stack > 0 then
		for idx=#self.stack, 1, -1 do 
	        local mgr = self.stack[idx]
	        mgr:Over(PCore.CLOSE_AUTO)
	    end
	    self.stack = nil
	end
	self.args  = nil
	self.name  = nil
	self.cmgr  = nil
	self.mmgr  = nil
end

--设置场景模式
function PScene:SetWorldMode()
	if self.name == "WorldScene" then
		WorldMgr.SetMode(WorldMgr.WLD,WorldMgr.rect)
		return 
	end
	if self.name == "WarScene" then
		WorldMgr.SetMode(WorldMgr.warid,WorldMgr.rect)
		return 
	end
	if self.name == "CapitalScene" then
		MainUI.SetWarUIVisible(false)
		MainUI.SetWLdUIVisible(true)
		return 
	end
end

function PScene:OpenSelfMgr()
	PCore.OpenMainMgr(string.gsub(self.name, "Scene", "Mgr"))
end

function PScene:OnlyMainMgr()
	if table.nums(self.stack) == 1 then
		if self.stack[1].ismain == true then
			print("pg:OnlyMainMgr true")
			return true
		end
	end
	print("pg:OnlyMainMgr false")
	return false
end