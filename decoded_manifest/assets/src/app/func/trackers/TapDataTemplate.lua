local TapDataTemplate = TapDataTemplate or {}

local TGTUserType = { 
	TGTTypeAnonymous = 0,
	TGTTypeRegistered = 1,
}

local TGTUserSex = {
	TGTSexMale = 0,
	TGTSexFemale = 1,
	TGTSexUnknown = 2
}

function TapDataTemplate.GetUserType( )
	return TGTUserType
end

function TapDataTemplate.GetUserSex( )
	return TGTUserSex
end

return TapDataTemplate