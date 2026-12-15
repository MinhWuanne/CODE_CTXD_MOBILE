WUtil = WUtil or {}

--协分
WPack = function(reqname) 
	if WGroupMgr.IsInCrs() == true then
		return "cross@"..reqname
	end
	if WGroupMgr.IsInEpt() == true then
		return "yz@"..reqname
	end
	if WGroupMgr.IsInCFT() == true then
		return "ovo@"..reqname
	end
	return reqname
end


WTrace = function(reqname)
    if not ConstantConfig.enableLog then return end
    --
	print(debug.traceback(reqname))
end


WLog = function(name, parm1, parm2, parm3, parm4, parm5)
    if not ConstantConfig.enableLog then return end
    --
	print("\n-----------------------"..name.."-----------------------------STT\n")
	if parm1 then
		print(parm1)
	end
	if parm2 then
		print(parm2)
	end
	if parm3 then
		print(parm3)
	end
	if parm4 then
		print(parm4)
	end
	if parm5 then
		print(parm5)
	end
	print("\n-----------------------"..name.."-----------------------------END\n")
end

WPrint = function(msg)
    if not ConstantConfig.enableLog then return end
    if msg ~= nil then
		print(msg)
	end
end
