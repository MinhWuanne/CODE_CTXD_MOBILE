local StoryBattlePlayerCommand = class("StoryBattlePlayerCommand", BattleCls.CBMPlayerBase)

function StoryBattlePlayerCommand:Run(act)
	assert(BattleConstants.BMActType.STORY_BATTLE_COMMAND == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function StoryBattlePlayerCommand:DoRun_()
    if "SHOW_STORY" == self.act.command then
        DelayCallMgr.Pause()
        StoryMgr.Show(self.act.commandParams.storyId, function()
            DelayCallMgr.Resume()
            self:FinishAct_()
        end, true)

    elseif "CREATE_FIGHT" == self.act.command then
        local attTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(self.act.commandParams.attackerId)
        local defTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(self.act.commandParams.defenderId)
        BattleMacroMgr.troopMgr:CreateFight(self.act.commandParams.battleId, attTroopEntity, defTroopEntity)
        self:FinishAct_()

    elseif "RUN" == self.act.command then
        BattleMacroMgr.scheduler:GoToScript(self.act.commandParams.name)
        self:FinishAct_()

    elseif "REARRANGE_TROOP_LOCS" == self.act.command then
        BattleMacroMgr.troopMgr:ReArrangeTroopLocs(self.act.commandParams.side)
        self:FinishAct_()

    elseif "HERO_DIALOG" == self.act.command then
        local troopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(self.act.commandParams.id)
        assert(nil ~= troopEntity)
        troopEntity:GetDisplay():HeroDialog(self.act.commandParams.dialog)
        AudioMgr.PlaySound("story_battle/" .. self.act.commandParams.dialog)
        self:FinishAct_()

    elseif "SOUND" == self.act.command then
        AudioMgr.PlaySound(self.act.commandParams.file, false, true)
        self:FinishAct_()

    elseif "MARK_STORY_BRANCH" == self.act.command then
        BattleMacroMgr.scheduler.customCommandPerformer:MarkStoryBranch(self.act.commandParams.key)
        self:FinishAct_()

    else
        BattleMacroMgr.scheduler.customCommandPerformer:Perform(self.act.command, self.act.commandParams, function()
            self:FinishAct_()
        end)
    end
end

return StoryBattlePlayerCommand