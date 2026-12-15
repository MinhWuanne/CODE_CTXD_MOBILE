AudioMgr = AudioMgr or {}

AudioMgr.bgmPath            = "Data/Sound/BGM/"
AudioMgr.soundPath          = "Data/Sound/SFX_CN/"
AudioMgr.winBgmSuffix       = ".mp3" -- window系统下音乐的后缀
AudioMgr.winSoundSuffix     = ".mp3" -- window系统下音效的后缀

AudioMgr.MusicType = 
{
    LoginBg     = "war",
    WorldBg     = "start",
    CapitalBg   = "city",
    BattleUI    = "play",
    OtherUI     = "city",
    BattleBg    = "fight",
    BattleWin   = "win",
    BattleLose  = "lose",
    CountryWar  = "war",
}
AudioMgr.current_music = nil        -- 当前正在播放的背景音乐
AudioMgr.previous_music = nil
AudioMgr.music_on = true            -- 默认开启声音
AudioMgr.sound_on = true            -- 默认开启音效
AudioMgr.has_paused = false         -- 是否暂停音乐播放
AudioMgr.idx_paused = 0             -- 记录音效恢复，层级

AudioMgr.UISound =                              -- UI音效
{
    Click               = "click",              -- 按钮点击
    Scroll              = "scrolls",            -- 卷轴打开
    Award               = "award",              -- 领奖界面
    Upgrade             = "upgrade",            -- 升级
    Box                 = "box",                -- 领取宝箱
    Strengthen          = "strengthen",         -- 强化按钮
    Fight               = "fight",              -- 战斗准备界面点击开始战斗
    BeginFight          = "beginFight",         -- 战斗内开始战斗
    SoldierUpQuality    = "soldierUpQuality",   -- 武将升品
    NewTask             = "newTask",            -- 新任务
    Lucky               = "lucky",              -- 幸运
    Lottery             = "lottery",            -- 酒馆抽将
    Item                = "item",               -- 单个道具出现
    Soldier             = "soldier",            -- 酒馆抽将
    Wrong               = "wrong",              -- 错误提示音
    Build               = "build",              -- 科技 主城建筑升级的时候
    Unlock              = "unlock",             -- 主城建筑解锁的时候
    Login               = "Duang",
    TeamUpgrade         = "team_upgrade",
    Equipment_Strength  = "equipment_strength", -- 装备强化
    treasure_obtain     = "treasure_obtain",    -- 获得宝物
    New_Section_Open    = "new_section_open",   -- 副本新章节开启
    Hero_Fate           = "hero_fate",          -- 宿命激活
    Battle_Prepare      = "battle_prepare",     -- 战斗准备
    Treasure_Strength   = "treasure_strength",  -- 宝物强化
    Grade_Promote       = "grade_promote",      -- 段位晋升
    Feats_Lottery_normal= "featlottery-normal", -- 开启功勋宝箱-滚轮音效
    Feats_Lottery_high  = "featlottery-high",   -- 开启功勋宝箱-指针到达的高潮音效
    New_hero_show       = "new_hero_show",      -- 武将特性
    FightPower_promote  = "fightpower_promote", -- 总战力提升
    Equip_Merge         = "equip_merge",        -- 装备合成
    Get_Resource        = "huodeziyuan",        -- 收集资源特效
    Country_wei         = "weiguo",             -- 选择国家（魏国）
    Country_shu         = "shuguo",             -- 选择国家（蜀国）
    Country_wu          = "wuguo",              -- 选择国家（吴国）
    Country_suiji       = "suiji",              -- 选择国家（随机）
    Activity_Lottery    = "activity_lottery",   -- 限时寻宝音效
}

AudioMgr.NPCSound =                             -- NPC音效
{
    MoveBuBing          = "moveBuBing",         -- 玩家部队移动
    MoveQiBing          = "moveQuBing",         -- 同上
    ConsCription        = "constription",       -- 募兵
    DieQiBing           = "dieQiBing",          -- 骑兵死亡
    DieNanBing          = "dieNanBing",         -- 男兵死亡
    DieNvBing           = "dieNvBing",          -- 女兵死亡
    DieCatapult         = "dieCatapult",        -- 霹雳车死亡
}

AudioMgr.AmbienceSound =                        -- 环境音效
{
    Fire                = "fire",               -- 世界城池被攻击
    Build               = "build",              -- 建筑和科技升级
    River               = "river",
    People              = "people",
    Forest              = "forest",
    Wind                = "wind",
    Birds               = "birds"
}

