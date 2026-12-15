local StoryBattleActCommand = class("StoryBattleActCommand", BattleCls.CBMActBase)

function StoryBattleActCommand:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.STORY_BATTLE_COMMAND

    self.command = data.command
    self.commandParams = data.commandParams
end

return StoryBattleActCommand