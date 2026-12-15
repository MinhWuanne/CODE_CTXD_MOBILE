--版本管理:控制每个版本开启的功能
VersionMgr = VersionMgr or {} 

VersionMgr.FuncEnum = {
    YYDT    = 1, --"语音答题",
    ZDGJ    = 2, --"自动挂机",
    SPHJ    = 3, --"首批红将",
    EPHJ    = 4, --"二批红将",
    CSH     = 5, --"橙升红",
    JXL     = 6, --"将星录",
    SDJX    = 7, --"声东击西",
    SJXT    = 8, --"四季系统",
    LSYJ    = 9, --"乱世英杰",
    GGZJ    = 10,--"过关斩将",
    MINGGE  = 11,--"命格",
    JJXT    = 12,--"金将系统",
    SPJJ    = 13,--"三批金将",
    HZJ     = 14,--"红升金",
    WC      = 15,--"王朝",
    HJXT    = 16,--"红将系统",
    Platinum= 17,--"暗金将"
    BWDZ    = 18,--"宝物锻造"
    ZCSX    = 19,--"战车升10星",
    CFT     = 20,--"跨服1v1",
}
--VersionMgr.FuncEnum.WC

function VersionMgr.Init()
    --
    VersionMgr.list = {}
    for index,info in pairs(ConfigData.version) do
        VersionMgr.list[tonumber(info.id)] = false
    end
    --
    VersionMgr.configHero = Config.GetDataWithId("hero_recruitment", "id")
    VersionMgr.heros = {}
end

function VersionMgr.Start()
end

function VersionMgr.Over()
end

function VersionMgr.Free()
    VersionMgr.list = {}
    VersionMgr.heros = {}
end

function VersionMgr.InitVersionInfo(funclist)
    if funclist == nil or type(funclist) ~= "table" then
        MessageInfo.ShowMsgError("attention: the server version info error.")
        return   
    end

    for index,id in pairs(funclist) do
        VersionMgr.list[id] = true
    end
    -- 初始化投放武将列表
    VersionMgr.heros = {}
    for index,info in pairs(VersionMgr.configHero) do
        if VersionMgr.IsEnable(tonumber(info.version)) == true then
            VersionMgr.heros[tonumber(info.champ_id)] = true
        end
    end
    print("VersionMgr.InitVersionInfo(funclist)")
    print(funclist)

    if VersionMgr.IsEnable(VersionMgr.FuncEnum.ZCSX) then
        SanChariotStarLimit = 10
    else
        SanChariotStarLimit = 6
    end
end

--功能是否开启 funcId:int
function VersionMgr.IsEnable(funcId)
    if funcId == nil or tonumber(funcId) == nil then
        MessageInfo.ShowMsgError("attention: args funcId error.")
        return false  
    end
    return VersionMgr.list[funcId] == true
end

-- 武将是否开启投放 champId:武将标识
function VersionMgr.IsEnableHero(champId)
    if champId == nil or tonumber(champId) == nil then
        MessageInfo.ShowMsgError("attention: args champId error.")
        return false  
    end
    return VersionMgr.heros[tonumber(champId)] == true
end