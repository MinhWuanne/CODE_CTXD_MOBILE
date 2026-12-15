local EfunXMLogin = class("EfunXMLogin")

function EfunXMLogin:ctor(  )
    -- body
end

function EfunXMLogin:Login(  )
	print("----------EfunXMLogin:Login------------")
    HwSdkMgr.CallFunc("login")
end

function EfunXMLogin:LoginOut( cb )
	local func_name = "loginout"
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		func_name = "loginoutWithArgs:"
	end
    HwSdkMgr.CallFunc(func_name,{cb})
end

return EfunXMLogin