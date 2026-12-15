local RedPointTree = class("RedPointTree")

function RedPointTree:ctor()
	self.tree = {}
end

function RedPointTree:InitNodes()
	for type,cfg in pairs(RedPointCfg) do
		self:AddNode(type,cfg)
	end
	self:TransformNodesToLeafNodes()
end

function RedPointTree:AddNode( type,cfg )
	if self.tree[type] then
		return
	end
	self.tree[type] = require("src.app.redpoint.RedPointTreeNode").new(type,cfg)
end

--将所有非叶子结点转换成直接包含叶子结点的形式
function RedPointTree:TransformNodesToLeafNodes( )
	for type,node in pairs(self.tree) do
		node:GetLeafNodes()
	end
end

function RedPointTree:GetNodeByType( type )
	if not self.tree[type] then
		print("ERROR: NOTE FINDE NODE BY TYPE : " .. type)
	end
	return self.tree[type]
end

function RedPointTree:IsRed( type,args )
	local node = self.tree[type]
	if not node then
		return false
	end

	return node:GetState(args)
end

function RedPointTree:InitNodeDatas(datas)
	for i=1,#datas do
		self:UpdateNodeData(datas[i])
	end
end

function RedPointTree:UpdateNodeData( data )
	local node = self.tree[data.promptType]
	if not node then
		print("ERRPR TYPE:"..data.promptType..", PLEASE FILL TYPE AND CONFIG TO RedPointCfg.lua!")
		return
	end
	node:SetDataItem(data)
end

--清除所有节点的数据item
function RedPointTree:ClearNodeDatas( )
	for type,node in pairs(self.tree) do
		node:ClearDataItem()
	end
end

return RedPointTree