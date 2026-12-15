GmMgr = GmMgr or {}

GmMgr.root         = nil
GmMgr.layout_gmSys = nil
GmMgr.panel_gmSys  = nil

function GmMgr.Init()
end

function GmMgr.Free()
end

function GmMgr.Start()
    GmMgr.root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/gmSystem.layout", true)
    wolf.UnitUIMgr:GetInstance():HideUI(GmMgr.root)

    GmMgr.layout_gmSys = wolf.UnitUIMgr:GetUINode(GmMgr.root, "gm_system")
    GmMgr.panel_gmSys = wolf.UnitUIMgr:GetUINode(GmMgr.root, "gm_system/gm_system")
    GmMgr.args1 = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "agrs/1")
    GmMgr.args2 = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "agrs/2")
    GmMgr.args3 = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "agrs/3")
end

function GmMgr.Over()
    if GmMgr.root then
        wolf.UnitUIMgr:GetInstance():RemoveUI(GmMgr.root)
        GmMgr.root         = nil
        GmMgr.layout_gmSys = nil
        GmMgr.panel_gmSys  = nil
    end
end

function GmMgr.ShowGmSys()
    wolf.UnitUIMgr:GetInstance():ShowUI(GmMgr.root)
    wolf.UnitUIMgr:GetInstance():ToTop(GmMgr.root)
    GmMgr.layout_gmSys:Show()
    GmMgr.args1:SetText("1000")
    GmMgr.UpGmView()
end

function GmMgr.HideGmSys()
    GmMgr.args1:SetText("")
    GmMgr.args2:SetText("")
    GmMgr.args3:SetText("")
    GmMgr.layout_gmSys:Hide()
end

function GmMgr.UpGmView()
    GmMgr.ObtainOneagrsPanel()
    GmMgr.ObtainProp()
    GmMgr.ObtainHero()
    GmMgr.ObtainEquip()
    GmMgr.ObtainTreasure()     
    GmMgr.ObtainNpc()
    GmMgr.ObtainChest()
    GmMgr.ObtainFight()
    GmMgr.ObtainExpedition()
    GmMgr.ObtainMilitaryOrders()
    GmMgr.ObtainMilitaryOrders()
    GmMgr.ObtainSimBattle()
    GmMgr.ObtainCharge()
    GmMgr.ObtainBattleSimRun()

    local btn_clearFog = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_clear_fog")
    local function ClearFog()
        Network.Send_A("gmCommand", {command = "clearFog"}, function() end)
    end
    btn_clearFog:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClearFog)

    local btn_nga = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_nga")
    local function addNga()
        local args1 = GmMgr.args1:GetText()
        local args2 = GmMgr.args2:GetText()
        if args1 == "" then 
            MessageInfo.ShowMsgError("请输入参数1")
            return
        end
        args2 = args2 == "" and 0 or args2
        Network.Send_A("gmCommand", {command = "ngaNum " .. args1 .. ' ' .. args2}, function() end)
    end
    btn_nga:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, addNga)

    --重新开启三国争霸
    local btn_kingdomBattle = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_kingdombattle")
    local function BtnKingdomBattlePress()
        Network.Send_A("gmCommand", {command = "sanguozhengba "}, function() end)
    end
    btn_kingdomBattle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BtnKingdomBattlePress)

    local btn_close = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "PushButton_close")    
    local function Close()
        GmMgr.HideGmSys()
    end
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)

    --背景音乐
    local btn_music = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_music")
    local function BtnMusicPress()
        if true == AudioMgr.IsMusicPlaying() then
            AudioMgr.MusicOn(false)
        else
            AudioMgr.MusicOn(true)
        end
    end
    btn_music:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BtnMusicPress)

    --新功能开启UI开关
    local btn_function_new = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_function_new")
    local function BtnFunctionNew()
        if true == FunctionNewMgr.gm_state then
            FunctionNewMgr.gm_state = false
        else
            FunctionNewMgr.gm_state = true
        end
    end
    btn_function_new:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BtnFunctionNew)


    -- 增强上阵英雄
    local btn_function_new = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_strength_hero")
    local function BtnFunctionNew()
        Network.Send_A("gmCommand", {command = "strengthenHeros "}, function() end)
    end
    btn_function_new:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BtnFunctionNew)
end

