WResMgr = WResMgr or {}

--获取英雄action文件(pic_name:头像标志)
function WResMgr.GetHeroActionFile(pic_name)
	local action1 = "Data/Art/Action/role/hero_world/"..pic_name..".action"
	local action2 = "Data/Art/Action/role/hero_world/caiwenji.action"
	if wolf.Utility:IsFileExist(action1) then
		return action1
	else
		return action2
	end
end

--获取英雄action文件(pic_name:头像标志)
function WResMgr.GetHeroIconFile(pic_name)
	local piclist = {caiwenji=true,caoren=true}
	return piclist[pic_name] or "caiwenji"
end


