local TechnologyCtrl = class("TechnologyCtrl")

function TechnologyCtrl:ctor()
	self.tech_point = 0
	self.active_cnt = 0
	self.techs_list = {}
end

function TechnologyCtrl:Start()
    local function Response()
        self:ResponseTechnologyData()
    end
    DoEvent.AddListenEvent(Evt.Evt_Technology_List, Response)
end

function TechnologyCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Technology_List)
end

function TechnologyCtrl:ResponseTechnologyData()
	if 0 == #self.techs_list then
	    self:GetTechnologyData(function()
	    	DoEvent.ResponseEvent(Evt.Evt_Technology_List, #self.techs_list)
	    end)
	else
		DoEvent.ResponseEvent(Evt.Evt_Technology_List, #self.techs_list)
	end
end

function TechnologyCtrl:GetTechnologyData(callback)
	local function Recv(evt_data)
	    local recv_data = Network.RecvEvt(evt_data)
	    if UserDefine.MsgRecvOK == recv_data.state then
	    	self.tech_point = recv_data.data.tech
	    	for k, techInfo in ipairs(recv_data.data.techs) do
	    		if not self.techs_list[k]  then
				    local techDef = (require "src.app.technologyNew.model.TechnologyData").new()
				    techDef:SetData(techInfo)
				    table.insert(self.techs_list, techDef)
				else
					self.techs_list[k]:SetData(techInfo)
				end
				if self:IsAllChildTechOpened(techInfo.child) then
					self.active_cnt = self.active_cnt + 1
				end
	    	end

	    	TechnologyMgr.techCnt = #self.techs_list
	    	print("TechnologyMgr.techCnt  "..TechnologyMgr.techCnt)
	    	if self.active_cnt >= TechnologyMgr.techCnt then
	    		self.active_cnt = TechnologyMgr.techCnt - 1
	    	end
	    	if callback then
	    		callback()
	    	end
	    else
	    	DoEvent.ResponseEvent(Evt.Evt_Technology_List)
	    end
	end
	Network.Send_A("tech@getTechInfo", {}, Recv)
end

function TechnologyCtrl:IsAllChildTechOpened(childs_info)
	return self:GetOpenedTechsCnt(childs_info) >= #childs_info
end

-- 获取每个科技解锁的数量
function TechnologyCtrl:GetOpenedTechsCnt(childs_info)
	local cnt = 0
	for _, child_info in ipairs(childs_info) do
		if child_info.unlock then
			if child_info.type == TechnologyMgr.TechType.SmallTech then
				if child_info.lv > 0 then
					cnt = cnt + 1
				end
			else
				if child_info.lv >= child_info.maxLv then
					if not child_info.canUpgrade then
						cnt = cnt + 1
					end
				end
			end
		end
	end
	return cnt
end	

function TechnologyCtrl:GetTechInfoById(techId)
	for _, v in ipairs(self.techs_list) do
		if v.techId == tonumber(techId) then
			return v
		end
	end
	return nil
end

function TechnologyCtrl:GetTechInfoByIndex(index)
	return self.techs_list[index]
end

function TechnologyCtrl:GetTechChildList(techId)
	local techDef = self:GetTechInfoById(techId)
	if not techDef then return end
	return techDef.child
end

function TechnologyCtrl:GetTechChildInfoByIdx(techId, index)
	local childs = self:GetTechChildList(techId)
	return childs[index]
end

function TechnologyCtrl:GetTechChildInfoById(techId, childId)
	local childs = self:GetTechChildList(techId)
	for _, v in ipairs(childs) do
		if v.techId == tonumber(childId) then
			return v
		end
	end
	return nil
end

-- 获取科技不能升级的条件
function TechnologyCtrl:GetTechChildActiveCdt(techId, childId)
	local idx = self:GetTechChildIndex(techId, childId)
	local child_info = self:GetTechChildInfoById(techId, childId)
	if not child_info.unlock then
		if idx and idx > 1 then
			local pre_info = self:GetTechChildInfoByIdx(techId, idx-1)
			if pre_info.type == TechnologyMgr.TechType.Chest then
				return child_info.notOpenReason or ""
			else
				if pre_info.unlock and pre_info.lv > 0 then
					return child_info.notOpenReason or ""
				else
					local conditions = child_info.conditions[1] and child_info.conditions[1] or {}
					for id, _ in pairs(conditions) do
						local info = self:GetTechChildInfoById(techId, id)
						if child_info.type == TechnologyMgr.TechType.Chest then
							return string.format(Utils.GetString("tech_tech_active_condition_2"), info.name)
						else
							return string.format(Utils.GetString("tech_tech_active_condition"), info.name)
						end
					end
				end
			end
		else
			return child_info.notOpenReason or ""
		end
	else
		return ""
	end
end

function TechnologyCtrl:GetTechPoint()
	return self.tech_point
end

function TechnologyCtrl:GetTechActiveCnt()
	return self.active_cnt
end

function TechnologyCtrl:GetTechChildStatus(techId, index)
	local child_info = self:GetTechChildInfoByIdx(techId, index)
	if not child_info then return end
	if not child_info.unlock then
		return TechnologyMgr.TechbtnStatus.Locked
	else
		--[[
		if child_info.lv >= child_info.maxLv then
			if not child_info.canUpgrade then
				return TechnologyMgr.TechbtnStatus.Active
			else
				return TechnologyMgr.TechbtnStatus.Study
			end
		else
			return TechnologyMgr.TechbtnStatus.Study
		end
		]]--
		if child_info.type == TechnologyMgr.TechType.SmallTech then
			if child_info.lv >= child_info.maxLv and not child_info.canUpgrade then
				return TechnologyMgr.TechbtnStatus.Active
			else
				return TechnologyMgr.TechbtnStatus.Study
			end
		else
			if child_info.lv >= child_info.maxLv then
				if not child_info.canUpgrade then
					return TechnologyMgr.TechbtnStatus.Active
				else
					return TechnologyMgr.TechbtnStatus.Study
				end
			end
		end
	end
end

-- 用于显示下一个科技点的播放动画
function TechnologyCtrl:GetTechChildStatus_2(techId, index)
	local techDef = self:GetTechInfoById(techId)
	if not techDef then return end
	local childs_info = techDef.child
	local cnt = self:GetOpenedTechsCnt(childs_info)
	if techDef.buildingPass then
		if index < cnt + 1 then
			return TechnologyMgr.TechbtnStatus.Active
		elseif index == cnt + 1 then
			return TechnologyMgr.TechbtnStatus.Study
		else
			return TechnologyMgr.TechbtnStatus.Locked
		end
	else
		return TechnologyMgr.TechbtnStatus.Locked
	end
end

-- 获取页签科技的index
function TechnologyCtrl:GetTechIndex(techId)
	for k, v in ipairs(self.techs_list) do
		if v.techId == tonumber(techId) then
			return k
		end
	end
	return 0
end

-- 获取页签科技中科技的index
function TechnologyCtrl:GetTechChildIndex(techId, childId)
	local childs = self:GetTechChildList(techId)
	for k, v in ipairs(childs) do
		if v.techId == tonumber(childId) then
			return k
		end
	end
	return nil
end

function TechnologyCtrl:IsTechOpen(idx)
	local tech_info = self:GetTechInfoByIndex(idx)
	if tech_info then
		return tech_info.buildingPass
	else
		return false
	end
end

function TechnologyCtrl:ResetTechInfoById(callback)
	self:GetTechnologyData(callback)
end

return TechnologyCtrl