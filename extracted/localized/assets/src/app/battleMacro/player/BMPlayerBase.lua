local BMPlayerBase = class("BMPlayerBase", BattleCls.CEventDispatcher)

function BMPlayerBase:Init()
    self.act = nil
    
    BattleCls.CEventDispatcher.Init(self)
end

function BMPlayerBase:Run(act)
    self.act = act
    
    self:DoRun_()
end

function BMPlayerBase:Update(delta)
end

function BMPlayerBase:DoRun_()
end

function BMPlayerBase:FinishAct_()
    self:Dispatch(BattleConstants.EventType.BM_ACT_PLAYER_FINISHED, self.act)
    self.act = nil
end

return BMPlayerBase