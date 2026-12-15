--游戏配置表基础管理
CfgMgr = CfgMgr or {}

function CfgMgr.Init()
	--1.世界城市配置列表
	CfgMgr.citylist = {}
	local citys = Config.GetData("world_city")
	for idx,cityinfo in pairs(citys) do
		CfgMgr.citylist[tonumber(cityinfo.id)] = cityinfo
	end

	--2.玩家名字
	CfgMgr.namelist = {}
	local namelist = Config.GetData("random_name")
	for idx,nameinfo in pairs(namelist) do
		CfgMgr.namelist[idx] = (nameinfo.front_name or "") .. (nameinfo.middle_name or "") .. (nameinfo.lastname or "")
	end

	--3.英雄列表
	CfgMgr.herolist = {}
	local herolist = Config.GetData("hero")
	for idx,heroinfo in pairs(herolist) do
		if heroinfo.pic and tonumber(heroinfo.champ_id) <= 44 then
			CfgMgr.herolist[tonumber(heroinfo.champ_id)] = heroinfo
		else
			return
		end
	end
end

--获取世界城市配置数据
function CfgMgr.GetWorldCityById(cityId)
	local cityinfo = CfgMgr.citylist[cityId]
	if not cityinfo then
		print("error: please check cityId"..cityId)
	end
	return cityinfo
end

--获取随机的玩家名字
function CfgMgr.GetRandPlayName()
	local random = math.random(0, table.GetN(CfgMgr.namelist))
	if CfgMgr.namelist[random] == "" then
		return CfgMgr.GetRandPlayName()
	else
		return CfgMgr.namelist[random] 
	end
end

--获取随机的玩家名字
function CfgMgr.GetRandHeroName()
	return CfgMgr.herolist[math.random(1, 44)].pic
end


function CfgMgr.Free()
	CfgMgr.citylist = {}
	CfgMgr.namelist = {}
	CfgMgr.herolist = {}
end

