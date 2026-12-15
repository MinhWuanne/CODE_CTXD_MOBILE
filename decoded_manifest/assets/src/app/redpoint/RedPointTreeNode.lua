local RedPointTreeNodeState = {Enable = "RED",Unable = "None"}


RedPointTreeNode = class("RedPointTreeNode")

--建立初步关联
function RedPointTreeNode:ctor(key,cfg)
	self.type     = key                 --模板类型
	self.last     = cfg.last    	   	--上个类型
	self.next     = cfg.next or {}		--下个类型
	self.isLeaf   = table.nums(self.next) == 0
	self.from     = cfg.from            --从属模块
	self.lyot     = cfg.lyot or RedPointLoc.RTop --位置
	self.opos     = cfg.opos or cc.p(0,0)		  --偏移
	self.item	  = nil				   -- 数据模块，服务器刷新的就是这个

	self.leafNodes= {}
end

--获得所有其附属的叶子结点
function RedPointTreeNode:GetLeafNodes( )
	if table.nums(self.leafNodes) > 0 then
		return self.leafNodes
	end
	local tree = RedPointMgr.GetRedTreeInstance()
	if self.isLeaf then
		self.leafNodes = {self}
	else
		local child = nil
		for k,type in pairs(self.next) do
			child = tree:GetNodeByType(type)
			local nodes = child:GetLeafNodes()
			for i=1,#nodes do
				self.leafNodes[#self.leafNodes + 1] = nodes[i]
			end
		end
	end
	return self.leafNodes
end

--
function RedPointTreeNode:GetState( args )
	local state = false
	if self.isLeaf then
		state = self:GetRedState(args)
		-- print("state")
		-- print(state)
		-- print(self.type)
		return state
	end

	for i=1,#self.leafNodes do
		local leaf = self.leafNodes[i]
		if leaf:GetState(args) then
			state = true
			break
		end
	end
	-- print("state")
	-- print(state)
	-- print(self.type)
	return state
end

function RedPointTreeNode:GetRedState( args )
	return self.item and self.item:IsRed(args) or false
end

function RedPointTreeNode:SetDataItem( data )
	if not data then 
		return
	end
	self.item = self.item or require("src.app.redpoint.RedPointItem").new(self.type)
	self.item:SetData(data)
end

function RedPointTreeNode:ClearDataItem( )
	self.item = nil
end

return RedPointTreeNode