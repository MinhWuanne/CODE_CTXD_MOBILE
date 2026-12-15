local TrackerMgrConstant = TrackerMgrConstant or {}
-- 自定义事件
local UserEventKey = {
    AppLaunch               = "AppLaunch",                  -- 游戏启动
    
    CheckUpdate             = "CheckUpdate",                -- 检查热更新
    BeginUpdate             = "BeginUpdate",                -- 开始热更新
    NoNeedUpdate            = "NoNeedUpdate",               -- 不需要热更新
    UpdateFileSize          = "UpdateFileSize",             -- 热更新文件大小
    HotUpdateComplete       = "HotUpdateComplete",          -- 热更新完成
    UpdateEnd               = "UpdateEnd",                  -- 热流程完成
    UpdateFailure           = "UpdateFailure",              -- 热更新失败
    LoadingResStart         = "LoadingResStart",            -- 开始加载资源
    LoadingResEnd           = "LoadingResEnd",              -- 加载资源结束

    SdkInit                 = "SdkInit",                    -- sdk初始化
    SdkCallLogin            = "SdkCallLogin",               -- sdk登录调用
    SdkLoginTimeOut         = "SdkLoginTimeOut",            -- sdk登录超时
    SdkLoginCancel          = "SdkLoginCancel",             -- sdk登录取消
    SdkSwitchAccount        = "SdkSwitchAccount",           -- sdk切换帐号
    SdkLogout               = "SdkLogout",                  -- Sdk登出
    SdkLoginSuccess         = "SdkLoginSuccess",            -- 用户登录成功
    SdkLoginFailure         = "SdkLoginFailure",            -- 用户登录失败
    
    ShowTermsService        = "ShowTermsService",           -- 显示服务条款
    TermsServiceOk          = "TermsServiceOk",             -- 接受服务条款

    ShowAnnouncement        = "ShowAnnouncement",           -- 显示公告
    AnnouncementOk          = "AnnouncementOk",             -- 读取公告
    GetLastLoginInfo        = "GetLastLoginInfo",           -- 获取上次登陆信息
    GetLastLoginInfoFail    = "GetLastLoginInfoFail",       -- 获取上次登陆信息失败
    GetServerList           = "GetServerList",              -- 开始获取服务器列表
    GetServerListSuccess    = "GetServerListSuccess",       -- 获取服务器列表成功
    GetServerListFailure    = "GetServerListFailure",       -- 获取服务器列表失败
    LoginGameSuccess        = "LoginGameSuccess",           -- 登录成功
    LoginGameFailure        = "LoginGameFailure",           -- 登录失败
    LoginButtonClick        = "LoginButtonClick",           -- 点击登陆按钮
    LoginProcess            = "LoginProcess",               -- 登陆进度条读条完成
    CreateRole              = "CreateRole",                 -- 创角
    ChangeRoleName          = "ChangeRoleName",             -- 海外版本取名
    GetRoleInfo             = "GetRoleInfo",                -- 获取角色信息
    
    EnterCountrySelect      = "EnterCountrySelect",         -- 选择国家
    CountrySelectWhat       = "CountrySelectWhat",          -- 选择了哪个国家

    StoryBattleError        = "StoryBattleError",           -- 剧情战斗异常
    
    EnterWorld              = "EnterWorld",                 -- 进入世界 Guide,Role

    GameResume              = "GameResume",                 -- 游戏恢复
    BuyComplete             = "BuyComplete",                -- 购买完成
    RoleUpGrade             = "RoleUpGrade",                -- 玩家升级
    RoleUpVIP               = "RoleUpVIP",                   -- 玩家升V
    LoginRole               = "LoginRole",                  -- 玩家登陆
    BuyPrepare              = "BuyPrepare",                 -- 准备充值

    ---------------------------------------------------------------------------------------
    StrengthOnce            = "StrengthOnce",               -- 强化一次
    StrengthMore            = "StrengthMore",               -- 强化多次

    ArenaEnter              = "ArenaEnter",                 -- 进入擂台界面
    ArenaRegist             = "ArenaRegist",                -- 擂台报名
    ArenaRacePreview        = "ArenaRacePreview",           -- 擂台战斗准备界面
    ArenaRewardDouble       = "ArenaRewardDouble",          -- 擂台奖励加成
    ArenaBattleEnter        = "ArenaBattleEnter",           -- 进入擂台战斗界面
    CrossArenaGuess         = "CrossArenaGuess",            -- 跨服擂台竞猜

    ClickShare              = "ClickShare",                 -- 显示分享
    ClickSavePicture        = "ClickSavePicture",           -- 点击保存图片
    ClickShareComfirm       = "ClickShareComfirm",          -- 点击分享图片
    ShareType               = "ShareType",                  -- 去分享
    ShareComplete           = "ShareComplete",              -- 分享成功

    BoundlessBattleBegin    = "BoundlessBattleBegin",       -- 进入乱世英杰的战斗
    BoundlessBattleEnd      = "BoundlessBattleEnd",         -- 通关乱世英杰的战斗

    GuideError              = "GuideError",                 -- 引导错误
    GuidePushTimeOut        = "GuidePushTimeOut",           -- 等待引导推送超时
    GuideWaitingTimeout     = "GuideWaitingTimeout",        -- 等待引导超时
    ShowOffTreasure         = "ShowOffTreasure",            -- 分享宝物
    
    Guide                   = "Guide",                      -- 新手引导
    FTUE                    = "FLUE",                       -- 首次体验
    GuideOver               = "GuideOver",                  -- 引导完成
    LoginDay                = "LoginDay",                   -- 登录天数
    PaySuccess              = "PaySuccess",                 -- 支付成功
    FirstPay                = "FirstPay",                   -- 首冲成功

    MoboOneInit             = "package_one_init",           -- 1.开启客户端的时候调用
    MoboOneBegin            = "package_one_begin",          -- 2.开始下载资源的时候调用
    MoboOneUnZip            = "package_one_unzip",          -- 3.完成 resource + unzip调用
    MoboOneFinish           = "package_one_finished",       -- 4.到了起名界面的时候调用
    MoboLv8Init             = "package_lv8_init",           -- 5.8级点击确认下载资源的时候调用
    MoboLv8Begin            = "package_lv8_begin",          -- 6.开始静默下载调用tracking函数
    MoboLv8Unzip            = "package_lv8_unzip",          -- 7.8级完成 resource + unzip 的时候调用
    MoboLv8Finish           = "package_lv8_finished",       -- 8.完成静默下载调用tracking函数.
    MoboDownError           = "exception",                  -- 9.下载异常.
    MoboRoleInfo            = "mobo_roleinfo",              -- 10.玩家信息同步

    HotUpdatePercent25      = "HotUpdatePercent25",       -- 下载到25%
    HotUpdatePercent50      = "HotUpdatePercent50",       -- 下载到50%
    HotUpdatePercent75      = "HotUpdatePercent75",       -- 下载到75%
    HotUpdatePercent100     = "HotUpdatePercent100",      -- 下载到100%
    HotUpdatePercentErr     = "HotUpdatePercentErr",    -- 下载到25%

    UnzipFilesStart         = "UnzipFilesStart",          --解压开始
    UnzipFilesFinish        = "UnzipFilesFinish",         --解压完成


    ---------------------------------sixwaves 新手教程监听--------------------------------
    FirstTimeUseExperice    = "FirstTimeUseExperice",       --首次体验统计
    FtueGuideStart          = 1000,                         --新手導引開始
    FtueGuideJump           = 1010,                         --跳過劇情
    FtueUserToken           = 1020,                         --使用徵召令
    FtueAtkHero             = 1030,                         --選擇呂布或關羽出戰
    FtueWatchWar            = 1040,                         --觀戰
    FtueDuel                = 1050,                         --突擊
    FtueLifeMode            = 1060,                         --選擇續命方式
    FtueSelectForce         = 1080,                         --選擇勢力
    FtueAtkFog1             = 1090,                         --攻擊迷霧1
    FtueUseSkill            = 1100,                         --使用技能
    FtueGetRwd              = 1110,                         --領取獎賞
    FtueGetHero             = 1130,                         --神將招賢
    FtueHeroOnline          = 1140,                         --武將上陣
    FtueHeroUpGrade         = 1150,                         --武將升級
    FtueHeroUpLv            = 1160,                         --武將突破
    FtueEquipStrong         = 1170,                         --裝備強化
    FtueUpgradeMainHome     = 1200,                         --升級主城
    FtueUpgradeNormalHome   = 1210,                         --升級民居
    FtueFinishForceGuide    = 1220,                         --強制教學結束
    FtueInActivity          = 1230,                         --首次進入「活動」
    FtueInNzsg              = 1240,                         --首次挑戰「逆轉三國」關卡
    FtueInHczb              = 1250,                         --首次挑戰「皇城爭霸」關卡
    FtueInBqz               = 1260,                         --首次挑戰「兵器塚」關卡
}

