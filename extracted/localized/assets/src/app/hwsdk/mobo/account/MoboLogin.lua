local MoboLogin = class("MoboLogin")

function MoboLogin:ctor(  )
    -- body
end

function MoboLogin:Login(  )
	print("----------MoboLogin:Login------------")
    HwSdkMgr.CallFunc("login")
end

function MoboLogin:LoginOut( )
    HwSdkMgr.CallFunc("loginout")
end

return MoboLogin