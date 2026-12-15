BMActFactory = BMActFactory or {}

function BMActFactory.CreateAct(data)
	local act = nil

	if "TROOP_HURT" == data["type"] then
        act = BattleCls.CBMActHP.new()
	elseif "TROOP_IN" == data["type"] then
		act = BattleCls.CBMActIn.new()
	elseif "TROOP_OUT" == data["type"] then
		act = BattleCls.CBMActOut.new()
	elseif "TROOP_FIGHT" == data["type"] then
		act = BattleCls.CBMActFight.new()
	elseif "TROOP_DUEL" == data["type"] then
		act = BattleCls.CBMActDuel.new()
    end

	if nil ~= act then
		act:Init(data)
	end

	return act
end