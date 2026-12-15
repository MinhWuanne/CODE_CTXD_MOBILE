RedPointFunc = RedPointFunc or {}

--1.武将升品,升星
function RedPointFunc.GetHeroSmlRp(args)
	for idx,item in pairs(RedPointMgr.datalist) do
		if item.heroVid == args.heroVid then
			if item.redType == "hero_can_up_quality" or item.redType == "hero_can_up_star" then
				return true
			end
		end
	end
	return false
end

--2.装备升级,升星,合成
function RedPointFunc.GetEquipRp(args)
	for idx,item in pairs(RedPointMgr.datalist) do
		if item.bagVid == args.bagVid and item.heroVid == args.heroVid then
			if item.redType == "equip_can_strong" or item.redType == "equip_can_up_star" or item.redType == "treasure_can_strong" then
				return true
			end
		end
	end
	return false
end

--3.宝物升星
function RedPointFunc.GetTreaRp(args)
	for idx,item in pairs(RedPointMgr.datalist) do
		if item.bagVid == args.bagVid and item.heroVid == args.heroVid then
			if item.redType == "treasure_can_up_star" then
				return true
			end
		end
	end
	return false
end

--4.英雄升级
function RedPointFunc.GetHeroUpGradeRp(args)
	for idx,item in pairs(RedPointMgr.datalist) do
		if item.heroVid == args.heroVid then
			if item.redType == "hero_can_up_lv" then
				return true
			end
		end
	end
	return false
end