BMPlayerFactory = BMPlayerFactory or {}

BMPlayerFactory.actTypes = {}

function BMPlayerFactory.CreatePlayer(act)
    local playerClass = BMPlayerFactory.actTypes[act.type]
    assert(nil ~= playerClass)

    local player = playerClass.new()
    player:Init()

    return player
end

function BMPlayerFactory.RegisterAct(actType, class)
    BMPlayerFactory.actTypes[actType] = class
end