function GmMgr.ObtainOneagrsPanel()
    local panel_one_args = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "one_agrs")
    local btn_exp = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_exp")
    local btn_coin = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_coin")
    local btn_gold = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_gold")
    local btn_food = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_food")
    local btn_gongxun = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_meritorious")    
    local btn_tech = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_tech")
    local btn_tumulus = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_tumulus")
    local btn_kingdom_times = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_kingdomtimes")
    local btn_refine_dan = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_refine_dan")
    local btn_refine_stone = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_refine_stone")
    local btn_quality = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_quality")
    local btn_wood = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_wood")
    local btn_guide = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_guide")
    local btn_lv = wolf.UnitUIMgr:GetUINode(panel_one_args, "btn_lv")

    local btn_list = {["playerExp "] = btn_exp, ["gold "] = btn_coin, ["sDiamond "] = btn_gold, ["item food,"] = btn_food,
                       ["honor "] = btn_gongxun, ["item tech,"] = btn_tech, ["item tumulusNum,"] = btn_tumulus,
                       ["item contendTimes,"] = btn_kingdom_times, ["itemWT 19,"] = btn_refine_dan, ["itemWT "] = btn_refine_stone,
                       ["itemWT 20,"] = btn_quality, ["item lumber,"] = btn_wood, ["guide "] = btn_guide, ["setLv "] = btn_lv,
                   }
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input = GmMgr.args1:GetText()
            if input == "" then
                MessageInfo.ShowMsgError("请输入参数1")
            else
                if value ~= "itemWT " then
                    local order = value .. input
                    print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  oneargs ---->" .. order)
                    Network.Send_A("gmCommand", {command = order}, function() end)
                else
                    local _t = {15, 16, 17, 18}
                    for _, v in ipairs(_t) do
                        local order = value .. v .. "," .. input
                        Network.Send_A("gmCommand", {command = order}, function() end)
                    end
                end
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainProp()
    local btn_prop = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "prop/btn_prop")
    local btn_list = {["itemWT "] = btn_prop,}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input1 = GmMgr.args1:GetText()
            local input2 = GmMgr.args2:GetText()
            if input1 == "" or input2 == "" then
                MessageInfo.ShowMsgError("请输入参数1, 2")
            else
                local order = value .. input1 .. ',' .. input2
                print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  prop ---->" .. order)
                Network.Send_A("gmCommand", {command = order}, function() end)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainHero()
    local btn_all_hero = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "hero/btn_all_hero")
    local btn_one_hero = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "hero/btn_one_hero")
    local btn_list = {["allHero"] = btn_all_hero, ["item hero,"] = btn_one_hero,}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input1 = GmMgr.args1:GetText()
            local input2 = GmMgr.args2:GetText()
            if input1 == "" and value ~= "allHero" then
                MessageInfo.ShowMsgError("请输入参数1")
            else
                local order = value
                if value ~= "allHero" then
                    order = value .. input1
                end
                print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  hero ---->" .. order)
                Network.Send_A("gmCommand", {command = order}, function() end)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainEquip()
    local btn_all_equip = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "equip/btn_all_equip")
    local btn_one_equip = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "equip/btn_one_equip")
    local btn_list = {["allEquip"] = btn_all_equip, ["item equip,"] = btn_one_equip,}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input1 = GmMgr.args1:GetText()
            local input2 = GmMgr.args2:GetText()
            if (input1 == "" or input2 == "") and value ~= "allEquip" then
                MessageInfo.ShowMsgError("请输入参数1, 2")
            else
                local order = value
                if value ~= "allEquip" then
                    order = value .. input1 .. ',' .. input2
                end
                print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  equip ---->" .. order)
                Network.Send_A("gmCommand", {command = order}, function() end)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainTreasure()
    local btn_all_treasure = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "treasure/btn_all_treasure")
    local btn_exp_treasure = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "treasure/btn_exp_treasure")
    local btn_one_treasure = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "treasure/btn_one_treasure")
    local btn_list = {["allTreasure"] = btn_all_treasure, ["expTreasure"] = btn_exp_treasure, ["item treasure,"] = btn_one_treasure,}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input1 = GmMgr.args1:GetText()
            local input2 = GmMgr.args2:GetText()
            if input1 == "" and value == "item treasure," then
                MessageInfo.ShowMsgError("请输入参数1")
            else
                local order = value
                if value == "item treasure," then
                    order = value .. input1 .. ',' .. 1
                    PageMgr.OpenView("src.app.obtain_treasure.ObtainTreasureView", Common.Pack(tonumber(input1)))
                end
                print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  treasure ---->" .. order)
                Network.Send_A("gmCommand", {command = order}, function() end)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainNpc()
    local btn_npc = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "npc/btn_npc")
    local btn_chapter = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "prop/btn_chapter")
    local btn_boundlessdungeon = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "prop/btn_boundlessdungeon")
    local btn_list = {["addNpcToArea "] = btn_npc, ["passDungeons "] = btn_chapter, ["passEndless "] = btn_boundlessdungeon}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input1 = GmMgr.args1:GetText()
            local input2 = GmMgr.args2:GetText()
            local input3 = GmMgr.args3:GetText()
            if input1 == "" or input2 == "" then
                MessageInfo.ShowMsgError("请输入参数1, 2, 参数3可选")
            else
                local order = ""
                if "addNpcToArea " == value then
                    if input3 == "" then
                        order = value .. input1 .. ',' .. input2 
                    else
                        order = value .. input1 .. ',' .. input2 .. ',' .. input3
                    end
                elseif "passEndless " == value then
                    order = value .. input1 .. ' ' .. input2 
                else
                    order = value .. 2 .. ' ' .. input1 .. ' ' .. input2
                end
                print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  npc ---->" .. order)
                Network.Send_A("gmCommand", {command = order}, function() end)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainChest()
    local btn_chest = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "chest/btn_chest")
    local btn_city = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "chest/btn_city")
    local btn_list = {["honorLevel "] = btn_chest, ["changeOfficial "] = btn_city}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local input1 = GmMgr.args1:GetText()
            if input1 == "" then
                MessageInfo.ShowMsgError("请输入参数1")
            else
                local order = value .. input1
                print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  chest ---->" .. order)
                Network.Send_A("gmCommand", {command = order}, function() end)
            end
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainFight()
    local btn_city_fight = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "fight/btn_city_fight")
    local btn_barbarian = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "fight/btn_barbarian")
    local btn_open_outward = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "fight/btn_open_outward")
    local btn_open_tjxr = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "fight/btn_open_tjxr")
    local btn_close_task = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "fight/btn_close_task")
    local btn_list = {["nationTask 1"] = btn_city_fight, ["nationTask 3"] = btn_barbarian, ["nationTask 2"] = btn_open_outward, ["nationTask 4"] = btn_open_tjxr, ["closeNationTask"] = btn_close_task }
    for value, btn in pairs(btn_list) do
        local function Callback()
            local order = value
            print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  fight ---->" .. order)
            local args = GmMgr.args1:GetText()
            if tonumber(args) ~= 1000 then
                order = order .. " " .. args
            end
            Network.Send_A("gmCommand", {command = order}, function() end)
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainExpedition()
    local btn_shu = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "expedition/btn_shu")
    local btn_wu = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "expedition/btn_wu")
    local btn_wei = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "expedition/btn_wei")
    local btn_regist = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "expedition/regist")
    local btn_reopen = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "expedition/reopen")
    local btn_list = {["expedForce 2"] = btn_shu, ["expedForce 3"] = btn_wu, ["expedForce 1"] = btn_wei,
                        ["registArena"] = btn_regist, ["reOpenArena"] = btn_reopen}
    for value, btn in pairs(btn_list) do
        local function Callback()
            local order = value
            print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  Expedition ---->" .. order)
            Network.Send_A("gmCommand", {command = order}, function() end)
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainMilitaryOrders()
    local panel_orders = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "orders")
    for i = 0, panel_orders:GetChildNum()-1 do
        local btn = panel_orders:GetChildAt(i)
        local function Callback()
            local name = btn:GetNodeName()
            print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  MilitaryOrders ---->" .. "item token," .. name)
            Network.Send_A("gmCommand", {command = "item token," .. name}, function() end)
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
    end
end

function GmMgr.ObtainSimBattle()
    local btn = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "simBattle")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.EnterScene("BattleScene", Common.Pack(nil, nil, nil, BattleConstants.BattleType.Sim))
    end)
end
--pay 1110
function GmMgr.ObtainCharge( )
    local function Callback()
        local input1 = GmMgr.args1:GetText()
        local num = tonumber(input1)
        if input1 == "" or num <= 0 then
            MessageInfo.ShowMsgError("请正确输入参数1")
        else
            local order = "pay " .. input1
            print("LLLLLLLLLLLLLLLLLLLLLLLLLLLLLL  Charge ---->" .. order)
            Network.Send_A("gmCommand", {command = order}, function() end)
        end
    end
    local btn = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_charge")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Callback)
end

function GmMgr.ObtainBattleSimRun( )
    local btn = wolf.UnitUIMgr:GetUINode(GmMgr.panel_gmSys, "btn_battle_sim_run")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        Network.Send_A("test@smallMoniBattle1", {mode = tonumber(GmMgr.args1:GetText()), count = tonumber(GmMgr.args2:GetText())})
    end)
end
