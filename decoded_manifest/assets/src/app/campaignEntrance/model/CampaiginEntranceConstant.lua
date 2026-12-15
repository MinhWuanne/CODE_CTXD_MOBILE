local CampaiginEntranceConstant = {}
local fucIds = {}

fucIds.EquipmentReplicaId    = 8 
fucIds.MainReplicId          = 12 -- 乱世英杰
fucIds.EliteReplicId         = 23 -- 逆转三国
fucIds.ThreeKindomBattleId   = 24 -- 三国争霸
fucIds.TeamReplicId          = 25 --
fucIds.WarId                 = 49 --
fucIds.Emperor               = 13 -- 皇城
fucIds.BoundlessDungeon      = 58 -- 新乱世英杰
fucIds.PVP                   = 60 -- 擂台
fucIds.SuitsChapter          = 69 -- 套装副本

local imgs = {}
imgs[tostring(fucIds.EquipmentReplicaId)] = "rukou_guanqia4"
imgs[tostring(fucIds.MainReplicId)] = "rukou_guanqia2"
imgs[tostring(fucIds.EliteReplicId)] = "rukou_guanqia2"
imgs[tostring(fucIds.ThreeKindomBattleId)] = "rukou_guanqia6"
imgs[tostring(fucIds.TeamReplicId)] = "rukou_guanqia6"
imgs[tostring(fucIds.WarId)] = "taishici.jpg"
imgs[tostring(fucIds.Emperor)] = "rukou_guanqia5"
imgs[tostring(fucIds.BoundlessDungeon)] = "rukou_guanqia3"
imgs[tostring(fucIds.PVP)] = "rukou_guanqia7"
imgs[tostring(fucIds.SuitsChapter)] = "rukou_guanqia8"

local names = {}
names[tostring(fucIds.EquipmentReplicaId)] = "equipment_replica_item_title_tip"
names[tostring(fucIds.MainReplicId)] = "main_replica"
names[tostring(fucIds.EliteReplicId)] = "elite_replica"
names[tostring(fucIds.ThreeKindomBattleId)] = "kindom_battle_info_1"
names[tostring(fucIds.TeamReplicId)] = "team_replica"
names[tostring(fucIds.WarId)] = "world_title_gjzy"
names[tostring(fucIds.BoundlessDungeon)] = "world_title_gjzy"
names[tostring(fucIds.PVP)] = "rukou_guanqia3"
names[tostring(fucIds.SuitsChapter)] = "rukou_guanqia3"

function CampaiginEntranceConstant.GetAllFuncId( )
	return fucIds
end

function CampaiginEntranceConstant.GetImageByFucId( fucIds )
	return imgs[tostring(fucIds)]
end

function CampaiginEntranceConstant.GetNameByFucId( fucIds )
	return names[tostring(fucIds)]
end

return CampaiginEntranceConstant