AudioMgr.FxSound =                              -- 技能音效
{
    BuBingAtk           = "bubingATK",          -- 步兵攻击
    QiBingAtk           = "qiBingATK",          -- 骑兵攻击
    GongBingAtk         = "gongBingAtk",        -- 弓箭射击
    Charge              = "charge",             -- 骑兵移动
    CatapultAtk         = "catapultATK",        -- 霹雳车攻击
    Begin1V1            = "begin1V1",           -- 触发单挑
    PersionVsPersion    = "1v1",                -- 单挑时武器碰撞
    BattleMacroAtt      = "gongChengZhan",      -- 单挑时武器碰撞
    Skill               = "skill",              -- 武将小招
}

AudioMgr.WorldSound     =                       -- 世界战斗音效
{
    Retreat             = "world-retreat",      -- 突进
    Dart                = "world-dart",         -- 撤退
    Move                = "world-move",         -- 移动
    Dupl                = "world-dupl",         -- 幻影
    ATK                 = "world-dupl",         -- 幻影
    FORCE               = "world_force"         -- 攻陷城池   
}


AudioMgr.bgSound =                              -- 背景音效
{

}

AudioMgr.voSound =                              -- 对话音效
{

}

function AudioMgr.Init()
    wolf.AudioMgr:GetInstance():Init()
    AudioMgr.has_paused = false
    AudioMgr.idx_paused = 0
    AudioMgr.sound_list = {}
    --
    if ClientLocalData.UserInfo.setting_music == "1" then
        AudioMgr.music_on = true
    else
        AudioMgr.music_on = false
    end
    if ClientLocalData.UserInfo.setting_sounds == "1" then
        AudioMgr.sound_on = true
    else
        AudioMgr.sound_on = false
    end
end

function AudioMgr.Free()
    --wolf.AudioMgr:GetInstance():Destory()
    AudioMgr.has_paused = false
    AudioMgr.idx_paused = 0
    AudioMgr.sound_list = {}
end

-- language_id 关联至 多语言
function AudioMgr.SetCurPath(language_id)
    -- <Translate ID="1" file="zh_CN.xml" />
    -- <Translate ID="2" file="zh_HK.ini" />
    -- <Translate ID="3" file="en_US.ini" />
    -- <Translate ID="4" file="zh_VN.ini" />
    -- <Translate ID="5" file="zh_KOR.ini" />
    -- <Translate ID="6" file="zh_IDN.ini" />
    if     language_id == 1 then
        AudioMgr.soundPath = "Data/Sound/SFX_CN/"
    elseif language_id == 2 then
        AudioMgr.soundPath = "Data/Sound/SFX_HK/"
    elseif language_id == 3 then
        AudioMgr.soundPath = "Data/Sound/SFX_CN/"
    elseif language_id == 4 then
        AudioMgr.soundPath = "Data/Sound/SFX_CN/"
    elseif language_id == 5 then
        AudioMgr.soundPath = "Data/Sound/SFX_KOR/"
    elseif language_id == 6 then
        AudioMgr.soundPath = "Data/Sound/SFX_IDN/"
    elseif language_id == 7 then
        AudioMgr.soundPath = "Data/Sound/SFX_IDEN/"
    elseif language_id == 8 then
        AudioMgr.soundPath = "Data/Sound/SFX_JP/"
    else
        AudioMgr.soundPath = "Data/Sound/SFX_CN/"
    end
end

function AudioMgr.AppPause()
    if false == AudioMgr.has_paused then
        wolf.AudioMgr:GetInstance():AppPause()
        AudioMgr.has_paused = true
    end

    AudioMgr.idx_paused = AudioMgr.idx_paused + 1
end

function AudioMgr.AppResume()
    AudioMgr.idx_paused = AudioMgr.idx_paused - 1

    if true == AudioMgr.has_paused and 0 >= AudioMgr.idx_paused then
        wolf.AudioMgr:GetInstance():AppResume()
        AudioMgr.has_paused = false
        AudioMgr.idx_paused = 0
    end
end

function AudioMgr.GetBgmSuffix()
    return AudioMgr.winBgmSuffix
end

function AudioMgr.GetBgmPath(musicName)
    return AudioMgr.bgmPath .. musicName .. AudioMgr.GetBgmSuffix()
end

function AudioMgr.GetSoundSuffix()
    return AudioMgr.winSoundSuffix
end

function AudioMgr.GetSoundPath(soundName)
    return AudioMgr.soundPath .. soundName .. AudioMgr.GetSoundSuffix()
end

--音乐相关API
function AudioMgr.PreloadMusic()
    -- TBD
end

--预加载音效
function AudioMgr.preloadSound(filename)
--    local soundName = AudioMgr.GetSoundPath(filename)
--    wolf.AudioMgr:GetInstance():PreloadAudio(soundName)
end

