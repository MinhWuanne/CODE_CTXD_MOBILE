JumpMgr = tableEx("JumpMgr",JumpMgr)

function JumpMgr.Init(  )
    JumpMgr.access_str_arr = require "src.app.common.utility.AccessString"
end

function JumpMgr.Free( )
    JumpMgr.access_str_arr = nil
end

local function AnalysisJumpStr( jumpStr )
    local access_str = JumpMgr.access_str_arr[jumpStr]
    access_str = access_str or jumpStr
    return access_str
end

function JumpMgr.GetAccessString( jumpStr )
    local access_str = AnalysisJumpStr( jumpStr )
    return clone(access_str)
end

function JumpMgr.Jump( jumpStr )

    local jumpStr = JumpMgr.GetAccessString( jumpStr )

    local jumpWithLv = string.split(jumpStr, ";")

    local array = string.split(jumpWithLv[1], ",")
    if nil ~= jumpWithLv[2] then
        if PlayerData.player_lv < tonumber(jumpWithLv[2]) then
            StoryMgr.Show(StoryMgr.LowLevel,function ()
                    PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.lv))
                end,true)
            return
        end
    end

    local dest = array[1]
    table.remove(array, 1)
    local params = array

    for i, param in pairs(params) do
        if param == "null" then
            params[i] = nil
        else
            params[i] = tonumber(param) or param
        end
    end

    if "Scene" == string.sub(dest, -5) then
        local name = string.gsub(dest, "Scene", "Mgr")

        local open,idx,top = PageMgr.IsMgrOpened(name)
        if open then
            if not top then
                PageMgr.BackToMgr(name, params)
            end

            if name == "CapitalMgr" then
                CapitalMgr.Intent(Common.Unpack(params))

            elseif name == "WorldMgr" then
                if "fog" == params[1] then
                    WFogMgr.LocateFogAtk()
                elseif "search" == params[1] then
                    
                elseif "SearchEnemyCity" == params[1] then
                    WCityMgr.SearchEnemyCity()
                end
            end
        else
            PageMgr.EnterScene(dest, params)
        end 
    
    else
--        if dest == "Fog" then
--            WFogMgr.LocateFogAtk()
--            return
--        end
        
        if dest == "StoreMgr" then
            local id = params[1]
            params[1] = nil
            -- id = 4007
            -- print("will jump 4007")
            StoreMgr.SetTargetItemId(id)
            PageMgr.OpenMgr(dest, params)
            
           --{Gold = 0,Equipment = 1,Treasure = 2, Honor = 8,TreasureRefining = 3,EquipmentRefining = 4,Official = 5}
        -- elseif dest == "SacrificeMgr" then
        --     local param = params[1]
        --     local types = {SacrificeMgr.prayTypes.Gold, SacrificeMgr.prayTypes.Equipment, SacrificeMgr.prayTypes.Treasure, SacrificeMgr.prayTypes.Honor, SacrificeMgr.prayTypes.TreasureRefining, SacrificeMgr.prayTypes.EquipmentRefining, SacrificeMgr.prayTypes.Official}
        --     local type = types[param + 1]
        --     PageMgr.OpenMgr(dest, {type})
        --     return
        -- elseif dest == "ChapterMgr" then
        --     PageMgr.OpenMgr(dest, Common.Pack(params[1], 0))

        elseif dest == "LevelTipView" then
            local level_control = require "src.app.fun_other.level_tip.LevelTipControl"
            level_control.OpenLevelTipView( )

        else 
            PageMgr.OpenMgr(dest, params)
        end
    end
end

