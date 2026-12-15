local EfunLogin = class("EfunLogin")

function EfunLogin:ctor(  )
    self.loginState = false
end

function EfunLogin:SetLoginState(state)
	self.loginState = state
end

function EfunLogin:Login(  )
	if self.loginState then
		return
	end
	print("----------EfunLogin:Login------------")
    HwSdkMgr.CallFunc("login")
    self:SetLoginState(true)
end

function EfunLogin:LoginOut( )
	if not self.loginState then
		return
	end
    HwSdkMgr.CallFunc("loginout")
end

return EfunLogin