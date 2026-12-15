local RedPointEvent = class("RedPointEvent")

function RedPointEvent:ctor(key,node)
	self.type     = key                 --红点模板类型
	self.data 	  = nil					--事件数据
	self.state	  = false				--事件红点状态
	self.treeNode = node				--树节点
	self.view 	  = nil					--红点UI
end

function RedPointEvent:Over( )
	if self.view then
		RedPointPool.ReturnRP(self.view)
	end
	self.parent   = nil					
	self.type     = nil                 --红点模板类型
	self.data 	  = nil					--事件数据
	self.state	  = false				--事件红点状态
	self.treeNode = nil					--树节点
	self.view 	  = nil					--红点UI
	self.parent   = nil
end

--数据操作
function RedPointEvent:SetData( data )
	self.data = data
end

--是否匹配对应的参数
function RedPointEvent:IsCompareArgs( args )
	local compare = false
	args = args or {}
	for k,v in pairs(args) do
		if self.data[k] ~= v then
			compare = false
			break
		end
		compare = true
	end

	if table.nums(args) == table.nums(self.data) and table.nums(args) == 0 then
		compare = true
	end
	return compare
end

function RedPointEvent:Refresh()
	--无效event，需要删除
	if not self:CheckParent() then
		Utils.Delay(function ( ... )
			RedPointMgr.RemoveOneEvent( self.type,self.data )
		end,0)
		return
	end

	-- if self.type == RedPointType.BuZhen then
		-- print("--------------------------------------XO-----------------------------")
		-- print(self.data)
		-- print(self.treeNode)
	-- end

	self.state = self.treeNode:GetState(self.data)
	--活动伪红点逻辑添加
	if self.type == RedPointType.HuoDong and not self.state then
		self.state = PlayerData.isShowPseudoRed
	end
	self.view:SetVisible(self.state)
end
--界面操作
function RedPointEvent:SetViewParent( parent )

	if not parent then return end
	if not self.view then
		self.view = RedPointPool.BorrowRP() 
	end
	self.view:SetParent(parent)
	local rect = parent:GetRect()
	local pos_info = self.treeNode.lyot
	if self.type == RedPointType.YingXiongLieBiao then
		if PageMgr.GetCurPageName() ~= "HeroCardMgr" then
			pos_info = RedPointLoc.LTop
		else
			pos_info = RedPointLoc.RTop
		end
	end

	if self.type == RedPointType.JingYingFuBen then
		self.view:SetLocalPos(cc.p(rect.w-15,rect.h-15))
	else
		local ofs = 15
		local coe = (pos_info == RedPointLoc.RTop) and rect.w-ofs or ofs
		local pos = cc.pAdd(cc.p(coe,rect.h-ofs),self.treeNode.opos)
		self.view:SetLocalPos(pos)
	end
	self.view:SetVisible(false)
	self.parent = parent
end

function RedPointEvent:CheckParent( )
	if self.parent and self.parent.SetVisible then
		return true
	end

	return false
end

return RedPointEvent