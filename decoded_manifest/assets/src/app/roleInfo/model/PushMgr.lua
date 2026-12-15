local PushMgr = PushMgr or {}

function PushMgr.Init( )
	PushMgr.config = require "src.app.roleInfo.model.PushConfig"
end

function PushMgr.Free( )
	PushMgr.config.SynchronizeTime( nil )
	PushMgr.config = nil
end

local function GetRealKeys( key )
	local keys = PushMgr.config.GetAllKeys()
	local reak_keys = {}
	for k,v in pairs(keys) do
		if k:find(key) then
			reak_keys[#reak_keys + 1] = v
		end
	end
	return reak_keys
end

function PushMgr.BegainPush( key )
	print("PushMgr.BegainPush")
	local keys = GetRealKeys(key)
	local data = nil
	for i=1,#keys do
		local pluginFuc = "notice_show_imdtly"
		local key = keys[i]
		local args = {}
		local time = 0
		local interval = 0
		data = PushMgr.config.GetPushData(key)
		for i=1,#data.times do
			time = data.times[i]
			pluginFuc = "notice_show_time"
			
			if data.intervals[i] then
				pluginFuc = "notice_show_repeating"
				interval = data.intervals[i]
			end

			args[1] = pluginFuc
			args[2] = data.tickerText
			args[3] = wolf.TranslateMgr:GetInstance():GetText(data.title)
			args[4] = wolf.TranslateMgr:GetInstance():GetText(data.texts)
			args[5] = time
			args[6] = interval
			PushMgr.CalPushFuc(args)
		end
	end
end

function PushMgr.StopPush( key )
	local keys = GetRealKeys(key)
	for i=1,#keys do
		local pluginFuc = "notice_show_cancel"
		local key = keys[i]
		print(key)
		local data = PushMgr.config.GetPushData(key)
		local args = {pluginFuc,"null",data.title,"null",0,0}
		PushMgr.CalPushFuc(args)
	end
end

function PushMgr.CalPushFuc( args )
	print("PushMgr.CalPushFuc")
	print(args)
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		-- args = TranslateIOSArgs(args)
  --       local luaoc = require "src.cocos.cocos2d.luaoc"

  --       local ok, ret = luaoc.callStaticMethod(
  --           "RootViewController", 
  --           "callPushPlugin", 
  --           args)

    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        print("PushMgr.CalPushFuc")
        local ok, ret = luaj.callStaticMethod(clz, 
        "callPushPlugin", 
        args,
         "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V")
    end
end

--个推相关方法
function PushMgr.SetGeTuiEnable( enable )
	
	local pluginFuc = nil

	if enable then
		pluginFuc = "push_show_notification"
	else
		pluginFuc = "push_cancel_show_notification"
	end

	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then

        local luaoc = require "src.cocos.cocos2d.luaoc"

        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "callPlugin", 
            {["pluginFuc"] = pluginFuc})

    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
    	args = {pluginFuc}
    	--自动填充
        for i=2,6 do
            args[i] =  "null"
        end

        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        print("PushMgr.CalPushFuc")
        local ok, ret = luaj.callStaticMethod(clz, 
        "callPushPlugin", 
        args,
         "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V")
    end

end

return PushMgr