function AudioMgr.PlayMusic(musicType, isLoop --[[ isLoop = true ]])
    if AudioMgr.current_music == musicType then return end

    if isLoop == nil then isLoop = true end
    if isLoop == true then
        AudioMgr.previous_music = musicType
    end
    
    if false == AudioMgr.music_on then return end

    local musicName = AudioMgr.GetBgmPath(musicType)
    wolf.AudioMgr:GetInstance():PlayMusic(musicName, isLoop, true, 0.5)
    AudioMgr.current_music = musicType
end

function AudioMgr.StopMusic()
    if false == AudioMgr.music_on then return end

     wolf.AudioMgr:GetInstance():StopMusic()
     AudioMgr.current_music = nil
end

function AudioMgr.PauseMusic()
    if false == AudioMgr.music_on then return end

    wolf.AudioMgr:GetInstance():PauseMusic()
end

function AudioMgr.ResumeMusic()
    if false == AudioMgr.music_on or true == AudioMgr.has_paused then return end

    wolf.AudioMgr:GetInstance():ResumeMusic()
end

function AudioMgr.IsMusicPlaying()
    return AudioMgr.music_on
end

function AudioMgr.MusicOn(flag)
    if true == flag then
        AudioMgr.music_on = flag
        if nil ~= AudioMgr.previous_music then
            AudioMgr.PlayMusic(AudioMgr.previous_music)
        end
    else
        if nil ~= AudioMgr.current_music then
            AudioMgr.StopMusic()
        end
        AudioMgr.music_on = flag
    end
end

--音效相关API
function AudioMgr.PreloadSound()
    
end

function AudioMgr.PlaySound(soundName, isLoop --[[false]], isBattle --[[false]])
    if false == AudioMgr.sound_on then return end

    if nil == isLoop then isLoop = false end
    if nil == isBattle then isBattle = false end
    
    local need_play = false
    if isBattle then
        need_play = true
    else
        local time = os.clock()
        if AudioMgr.sound_list[soundName] == nil or (time - AudioMgr.sound_list[soundName]) > 0.5 then
            need_play = true
            AudioMgr.sound_list[soundName] = time
        end
    end

    if need_play then
        local fileName = AudioMgr.GetSoundPath(soundName)
        wolf.AudioMgr:GetInstance():PlaySoundEffect(fileName, isLoop)
    end
end

--UI音效的处理
function AudioMgr.PlayUISound(soundName)
    if false == AudioMgr.sound_on then return end

    if "ButtonSFX" == soundName or "TabSFX" == soundName then --通用音效的处理
        AudioMgr.PlaySound(AudioMgr.UISound.Click)
    else
        AudioMgr.PlaySound(AudioMgr.UISound[soundName]) --特殊音效的处理
    end
end

function AudioMgr.StopSound(soundName)
    if false == AudioMgr.sound_on then return end

    local fileName = AudioMgr.GetSoundPath(soundName)
    wolf.AudioMgr:GetInstance():StopSoundEffect(fileName)
end

function AudioMgr.StopAllSounds()
    wolf.AudioMgr:GetInstance():StopAllSound()
end

function AudioMgr.PauseSound(soundName)
    if false == AudioMgr.sound_on then return end

    wolf.AudioMgr:GetInstance():PauseSound(soundName)
end

function AudioMgr.PauseAllSounds()
    wolf.AudioMgr:GetInstance():PauseAllSound()
end

function AudioMgr.ResumeSound(soundName)
    if false == AudioMgr.sound_on then return end

    wolf.AudioMgr:GetInstance():ResumeSound(handler)
end

function AudioMgr.ResumeAllSounds(force)
    if not force and (false == AudioMgr.sound_on or true == AudioMgr.has_paused ) then return end

    wolf.AudioMgr:GetInstance():ResumeAllSound()
end

function AudioMgr.SoundOn(flag)
    AudioMgr.sound_on = flag
    if false == AudioMgr.sound_on then
        AudioMgr.StopAllSounds()
    end
end

--获取世界音效随机播放的Timer
function AudioMgr.GetWorldSoundPlayTimer()
    --世界音效
    local function AudioSoundRandomPlay()
        local random = math.random(1, 3)
        if 1 == random then
            AudioMgr.PlaySound(AudioMgr.AmbienceSound.River)
        elseif 2 == random then
            AudioMgr.PlaySound(AudioMgr.AmbienceSound.Forest)
        elseif 3 == random then
            AudioMgr.PlaySound(AudioMgr.AmbienceSound.Wind)
        end
    end
    --每俩分钟换一次
    return wolf.TimerMgr:GetInstance():CreateTimer(AudioSoundRandomPlay, 120, false)
end