local UserEventId = {
    -- AppLaunch               = "10000",                  -- 游戏启动
    
    CheckUpdate             = "20001",                      -- 检查热更新
    BeginUpdate             = "20002",                      -- 开始热更新
    NoNeedUpdate            = "20003",                      -- 不需要热更新
    UpdateFileSize          = "20004",                      -- 热更新文件大小
    HotUpdateComplete       = "30001",                      -- 热更新完成
    UpdateEnd               = "10002",                      -- 热流程完成
    UpdateFailure           = "20005",                      -- 热更新失败
    LoadingResStart         = "10003",                      -- 开始加载资源
    LoadingResEnd           = "10004",                      -- 加载资源结束

    HotUpdatePercent25      = "10125",                     -- 热更下载到25%
    HotUpdatePercent50      = "10126",                     -- 热更下载到25%
    HotUpdatePercent75      = "10127",                     -- 热更下载到25%
    HotUpdatePercentErr     = "10128",                     -- 热更下载到25%

    SdkInit                 = "10005",                      -- sdk初始化
    SdkCallLogin            = "10006",                      -- sdk登录调用
    SdkLoginTimeOut         = "10007",                      -- sdk登录超时
    SdkLoginCancel          = "10008",                      -- sdk登录取消
    SdkSwitchAccount        = "10009",                      -- sdk切换帐号
    SdkLogout               = "10010",                      -- Sdk登出
    SdkLoginSuccess         = "10011",                      -- 用户登录成功
    SdkLoginFailure         = "10012",                      -- 用户登录失败
    
    ShowTermsService        = "30002",                      -- 显示服务条款
    TermsServiceOk          = "30003",                      -- 接受服务条款

    ShowAnnouncement        = "10013",                      -- 显示公告
    AnnouncementOk          = "10014",                      -- 读取公告
    GetLastLoginInfo        = "30004",                      -- 获取上次登陆信息
    GetLastLoginInfoFail    = "30005",                      -- 获取上次登陆信息失败
    GetServerList           = "10015",                      -- 开始获取服务器列表
    GetServerListSuccess    = "10016",                      -- 获取服务器列表成功
    GetServerListFailure    = "10017",                      -- 获取服务器列表失败
    LoginGameSuccess        = "10018",                      -- 登录成功
    LoginGameFailure        = "10019",                      -- 登录失败
    LoginButtonClick        = "30006",                      -- 点击登陆按钮

    CreateRole              = "40001",                      -- 创角
    
    EnterCountrySelect      = "10020",                      -- 选择国家
    CountrySelectWhat       = "10021",                      -- 选择了哪个国家

    StoryBattleError        = "30007",                      -- 剧情战斗异常
    
    EnterWorld              = "40002",                      -- 进入世界 Guide,Role

    ---------------------------------------------------------------------------------------
    StrengthOnce            = "40013",                      -- 强化一次
    StrengthMore            = "40014",                      -- 强化多次

    ArenaEnter              = "40003",                      -- 进入擂台界面
    ArenaRegist             = "40004",                      -- 擂台报名
    ArenaRacePreview        = "40005",                      -- 擂台战斗准备界面
    ArenaRewardDouble       = "40006",                      -- 擂台奖励加成
    ArenaBattleEnter        = "40007",                      -- 进入擂台战斗界面

    ClickShare              = "40008",                      -- 显示分享
    ClickSavePicture        = "40009",                      -- 点击保存图片
    ClickShareComfirm       = "40010",                      -- 点击分享图片
    ShareType               = "40011",                      -- 去分享
    ShareComplete           = "40012",                      -- 分享成功

    BoundlessBattleBegin    = "40015",                      -- 进入乱世英杰的战斗
    BoundlessBattleEnd      = "40016",                      -- 通关乱世英杰的战斗

    GuideError              = "40021",                      -- 引导错误
    GuidePushTimeOut        = "40022",                      -- 等待引导推送超时
    GuideWaitingTimeout     = "40023",                      -- 等待引导超时

    Guide                   = "50000",                      -- 新手引导+id

    ShowOffTreasure         = "60000"                       -- 分享宝物
}

-- 任务统计
local TrackerMissionState = {
    Begin = 1,
    Success = 2,
    Failure = 3,
}

--任务统计信息数据模板
local task_template_data = {
    state   = -1,
    id      = -1,
    name    = "",
    des     = "",
    reason  = ""
}

--事件名#版本号#渠道号#产品线#玩家号
--AppLaunch#0.0.8.0#111011#01#null(userid)
function TrackerMgrConstant.GetUserEventKeys( )
    return UserEventKey
end

function TrackerMgrConstant.GetUserEventIds( )
    return UserEventId
end

function TrackerMgrConstant.GetTrackerMissionStates( )
    return TrackerMissionState
end

function TrackerMgrConstant.GetTaskTemplateData( )
    local data = clone(task_template_data)
    return data
end

return TrackerMgrConstant