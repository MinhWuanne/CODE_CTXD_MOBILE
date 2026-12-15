--------------------------------------------------------------------------
-- chengzhijun 2016
-- for common
--------------------------------------------------------------------------

require "src.app.common.value.ValueConst"
require "src.app.common.value.ValueModify"
require "src.app.common.config.Config"
require "src.app.common.config.GameConfig"
require "src.app.common.config.AccountConfig"
require "src.app.common.config.DoActionConfig"
require "src.app.common.config.HeroConfig"
require "src.app.common.config.ChariotConfig"
require "src.app.common.config.StaticData"
require "src.app.common.data.PlayerData"
require "src.app.common.helper.UIbtn"
require "src.app.common.helper.UIicon"
require "src.app.common.helper.UIPic"
require "src.app.common.helper.UIbg"
require "src.app.common.helper.UICreature"
require "src.app.common.helper.UIRank"
require "src.app.common.helper.UIHelper"
require "src.app.common.helper.UIInfoTip"
require "src.app.common.helper.UITokenTip"
require "src.app.common.helper.UIBuffTip"
require "src.app.common.helper.UITab"
require "src.app.common.helper.UITitle"
require "src.app.common.helper.UIHeroCard"
require "src.app.common.helper.UIMeteor"
require "src.app.common.view.UIReward"
require "src.app.common.message.MessageBox"
require "src.app.common.message.MessageInfo"
require "src.app.common.utility.GmMgr"
require "src.app.common.utility.TouchEffect"
require "src.app.common.utility.TouchMgr"
--require "src.app.common.utility.Utils"
require "src.app.common.utility.Waiting"
require "src.app.common.utility.LuaEx"
require "src.app.common.utility.TipsMgr"
require "src.app.common.utility.RaceLampMgr"
require "src.app.common.utility.EventMgr"

--------------------------------------------------------------------------

ResourceSign = ResourceSign or {}
ResourceSign.diamond    = 1  -- 钻石
ResourceSign.gold       = 2  -- 金币
ResourceSign.exp        = 5  -- 经验
ResourceSign.food       = 16 -- 粮草
ResourceSign.lumber     = 34 -- 木材
ResourceSign.recruitCoin= 47 -- 招贤币

DialogSize = DialogSize or {}
DialogSize.S  = {h = 338, y = 274}
DialogSize.M  = {h = 513, y = 147}
DialogSize.L  = {h = 650, y = 41}
DialogSize.M2 = {h = 513, y = 80}

TitleType = TitleType or {}
TitleType.normal = 1 -- 普通
TitleType.sp     = 2 -- 特殊

DialogType = DialogType or {}
DialogType.huode = 1 -- 获得类
DialogType.tishi = 2 -- 提示类
DialogType.black = 3 -- 特殊类

DialogSign = DialogSign or {}
DialogSign.none         = 0 -- 无
DialogSign.store        = 1 -- 商店
DialogSign.capital      = 2 -- 主城
DialogSign.emperor      = 3 -- 皇城
DialogSign.townHall     = 4 -- 议政厅
DialogSign.technology   = 5 -- 科技
DialogSign.kindomBattle = 6 -- 三国争霸

DialogMoney = DialogMoney or {}
DialogMoney.gold    = 1 -- 金币
DialogMoney.diamond = 2 -- 钻石

RewardsState = RewardsState or {}
RewardsState.unavailable    = 0 -- 不能领取
RewardsState.available      = 1 -- 可领取
RewardsState.received       = 2 -- 已领取

ItemAccessType = ItemAccessType or {}
ItemAccessType.item         = 1
ItemAccessType.tech_point   = 2
ItemAccessType.lv           = 3
ItemAccessType.power        = 4

BtnType = BtnType or {}
BtnType.yellow = 1
BtnType.red    = 2
BtnType.blue   = 3

PicType = PicType or {}
PicType.card = 1
PicType.hero = 2

-- 获得玩家阵容信息类型
PlayerHeroInfoType = PlayerHeroInfoType or {}
PlayerHeroInfoType.NORMAL = 0         -- 本服
PlayerHeroInfoType.CROSS_ARENA = 1    -- 跨服擂台
PlayerHeroInfoType.SECRET_ARENA = 2   -- 地下竞技场

