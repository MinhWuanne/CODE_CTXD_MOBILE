CityBattleConfig = CityBattleConfig or {}

CityBattleConfig.AVATAR_PERSPECTIVE_SCALE = true

CityBattleConfig.DEF_OFFSET = 15
CityBattleConfig.ROW_COUNT = 4 -- one row is hidden for containing the 11th troop when city is not during a battle
CityBattleConfig.COLUMN_COUNT = 5

CityBattleConfig.FIGHT_NUM = 1
CityBattleConfig.DUEL_NUM = 4

CityBattleConfig.AVATAR_FIGHT_TIMER = 1.5

CityBattleConfig.DEFAULT_RATIO = 1

function CityBattleConfig.IsFighting(loc)
    return BattleConfig.GetRow(loc) <= 1
end

CityBattleConfig.MIN_ATT_FIGHT_POS_Y = -400
CityBattleConfig.MIN_DEF_FIGHT_POS_Y = 130

function CityBattleConfig.GetTroopPos(loc)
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

function CityBattleConfig.GetFightDuelLoc(idx, side)
    assert(idx <= CityBattleConfig.FIGHT_NUM + CityBattleConfig.DUEL_NUM)

    local row = 1
    local center = math.ceil(CityBattleConfig.COLUMN_COUNT / 2) + (row - 1) * CityBattleConfig.COLUMN_COUNT
    local mod = (idx - 1) % CityBattleConfig.COLUMN_COUNT + 1
    local loc
    if 0 == mod % 2 then
        loc = center + mod / 2
    else
        loc = center - math.floor(mod / 2)
    end

    if BattleConstants.Side.DEF == side then
        loc = loc + CityBattleConfig.DEF_OFFSET
    end

    return loc, cc.p(0, 0)
end

function CityBattleConfig.GetQueueLoc(posInQueue, side)
    local row = math.ceil(posInQueue / CityBattleConfig.COLUMN_COUNT) + 1
    local center = math.ceil(CityBattleConfig.COLUMN_COUNT / 2) + (row - 1) * CityBattleConfig.COLUMN_COUNT
    local mod = (posInQueue - 1) % CityBattleConfig.COLUMN_COUNT + 1
    local loc
    if 0 == mod % 2 then
        loc = center + mod / 2
    else
        loc = center - math.floor(mod / 2)
    end
    
    if BattleConstants.Side.DEF == side then
        loc = loc + CityBattleConfig.DEF_OFFSET
    end
    
    return loc
end