local StoryBattleScheduler = class("StoryBattleScheduler", BattleCls.CBMScheduler)

function StoryBattleScheduler:Start(scriptFile)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.STORY_BATTLE_COMMAND, BattleCls.CStoryBattlePlayerCommand)

    BattleCls.CBMScheduler.Start(self, {})

    self.autoFixPushMessageEnabled = false
    self.pushPursuitEnabled = false

    self.scriptFile = scriptFile

    self.battleInfo = scriptFile.battleInfo
    self.script = scriptFile.script1

    self.customCommandPerformer = require(scriptFile.customCommandPerformer).new()

    local bg = display.newModule()
    bg:SetFileInfo("Data/Art/UI_new/bg/city_battle_terrains.module")
    bg:SetModule(tostring(self.battleInfo.terrain))
    bg:SetAnchorPoint(cc.p(0.5, 0.5))

    BattleStage.SetBG(bg, 1.01 * wolf.SystemData:GetDefaultScreenW() / bg:GetRect().w, true)

    StoryBattleUI.UpdateBattleInfo()

    self:RunScript_()
end

function StoryBattleScheduler:End()
    self.customCommandPerformer = nil

    self.battleInfo = nil
    self.script = nil

    self.scriptFile = nil

    BattleCls.CBMScheduler.End(self)
end

function StoryBattleScheduler:CheckRunable_(act)
    if BattleConstants.BMActType.STORY_BATTLE_COMMAND == act.type then
        return 0 == table.nums(self.players)
    
    else
        return BattleCls.CBMScheduler.CheckRunable_(self, act)
    end
end

function StoryBattleScheduler:RunScript_()
    for _, cmd in ipairs(self.script) do
        DelayCallMgr.DelayCall(function()
            if "TROOP_FIGHT" == cmd[2] then
                local act = BattleCls.CBMActFight.new()
                local data = {
                    ["battleId"] = cmd[3].battleId,
                    ["id"] = cmd[3].id,
                    ["att"] = BattleConstants.Side.ATT == cmd[3].side
                }
                act:Init(data)
                self:PushAct(act)
            
            elseif "TROOP_HURT" == cmd[2] then
                local act = BattleCls.CBMActHP.new()
                local data = {
                    ["battleId"] = cmd[3].battleId,
                    ["data"] = {}
                }
                if nil ~= cmd[3].attId then
                    table.insert(data["data"], {["id"] = cmd[3].attId, ["hp"] = cmd[3].attHP, ["isAtt"] = true})
                end
                if nil ~= cmd[3].defId then
                    table.insert(data["data"], {["id"] = cmd[3].defId, ["hp"] = cmd[3].defHP, ["isAtt"] = false})
                end
                act:Init(data)
                self:PushAct(act)

                if nil ~= cmd[3].attId and cmd[3].attHP <= 0 then
                    act = BattleCls.CBMActOut.new()
                    data = {
                        ["battleId"] = cmd[3].battleId,
                        ["id"] = cmd[3].attId,
                        ["att"] = true,
                        ["way"] = BattleConstants.BMTroopInOutWay.DIE
                    }
                    act:Init(data)
                    self:PushAct(act)
                end

                if nil ~= cmd[3].defId and cmd[3].defHP <= 0 then
                    act = BattleCls.CBMActOut.new()
                    data = {
                        ["battleId"] = cmd[3].battleId,
                        ["id"] = cmd[3].defId,
                        ["att"] = false,
                        ["way"] = BattleConstants.BMTroopInOutWay.DIE
                    }
                    act:Init(data)
                    self:PushAct(act)
                end

            elseif "TROOP_RETREAT" == cmd[2] then
                local act = BattleCls.CBMActOut.new()
                local data = {
                    ["battleId"] = cmd[3].battleId,
                    ["id"] = cmd[3].id,
                    ["att"] = BattleConstants.Side.ATT == cmd[3].side,
                    ["way"] = BattleConstants.BMTroopInOutWay.RETREAT
                }
                act:Init(data)
                self:PushAct(act)

            elseif "TROOP_IN" == cmd[2] then
                local act = BattleCls.CBMActIn.new()
                local data = {
                    ["battleId"] = cmd[3].battleId,
                    ["troop"] = StoryBattleConfig.GenerateTroopDataWithServerFormat(cmd[3].troop),
                    ["att"] = BattleConstants.Side.ATT == cmd[3].side,
                    ["way"] = BattleConstants.BMTroopInOutWay.MOVE
                }
                act:Init(data)
                self:PushAct(act)

            elseif "DUEL" == cmd[2] then
                local act = BattleCls.CBMActDuel.new()
                local data = {
                    ["troops"] = {
                       StoryBattleConfig.GenerateTroopDataWithServerFormat(cmd[3].dueler), StoryBattleConfig.GenerateTroopDataWithServerFormat(cmd[3].accepter)
                    },

                }
                act:Init(data)
                if nil ~= cmd[3].showUI then
                    act.showUI = cmd[3].showUI
                end
                if nil ~= cmd[3].duelerDialog then
                    act.duelerDialog = cmd[3].duelerDialog
                end
                if nil ~= cmd[3].accepterDialog then
                    act.accepterDialog = cmd[3].accepterDialog
                end
                self:PushAct(act)
            
            else
                local act = BattleCls.CStoryBattleActCommand.new()
                act:Init({["command"] = cmd[2], ["commandParams"] = cmd[3]})
                self:PushAct(act)
            end
        end, cmd[1])
    end
end

function StoryBattleScheduler:GoToScript(scriptName)
    local script = self.scriptFile[scriptName]
    self.script = script
    self:RunScript_()
end

return StoryBattleScheduler