-- 回调函数返回这个值，则不关闭弹窗
DialogBox = DialogBox or {}
DialogBox.BTN_NOT_CLOSE = "btn_not_close"

--------------------------------------------------------------------------

Common = Common or {}

function Common.Init()
    EventMgr.Init()
    Config.Init()
    UIicon.Init()
    UIPic.Init()
    UIbg.Init()
    UICreature.Init()
    UIHelper.Init()
    UITitle.Init()
    MessageBox.Init()
    MessageInfo.Init()
    TipsMgr.Init()
    Waiting.Init()
    UIMeteor.Init()
    TouchEffect.Init()
    RaceLampMgr.Init()
end

function Common.Free()
    UIPic.Free()
    UIbg.Free()
    UICreature.Free()
    UIHelper.Free()
    UITitle.Free()
    MessageBox.Free()
    MessageInfo.Free()
    TipsMgr.Free()
    TouchEffect.Free()
    RaceLampMgr.Free()
    UIMeteor.Free()
    EventMgr.Free()
end

--------------------------------------------------------------------------

function Common.ScreenShake(time, y, x)
    Common.NodeShake(wolf.GameRoot:GetInstance():GetRootRenderLayerUI(), time, y, x)
end

function Common.NodeShake(node, time, y, x)
    if not node then return end
    if not y then y = 0 end
    if not x then x = 0 end
    node:RunAction(wolf.DoSequence:Create({
        wolf.DoEaseIn: Create(wolf.DoMoveBy:Create(time,     cc.p(-x,     -y)),     2), 
        wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(time,     cc.p( x,      y)),     2), 
        wolf.DoEaseIn: Create(wolf.DoMoveBy:Create(time,     cc.p(-x*0.5, -y*0.5)), 2), 
        wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(time*1.5, cc.p( x*0.5,  y*0.5)), 2)}))
end

--------------------------------------------------------------------------

function Common.DialogBox_num(num)
    if num then num = tostring(num) else num = "" end
    return string.format('<FONT "template"="new_zhanli" "size"="24">%s</FONT>', num)
end

function Common.DialogBox_pic(pic, num)
    if not pic or "number" ~= type(pic) then
        return ""
    end
    local fpath = UIicon.GetFile(pic)
    fpath = string.gsub(fpath, ".module", ".plist")
    local str = ""
    str = str .. string.format('<FRAME "file"=%s "scale"=%f>%s</FRAME>', fpath, UIicon.GetScale(pic, 30), UIicon.GetIcon(pic))
    str = str .. Common.DialogBox_num(num)
    return str
end

function Common.DialogBox_custom_pic(frame, pic,scale)
    if not pic then
        return ""
    end
    scale = scale or 1.0
    local str = ""
    str = string.format('<FRAME "file"=%s "scale"=%f>%s</FRAME>', frame, scale, pic)
    return str
end

function Common.DialogBox_Str(translate, ...)
    if not translate or "string" ~= type(translate) then
        return ""
    end
    --
    local text = wolf.TranslateMgr:GetInstance():GetText(translate)
    if string.find(text, "<FONT") then
        return text
    end
    --
    local list = {}
    --
    local pos  = 0
    while pos do
        local s = string.find(text, "#", pos+1)
        if s then
            table.insert(list, string.sub(text, pos+1, s-1))
            table.insert(list, "#")
        else
            table.insert(list, string.sub(text, pos+1, -1))
        end
        pos = s
    end
    --
    local ret = ""
    --
    local count = 0
    local args  = {...}
    for __, str in pairs(list) do
        if "#" == str then
            count = count + 1
            if count <= #args then
                if args[count] and "string" == type(args[count]) then
                    ret = ret .. args[count]
                end
            end
        else
            ret = ret .. string.format('<FONT "template"="new_common_24">%s</FONT>', str)
        end
    end
    --
    return ret
end

function Common.DialogBox_Str2(translate)
    if not translate or "string" ~= type(translate) then
        return ""
    end
    --
    local text = wolf.TranslateMgr:GetInstance():GetText(translate)
    if string.find(text, "<FONT") then
        return text
    end
    --
    return string.format('<FONT "template"="new_common2_24">%s</FONT>', text)
end

--------------------------------------------------------------------------

function Common.Pack(...)
    return args_pack(...)
end

function Common.Unpack(args)
    return args_unpack(args)
end
