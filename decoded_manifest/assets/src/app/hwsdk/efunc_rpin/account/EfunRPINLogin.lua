local EfunRPINLogin = class("EfunRPINLogin")

function EfunRPINLogin:ctor(  )
    -- body
end

function EfunRPINLogin:Login(  )
	print("----------EfunRPINLogin:Login------------")
    HwSdkMgr.CallFunc("login")
end

function EfunRPINLogin:LoginOut( cb )
    local func_name = "loginout"
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		func_name = "loginoutWithArgs:"
	end
    HwSdkMgr.CallFunc(func_name,{cb})
end

return EfunRPINLogin