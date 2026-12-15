--季节变化
WJjbhMgr = WJjbhMgr or {}
WJjbhMgr.__name = "WJjbhMgr"

function WJjbhMgr.Init()
    WJjbhMgr.enable = false
    WJjbhMgr.curssn = WTag.SEASON_NONE
end

function WJjbhMgr.Free()
    WJjbhMgr.enable = false
    WJjbhMgr.ClearGarBage()
    WJjbhMgr.curssn = WTag.SEASON_NONE
end

function WJjbhMgr.Start()
end

function WJjbhMgr.Over()
    WJjbhMgr.ClearGarBage()
end

function WJjbhMgr.InitJjbhSeason(data)
    WJjbhMgr.marklist1  = {}

    if data == nil then
        WJjbhMgr.curssn = WTag.SEASON_NONE
        return 
    end
    WJjbhMgr.curssn = data.seasonType
    WJjbhMgr.reason = data
end

function WJjbhMgr.InitJjbhList()
    WJjbhMgr.enable = VersionMgr.IsEnable(VersionMgr.FuncEnum.SJXT)
    if WJjbhMgr.enable == false then return end

    if WJjbhMgr.reason ~= nil then
        WJjbhMgr.PushChange(WJjbhMgr.reason)
    end
end

function WJjbhMgr.PushChange(data)
    if WJjbhMgr.enable == false then return end

    WJjbhMgr.ClearGarBage()

    if data == nil then
        WJjbhMgr.curssn = WTag.SEASON_NONE
        WJjbhMgr.lefttm = 0
        WJjbhMgr.isshow = false
        MainUI.SetSeasonIcon(WJjbhMgr.curssn)
        return 
    end

    WJjbhMgr.curssn = data.seasonType
    WJjbhMgr.lefttm = data.leftTime
    WJjbhMgr.isshow = data.isShow 
    WJjbhMgr.tnladd = false

    if WJjbhMgr.reason == nil then
        WJjbhMgr.reason = {}
    end
    WJjbhMgr.reason.seasonType = data.seasonType

    local arealist = WCityMgr.GetCityList()
    local nationLv = WNTaskMgr.GetNationLevel(PlayerData.force)
    for k,warea in pairs(arealist) do
        --由于去除冬季效果，所以前端判断也一样去除
        if false then --warea.data.type <= WTag.TERRAIN_GQ2 and warea.data.type > WTag.TERRAIN_ZC and WJjbhMgr.curssn == WTag.SEASON_WINTER
            WJjbhMgr.marklist1[warea.data.id] = warea.data.pos
            WTipMgr.DelUITipByTp(WTag.TOKEN_FHL)
            warea:ReturnMbq()
            warea:SetForceVisible(false)
        elseif warea.data.type == WTag.TERRAIN_AD and WJjbhMgr.curssn == WTag.SEASON_SUMMER then
            WTnlMgr.AddBRoadUI(warea.data.id)
        end
        if WJjbhMgr.curssn ~= WTag.SEASON_WINTER then
            warea:FreshFHLTip(nationLv)
            warea:SetForceVisible(true)
        end
    end

    ChatMgr.SetPublicTrumpetAvailable(WJjbhMgr.curssn == WTag.SEASON_SPRING)
    MainUI.SetSeasonIcon(WJjbhMgr.curssn)

    if WJjbhMgr.isshow == true then
        PageMgr.OpenView("src.app.worldbase.view.WJjbhView")
    end
end

function WJjbhMgr.ClearGarBage()
    if WJjbhMgr.enable == false then return end

    WRuinsMgr.ClearGarBage()
    WTnlMgr.FreeList()
    WJjbhMgr.marklist1 = {}

    WJjbhMgr.lefttm = 0
    WJjbhMgr.isshow = false
    WJjbhMgr.tnladd = false
end

function WJjbhMgr.IsEnable()
    return WJjbhMgr.enable
end

function WJjbhMgr.GetSeason()
    return WJjbhMgr.curssn
end

function WJjbhMgr.IsShow()
    return WJjbhMgr.isshow
end

function WJjbhMgr.SetShow(state)
    WJjbhMgr.isshow = state
end

function WJjbhMgr.IsInWinter()
    return WJjbhMgr.curssn == WTag.SEASON_WINTER
end

function WJjbhMgr.InitMarkList2(parent)
    if WJjbhMgr.enable == false then return end

    WJjbhMgr.parent = parent
    WJjbhMgr.marklist2 = {}

    if WJjbhMgr.marklist1 ~= nil then
        for areaId,wldpos in pairs(WJjbhMgr.marklist1) do
            WJjbhMgr.HandleMarkList2(areaId,wldpos)
        end
    end
end

function WJjbhMgr.FreeMarkList2()
    if WJjbhMgr.enable == false then return end

    WJjbhMgr.parent = nil
    if WJjbhMgr.marklist2 ~= nil then
        for k,model in pairs(WJjbhMgr.marklist2) do
            model.Free()
        end
        WJjbhMgr.marklist2 = {}
    end
end

function WJjbhMgr.HandleMarkList2(areaId,pos)
    if WJjbhMgr.enable == false then return end

    local function NewMark()
        local model = {}
        model.areaId = areaId

        model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_map_ruins", true)
        model.rtview:NotReleaseByParent()

        local pos1 = cc.p(pos.x/WCoe.MAP_BIG_MID.x-20,pos.y/WCoe.MAP_BIG_MID.y)
        model.rtview:SetLocalPos(pos1)
        WJjbhMgr.parent:AddChild(model.rtview)

        model.Free = function ()
            if model.rtview ~= nil then
                model.rtview:UnActive()
                model.rtview = nil
            end
            if WJjbhMgr.marklist2[model.areaId] ~= nil then
                WJjbhMgr.marklist2[model.areaId] = nil
            end
        end
        return model
    end 
    if WJjbhMgr.parent ~= nil and WJjbhMgr.marklist2 ~= nil then
        WJjbhMgr.marklist2[areaId] = NewMark()
    end
end

function WJjbhMgr.IsHaveReason()
    return WJjbhMgr.curssn ~= WTag.SEASON_NONE and WJjbhMgr.enable
end

function WJjbhMgr.IsSummer()
    return WJjbhMgr.curssn == WTag.SEASON_SUMMER and WJjbhMgr.enable
end
-- function WJjbhMgr.HandleMarkList1(areaId,pos)
--     local function NewMark()
--         local model  = {}
--         model.areaId = areaId
--         model.wldpos = pos

--         model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_map_ruins", true)
--         model.rtview:NotReleaseByParent()
--         model.rtview:SetLocalScale(cc.p(0.7,0.65))
      
--         local pos1 = cc.p(pos.x/WCoe.MAP_BIG_SML.x,pos.y/WCoe.MAP_BIG_SML.y)
--         model.rtview:SetLocalPos(cc.pAdd(pos1,cc.p(-14,0)))
--         WMiniMgr.FXCC_VIEW:AddChild(model.rtview)

--         model.Free = function()
--             if model.rtview ~= nil then
--                 model.rtview:UnActive()
--                 model.rtview = nil
--             end
--             if WJjbhMgr.marklist1[model.areaId] ~= nil then
--                 WJjbhMgr.marklist1[model.areaId] = nil
--             end
--         end
--         return model
--     end
--     WJjbhMgr.marklist1[areaId] = NewMark()
-- end