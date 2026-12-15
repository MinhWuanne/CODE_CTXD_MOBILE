local ConfrontationBattleView = class("ConfrontationBattleView")

function ConfrontationBattleView:ctor(root,owner)
    self.root = root
    self.owner = owner
    self.rich_title = wolf.UnitUIMgr:GetUINode(root, "rich_title")
    self.battle = wolf.UnitUIMgr:GetUINode(root, "battle")
    self.battle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.owner:EnterBattle(self.cross_id)
    end)
    self.zhucheng = wolf.UnitUIMgr:GetUINode(root, "zhucheng")
    self.panel_rule = wolf.UnitUIMgr:GetUINode(root, "panel_rule")
    local btn_help = wolf.UnitUIMgr:GetUINode(root, "panel_map/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRule()
    end)
end

function ConfrontationBattleView:Start()

end

function ConfrontationBattleView:Over()
    self:ClearTimer()
end

function ConfrontationBattleView:ClearTimer(  )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end

function ConfrontationBattleView:UpdateView( data )
    print("UpdateView")
    print(data)
    self.battle:Hide()
    self:UpdateBattleNationForce(data)
    self:UpdateTimeTip(data)
end

function ConfrontationBattleView:UpdateBattleNationForce(data)
    if not data then
        local name = wolf.UnitUIMgr:GetUINode(self.zhucheng, "2/name")
        name:SetTextStr("cross_nation_confrontation_battle_unkonwn1")
        local name = wolf.UnitUIMgr:GetUINode(self.zhucheng, "3/name")
        name:SetTextStr("cross_nation_confrontation_battle_unkonwn2")
        wolf.UnitUIMgr:GetUINode(self.zhucheng, "2/img_benguo"):Hide()
        wolf.UnitUIMgr:GetUINode(self.zhucheng, "3/img_benguo"):Hide()
        return
    end
    self.cross_id = data.crossServerId
    local nation1 = data.aNationId
    local serverName1 = data.aServerName
    local tip1 = serverName1.."-"..Utils.GetAliasByForceId(nation1)
    tip1 = string.format(Utils.GetString("cross_nation_confrontation_battle_force1"),tip1)
    local name = wolf.UnitUIMgr:GetUINode(self.zhucheng, "2/name")
    name:SetTextStr(tip1)

    local img_benguo = wolf.UnitUIMgr:GetUINode(self.zhucheng, "2/img_benguo")
    if data.aServerId == PlayerData.serverId and data.aNationId == PlayerData.force then
        img_benguo:Show()
    else
        img_benguo:Hide()
    end

    local nation2 = data.bNationId
    local serverName2 = data.bServerName
    local tip2 = serverName2.."-"..Utils.GetAliasByForceId(nation2)
    tip2 = string.format(Utils.GetString("cross_nation_confrontation_battle_force2"),tip2)
    local name = wolf.UnitUIMgr:GetUINode(self.zhucheng, "3/name")
    name:SetTextStr(tip2)

    local img_benguo = wolf.UnitUIMgr:GetUINode(self.zhucheng, "3/img_benguo")
    if data.bServerId == PlayerData.serverId and data.bNationId == PlayerData.force then
        img_benguo:Show()
    else
        img_benguo:Hide()
    end
end

function ConfrontationBattleView:UpdateTimeTip( data )
    self:ClearTimer()
    self.rich_title:SetTextStr(Utils.GenerateHtmlStr({"cross_nation_confrontation_battle_none_time","new_common2",24}))
    if not data then
        return
    end
    local time = 0
    local time_format = nil
    if data.begain_time and data.begain_time > 0 then
        time = data.begain_time
        time_format = "cross_nation_confrontation_battle_begain_time"
        self.battle:Hide()
    elseif data.end_time and data.end_time > 0 then
        time = data.end_time
        time_format = "cross_nation_confrontation_battle_end_time"
        self.battle:Show()
    elseif data.trun_time and data.trun_time > 0 then
        time = data.trun_time
        time_format = "cross_nation_confrontation_battle_trun_time"
        self.battle:Hide()
    end

    local function UpdateTime(  )
        if time <= 0 then
            self:ClearTimer()
            ConfrontationEnterMgr.LoadConfrontationInfo(3)
            return
        end
        time = time - 100
        local time_str = Utils.SetTextTimerUI(nil,time,nil,{hours = true},"%02d:%02d:%02d",true)--os.date("%H:%M:%S", time / 1000)
        local rich_str = Utils.CombinationRichText(time_format,{temp = "new_common2",size = 24},
            Utils.CombinationRichText(time_str,{temp = "new_ts2",size = 24})
        )
        self.rich_title:SetTextStr(rich_str)
    end
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(UpdateTime, 0.1, false)    
end

function ConfrontationBattleView:ShowRule(  )
    PageMgr.OpenView("src.app.confrontationEnter.view.ConfrontationBattleRuleView",nil,{self.panel_rule})
end

return ConfrontationBattleView