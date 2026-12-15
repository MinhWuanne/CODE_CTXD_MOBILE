-- 自定义事件管理
EventMgr = EventMgr or {}

local nameHandlerMap = {}

function EventMgr.Init()
end

function EventMgr.Free()
end

local function GetHandlerMap(eventName)
	assert(eventName ~= nil, '事件名不能为空')
	local list = nameHandlerMap[eventName]
	if not list then
		list = {}
		nameHandlerMap[eventName] = list
	end
	return list
end

local function EmptyTable(t)
	return next(t) == nil
end

function EventMgr.HasListener(eventName, handler)
	return GetHandlerMap(eventName)[handler] ~= nil
end

--添加事件
--@param eventName 事件名的常量
--@param handler 事件处理函数
--@param self 针对handler为“:”声明的成员函数，必须传入self用于回调
function EventMgr.AddListener(eventName, handler, self)
    GetHandlerMap(eventName)[handler] = self or true
end

function EventMgr.RemoveListener(eventName, handler)
	GetHandlerMap(eventName)[handler] = nil
end

--派发事件
--@param eventName 事件名称
--@param data 事件处理函数的参数
function EventMgr.Dispatch(eventName, data)
	local list = GetHandlerMap(eventName)
	for k, v in pairs(list) do
		if v == true then
			k(data, eventName)
		else
			k(v, data, eventName)
		end
	end
	return not EmptyTable(list)
end

--批量注册事件
--@param list evnetName, handler的列表
--params self 可选，针对成员函数必须传入self
function EventMgr.AddList(list, self)
    for k, v in pairs(list) do
        EventMgr.AddListener(k, v, self)
    end
end

--批量移除事件
function EventMgr.RemoveList(list)
    for k, v in pairs(list) do
    	EventMgr.RemoveListener(k, v)
    end
end
