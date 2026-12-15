StoryBattleConfig = StoryBattleConfig or {}

StoryBattleConfig.AVATAR_PERSPECTIVE_SCALE = true

StoryBattleConfig.DEF_OFFSET = 15
StoryBattleConfig.ROW_COUNT = 3
StoryBattleConfig.COLUMN_COUNT = 5

StoryBattleConfig.FIGHT_NUM = 1
StoryBattleConfig.DUEL_NUM = 4

StoryBattleConfig.AVATAR_FIGHT_TIMER = 1.5

StoryBattleConfig.DEFAULT_RATIO = 1

function StoryBattleConfig.IsFighting(loc)
    return BattleConfig.GetRow(loc) <= 1
end

StoryBattleConfig.MIN_ATT_FIGHT_POS_Y = -400
StoryBattleConfig.MIN_DEF_FIGHT_POS_Y = 130

function StoryBattleConfig.GetTroopPos(loc)
	if loc < 1 or loc > BattleConfig.DEF_OFFSET * 2 then return cc.p(0, 0) end

    local atk_xDis = 300

    local def_rowCor_x = 0
    local def_x_distance = 300
    local def_secondRow_y = 1000
    local def_y_distacne = 400

	local poses = {
		cc.p(-atk_xDis*2, -270), cc.p(-atk_xDis, -270), cc.p(0, -270), cc.p(atk_xDis, -270), cc.p(atk_xDis*2, -270),
		cc.p(-atk_xDis*2, -700), cc.p(-atk_xDis, -700), cc.p(0, -700), cc.p(atk_xDis, -700), cc.p(atk_xDis*2, -700),
		cc.p(-atk_xDis*2, -1000), cc.p(-atk_xDis, -1000), cc.p(0, -1000), cc.p(atk_xDis, -1000), cc.p(atk_xDis*2, -1000),

        cc.p(0-def_x_distance*2, 30), cc.p(0-def_x_distance, 30), cc.p(0, 30), cc.p(0+def_x_distance, 30), cc.p(0+def_x_distance*2, 30),
		cc.p(def_rowCor_x-def_x_distance*2, def_secondRow_y), cc.p(def_rowCor_x-def_x_distance, def_secondRow_y), cc.p(def_rowCor_x, def_secondRow_y), cc.p(def_rowCor_x+def_x_distance, def_secondRow_y), cc.p(def_rowCor_x+def_x_distance*2, def_secondRow_y),
		cc.p(def_rowCor_x-def_x_distance*2, def_secondRow_y+def_y_distacne), cc.p(def_rowCor_x-def_x_distance, def_secondRow_y+def_y_distacne), cc.p(def_rowCor_x, def_secondRow_y+def_y_distacne), cc.p(def_rowCor_x+def_x_distance, def_secondRow_y+def_y_distacne), cc.p(def_rowCor_x+def_x_distance*2, def_secondRow_y+def_y_distacne)
	}

    return cc.p(poses[loc])
end

function StoryBattleConfig.GetFightDuelLoc(idx, side)
    assert(idx <= StoryBattleConfig.FIGHT_NUM + StoryBattleConfig.DUEL_NUM)

    local row = 1
    local center = math.ceil(StoryBattleConfig.COLUMN_COUNT / 2) + (row - 1) * StoryBattleConfig.COLUMN_COUNT
    local mod = (idx - 1) % StoryBattleConfig.COLUMN_COUNT + 1
    local loc
    if 0 == mod % 2 then
        loc = center + mod / 2
    else
        loc = center - math.floor(mod / 2)
    end

    if BattleConstants.Side.DEF == side then
        loc = loc + StoryBattleConfig.DEF_OFFSET
    end

    return loc, cc.p(0, 0)
end

function StoryBattleConfig.GetQueueLoc(posInQueue, side)
    local row = math.ceil(posInQueue / StoryBattleConfig.COLUMN_COUNT) + 1
    local center = math.ceil(StoryBattleConfig.COLUMN_COUNT / 2) + (row - 1) * StoryBattleConfig.COLUMN_COUNT
    local mod = (posInQueue - 1) % StoryBattleConfig.COLUMN_COUNT + 1

    local loc
    if 0 == mod % 2 then
        loc = center + mod / 2
    else
        loc = center - math.floor(mod / 2)
    end
    
    if BattleConstants.Side.DEF == side then
        loc = loc + StoryBattleConfig.DEF_OFFSET
    end
    
    return loc
end

function StoryBattleConfig.GenerateTroopDataWithServerFormat(troopConfig)
    local troopData = {}

    troopData["position"] = troopConfig.loc or BattleConstants.TROOP_LOC_NONE
    troopData["att"] = BattleConstants.Side.ATT == troopConfig.side
    troopData["id"] = troopConfig.id
    troopData["champId"] = 0
    troopData["uniqueId"] = ""
    troopData["forceId"] = troopConfig.forceId or -1
    troopData["armyName"] = troopConfig.troopName
    troopData["name"] = troopConfig.heroName or ""
    troopData["heroId"] = 0
    troopData["pic"] = troopConfig.heroPic
    troopData["sex"] = 0
    troopData["aptitude"] = troopConfig.aptitude or 1
    troopData["star"] = 0
    troopData["quality"] = 1
    troopData["soliderName"] = ""
    troopData["soldierId"] = troopConfig.soldierId
    troopData["actionName"] = troopConfig.soldierPic
    troopData["lv"] = troopConfig.lv or 1
    troopData["hp"] = troopConfig.hp or troopConfig.maxHp
    troopData["maxHp"] = troopConfig.maxHp or troopConfig.hp
    troopData["sp"] = 0
    troopData["maxSp"] = 0
    troopData["terrainType"] = 0
    troopData["terrainVal"] = 0
    troopData["skillId"] = nil
    if nil ~= troopConfig.heroPic then
        troopData["ifHero"] = 1
    else
        troopData["ifHero"] = 0
    end
    troopData["boss"] = 0
    troopData["isHelpArmy"] = false
    troopData["heroShow"] = false

    return troopData
end