local VGPDataTemplate = VGPDataTemplate or {}

local TGTUserType = { 
	TGTTypeAnonymous = 0,
	TGTTypeRegistered = 1,
}

local TGTUserSex = {
	TGTSexMale = 0,
	TGTSexFemale = 1,
	TGTSexUnknown = 2
}

function VGPDataTemplate.GetUserType( )
	return TGTUserType
end

function VGPDataTemplate.GetUserSex( )
	return TGTUserSex
end

return VGPDataTemplate