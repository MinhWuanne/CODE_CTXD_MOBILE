HeroFormationMgr = tableEx("HeroFormationMgr",HeroFormationMgr)

FormationType = FormationType or {}
FormationType.TYPE_NONE = -1
FormationType.TYPE_0 = 0
FormationType.TYPE_1 = 1

HeroFormationMgr.HERO_VID_NONE = -1
HeroFormationMgr.ARMY_ID_NONE = 0

HeroFormationMgr.heros_array = {}
HeroFormationMgr.formation_data = {}
HeroFormationMgr.ui_root = nil
HeroFormationMgr.formation_view = nil

function HeroFormationMgr.Init()

end

function HeroFormationMgr.Free()

end

function HeroFormationMgr.Start(tab_army, callback)
    HeroFormationMgr.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/hero_formation_new.layout")
    HeroFormationMgr.formation_view = require("src.app.heroFormation.view.HeroFormationView").new()
    HeroFormationMgr.formation_view:Start(tab_army)
    UITitle.SetTitle("HeroFormationMgr", "hero_formation_new.layout", 0, "title_buzhen", callback)
    HeroFormationMgr.lister_id = ValueModify.AddEventListen(ValueModify.type.player_fight, HeroFormationMgr.AddFight)
    HeroFormationMgr.fight = ValueModify.GetValue(ValueModify.type.player_fight)
    --AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
end

function HeroFormationMgr.Over()
    HeroFormationMgr.formation_view:Over()
    if HeroFormationMgr.lister_id then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, HeroFormationMgr.lister_id)
    end
    HeroFormationMgr.lister_id = nil
    HeroFormationMgr.heros_array = {}
    HeroFormationMgr.formation_data = {}
    HeroFormationMgr.ui_root = nil
    HeroFormationMgr.formation_view = nil
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/hero_formation_new.layout")
end

function HeroFormationMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/hero_formation_new.layout")
end

function HeroFormationMgr.GetHeroDefByVid(hero_vid)
    local hero_def = nil

    for _, hero in pairs(HeroFormationMgr.heros_array) do
        if hero.hero_vid == hero_vid then
            hero_def = hero
            break
        end
    end

    return hero_def
end

-- 为新手引导提供俩个button
function HeroFormationMgr.GetAnimyTwoButton()
    if HeroFormationMgr.formation_view then
        local rectNode = HeroFormationMgr.formation_view:GetTabButton(2)
        local rect = rectNode:GetAABBRect()
        local func = function ( ... )
            HeroFormationMgr.formation_view:OnClickArmy2()
        end 
        return rect, func
    end
end

function HeroFormationMgr.GetGypButton()
    return HeroFormationMgr.formation_view.gyp_button
end

function HeroFormationMgr.GetOffArmyId()
    local offArmy = {}
    for index, formationInfo in pairs(HeroFormationMgr.formation_data.army_formations_map) do
        if ",," == formationInfo:GetFormationString() then
            table.insert(offArmy, formationInfo.army_id)
        end
    end
    return offArmy
end

-- 判断某个armyid下是否有空的位置
function HeroFormationMgr.HaveEmptyNode(armyId)
    local formationDef = HeroFormationMgr.formation_data.army_formations_map[armyId]
    for _, hero_vid in ipairs(formationDef.formation) do
        if HeroMgr.HERO_VID_NONE == hero_vid then
            return true
        end
    end
    return false
end

function HeroFormationMgr.AddFight( )
    local add = ValueModify.GetValue(ValueModify.type.player_fight) - HeroFormationMgr.fight
    if add <= 0 then
        HeroFormationMgr.fight = ValueModify.GetValue(ValueModify.type.player_fight)
        return
    end
    local total = ValueModify.GetValue(ValueModify.type.player_fight)
    local tiptable = {
        title = "",     -- title，如强化成功等
        sub_title = "", -- 如：提升6级等
        fightPower = total,
        fp_add = add,     -- 战力增量
        attrs = {       -- 属性变化
            att = 0,
            def = 0,
            maxHp = 0,
        },

        --
        onlyfp = true, -- 只显示战力
        TipsType = 1,   -- 飘字类型（1：普通  2：大师、连锁达成等）

        -- 
        attr_pos = cc.p(0, 0),
        fp_pos  = "fp_mid_pt",
        sp_disapear = false, -- 属性是否播特定动画
        sp_target_pos = cc.p(0, 0), -- 属性目标世界坐标
        callback = function() end,
    }

    TipsMgr.AddTips(tiptable)
end

--获得数据
function HeroFormationMgr.GetHeroList(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            
            local hero_def = nil
            HeroFormationMgr.heros_array = {}
            for _, hero_info in pairs(recv_data.data) do
                hero_def = (require "src.app.drawCard.data.HeroDef").new()
                hero_def:SetData(hero_info)
                table.insert(HeroFormationMgr.heros_array, hero_def)
            end

            local function SortByArmyId(hero_def_1, hero_def_2)
                if hero_def_1.army_id < hero_def_2.army_id then
                    return true
                elseif hero_def_1.army_id < hero_def_2.army_id then
                    if hero_def_1.lv > hero_def_2.lv then
                        return true
                    else
                        return false
                    end
                else
                    return false
                end
            end

            if nil ~= callback then
                callback()
            end
        end
    end

    Network.Send_A("hero@getHeros", {}, Recv)    
end

function HeroFormationMgr.GetFormationInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            HeroFormationMgr.formation_data = {}
            HeroFormationMgr.formation_data.army_formations_map = {}
            local formation_def = nil
            local hero_def = nil

            for _, hero_def in pairs(HeroFormationMgr.heros_array) do
                hero_def.army_id = HeroFormationMgr.ARMY_ID_NONE
            end

            for i, formation_info in pairs(recv_data.data.armies) do
                formation_def = (require "src.app.hero.model.FormationDef").new()
                formation_def:SetData(i, formation_info)
                HeroFormationMgr.formation_data.army_formations_map[formation_def.army_id] = formation_def

                for _, hero_vid in pairs(formation_def.formation) do
                    hero_def = HeroFormationMgr.GetHeroDefByVid(hero_vid)
                    if nil ~= hero_def then
                        hero_def.army_id = formation_def.army_id
                    end
                end

            end

            if nil ~= callback then
                callback(hero_vid, hero_before_upgrade_def)
            end            
        end
    end

    Network.Send_A("hero@getFormation", {}, Recv)
end

function HeroFormationMgr.SetFormation(army_id, callback, fail_callback)
     local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            local formation_def = HeroFormationMgr.formation_data.army_formations_map[army_id]
            if nil == formation_def then return end

            formation_def.changed = false

            if nil ~= callback then
                callback(army_id)
            end
            if GuideMgr.inGuide and PlayerData.player_lv < 10 then
                TrackerMgr.CalCustomTrackFunc("RecordingTask",{taskId = 10002,taskType = 50})
            end
            GuideMgr.CheckShow(false, true)
        else
            HeroFormationMgr.GetFormationInfo(fail_callback)
        end
    end

    local formation_def = HeroFormationMgr.formation_data.army_formations_map[army_id]
    if nil == formation_def then return end

    Network.Send_A("hero@setFormation", {["armyId"] = army_id, ["type"] = formation_def.type, ["formation"] = formation_def:GetFormationString()}, Recv)
end