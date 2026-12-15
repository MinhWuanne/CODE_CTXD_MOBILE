--搜索引导
local GuideSearch = class("GuideSearch")

function GuideSearch:ctor()
	self.guidecfg = require "src.app.guide.GuideCfg"
	self.tasklist = {}
	for key,item in pairs(self.guidecfg.list) do
		local GuideTask = require "src.app.guide.GuideTask"
		self.tasklist[key] = GuideTask.new(key,item,self.guidecfg.fmto)
	end
end

--搜索目标
--key  : module的序列
--pname：页面名称
function GuideSearch:Search(pid,pname)
	if pid == -1 then return false,nil end
	local ism,mid,idx = self:Chg2ModlIdx(pid)
	local task = self.tasklist[mid]
	if not task.over then
		local guide = task:GetCurTask()
		if guide then
			GLog("guide.page == pname",guide.page,pname,task:GetCurIdx())
			if guide.page and pname and string.find(guide.page,pname) then
				return true,guide
			end
		end
	else
		GLog("cur guide has completed-"..mid.."-"..task.idx)
	end
	return false,nil
end

--获取当前任务
function GuideSearch:GetCurTask(pid)
	if pid == -1 then return nil end
	local ism,mid,idx = self:Chg2ModlIdx(pid)
	local task = self.tasklist[mid]
	if not task.over then
		return task
	end
	return nil
end

--获取当前引导
function GuideSearch:GetCurGuide(pid)
	if pid == -1 then return nil end
	local ism,mid,idx = self:Chg2ModlIdx(pid)
	local task = self.tasklist[mid]
	if not task.over then
		local guide = task:GetCurTask()
		return guide
	end
	return nil
end

--搜索当前任务下的页面列表
function GuideSearch:GetPageList(pid)
	local pagelist = {}
	local isrecord = false
	local ism,mid,idx = self:Chg2ModlIdx(pid)
	local itemlist = self.guidecfg.list[mid].item 
	for index=idx,1,-1 do
		local item = itemlist[index]
		if item then
			if item.tid == pid then
				isrecord = true
			end
			if item.tid > -1 and item.tid < pid and isrecord then
				return pagelist
			end
			pagelist[item.resc.page] = true
		end
	end
	return pagelist
end

--更新当前的Task
function GuideSearch:UpdateCurTask(pid)
	local ism,mid,idx = self:Chg2ModlIdx(pid)
	self.tasklist[mid]:SortItems()
end

--根据进度分成模块和步骤进度
function GuideSearch:Chg2ModlIdx(pid)
	if tonumber(pid) == -1 then
		return true,pid,1
	else
		local len = string.len(tostring(pid))
		local mid = tonumber(string.sub(tostring(pid),1,len-2))
		local task = self.tasklist[mid]
		return false,mid,task:ChgId2Indx(pid)
	end
end

--创建战斗引导
function GuideSearch:CreateBtlGuide(guideId,callback)
    return (require "src.app.guide.GuideItem").new(self.guidecfg.btl[guideId],nil,callback)
end

return GuideSearch.new()