local RedPointItem = class("RedPointItem")

function RedPointItem:ctor(key)
	self.type     = key                 --红点模板类型
	self.datas 	  = {}					--红点模板数据集合
	self.keys 	  = {}					--红点相关联的参数key值(去除红点状态)
end

--数据操作
function RedPointItem:SetData( data )
	--判断修改还是新增
	local dataItem = self:GetDataItemBydata(data)

	--修改
	if dataItem then
		self:UpdateData(dataItem,data)
	--新增
	else
		self:AddItemData(data)
	end
end

function RedPointItem:AddItemData(data)
	--初始化keys
	if #self.datas == 0 then
		for k,v in pairs(data) do
			if "value" ~= k and "promptType" ~= k then
				self.keys[#self.keys + 1] = k
			end
		end
	end

	self.datas[#self.datas + 1] = data
end

function RedPointItem:UpdateData(dataItem,data)
	-- print("RedPointItem:UpdateData")
	-- print(data)
	for k,v in pairs(data) do
		dataItem[k] = v
	end
end

function RedPointItem:IsRed(args)
	-- print("RedPointItem-------------->AddItemData")
	-- print(self.type)
	local dataItem = self:GetDataItemBydata(args)
	-- print(self.datas)
	-- print(dataItem)
	if not dataItem then
		return false
	else
		return dataItem.value == "RED"
	end
end

function RedPointItem:GetDataItemBydata( data )
	local dataItem = nil
	-- print("RedPointItem:GetDataItemBydata")
	-- print(self.keys)
	-- print(data)
	if not data or table.nums(data) == 0 then
		-- print("not data")
		for i=1,#self.datas do
			dataItem = self.datas[i]
			-- print(dataItem)
			if dataItem.value == "RED" then
				break
			end
		end
		return dataItem
	end
	local keys = {}
	for k,v in pairs(self.keys) do
		if type(data[v]) ~= "nil" then
			keys[#keys + 1] = v
		end 
	end
	-- print(keys)
	for i=1,#self.datas do
		dataItem = self.datas[i]
		for i=1,#keys do
			local key = keys[i]
			if dataItem[key] ~= data[key] then
				dataItem = nil
				break 
			end
		end
		if dataItem then
			break
		end
	end
	return dataItem 
end

return RedPointItem