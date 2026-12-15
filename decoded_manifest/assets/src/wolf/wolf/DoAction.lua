
DoAction = DoAction or {}

--
-- {"节点名", 延迟时间(会影响该节点下所有动作(1)), 总时间(一套动作做完所需时间) }
-- {"ui", 0, 1 }
-- {延迟时间(2), {"动作名", 参数1, 参数2, ...} }
-- {0, {"Action", arg1, arg2, ...} }
--
-- (1): 一般大于等于0，表示独立计算开始时间；WAIT表示等待上个动作播完后开始播；SYNC表示和上个动作同时播；
-- (2): 一般大于等于0，表示从(1)时间之后多少开始；INIT表示立即开始，一般是些立即动作用于初始化；
--
--
-- DoAction.RunAction(ui_root, config, undo, funcs, names)
-- ui_root  根节点
-- config   配置表
-- undo     屏蔽表(配置表中按照节点依次数，包含在这里面的节点，直接略过不播放动作，但是会播放(2)为INIT的初始化动作)
-- funcs    回调表(依次替换FUNC)
-- names    更名表(依次替换NAME)
--
--
-- DoShow               显示
-- {"ui", 0, {"DoShow"} }
--
-- DoHide               隐藏
-- {"ui", 0, {"DoHide"} }
--
-- DoToggleVisibility   切换显示/隐藏
-- {"ui", 0, {"DoToggleVisibility"} }
--
-- DoPlaceTo            设置到坐标
-- {"ui", 0, {"DoPlaceTo", cc.p(100, 100)} }
--
-- DoPlaceBy            设置坐标变化
-- {"ui", 0, {"DoPlaceBy", cc.p(100, 100)} }
--
-- DoScaleInTo          缩放到某个值
--                      参数1:xy统一
-- {"ui", 0, {"DoScaleInTo", 0.5} }
--                      参数1:x, 参数2:y
-- {"ui", 0, {"DoScaleInTo", 0.5, 0.5} }
--
-- DoScaleInBy          缩放变化值
--                      参数1:xy统一(角度0~360)
-- {"ui", 0, {"DoScaleInBy", 0.5} }
--                      参数1:x, 参数2:y
-- {"ui", 0, {"DoScaleInBy", 0.5, 0.5} }
--
-- DoRotateInTo         旋转到某个值
--                      参数1:xy统一(角度0~360)
-- {"ui", 0, {"DoRotateInTo", 0.5} }
--                      参数1:x, 参数2:y
-- {"ui", 0, {"DoRotateInTo", 0.5, 0.5} }
--
-- DoRotateInBy         旋转变化值
--                      参数1:xy统一
-- {"ui", 0, {"DoRotateInBy", 0.5} }
--                      参数1:x, 参数2:y
-- {"ui", 0, {"DoRotateInBy", 0.5, 0.5} }
--
-- DoColor              设置颜色
-- {"ui", 0, {"DoColor", cc.c4b(100, 100, 100, 100)} }
--
-- DoAlpha              设置透明度
-- {"ui", 0, {"DoAlpha", 100} }
--
-- DoCallFunc           回调函数
-- {"ui", 0, {"DoCallFunc", func} }
--
--
-- DoDelayTime          延迟动作
--                      参数1:时间(秒)
-- {"ui", 0, {"DoDelayTime", 1.5} }
--
-- DoFadeTo             设置透明度至某个值
--                      参数1:时间(秒), 参数2:透明度(0~255)
-- {"ui", 0, {"DoFadeTo", 1.5, 200} }
--
-- DoFadeIn             设置透明度至不透明
--                      参数1:时间(秒)
-- {"ui", 0, {"DoFadeIn", 1.5} }
--
-- DoFadeOut            设置透明度至全透明
--                      参数1:时间(秒)
-- {"ui", 0, {"DoFadeOut", 1.5} }
--
-- DoTintTo             设置颜色至某个值
--                      参数1:时间(秒), 参数2:红(0~255), 参数3:绿, 参数4:蓝
-- {"ui", 0, {"DoTintTo", 1.5, 200, 200, 200} }
--
-- DoTintBy             设置颜色变化值
--                      参数1:时间(秒), 参数2:红(0~255), 参数3:绿, 参数4:蓝
-- {"ui", 0, {"DoTintBy", 1.5, 200, 200, 200} }
--
-- DoMoveBy             移动变化值
--                      参数1:时间(秒), 参数2:cc.p
-- {"ui", 0, {"DoMoveBy", 1.5, cc.p(100, 100)} }
--
-- DoMoveTo             移动到某个位置
--                      参数1:时间(秒), 参数2:cc.p
-- {"ui", 0, {"DoMoveTo", 1.5, cc.p(100, 100)} }
--
-- DoScaleTo            缩放到某个值
--                      参数1:时间(秒), 参数2:xy统一
-- {"ui", 0, {"DoScaleTo", 1.5, 0.5} }
--                      参数1:时间(秒), 参数2:x, 参数3:y
-- {"ui", 0, {"DoScaleTo", 1.5, 0.5, 0.5} }
--
-- DoScaleBy            缩放变化值
--                      参数1:时间(秒), 参数2:xy统一
-- {"ui", 0, {"DoScaleBy", 1.5, 0.5} }
--                      参数1:时间(秒), 参数2:x, 参数3:y
-- {"ui", 0, {"DoScaleBy", 1.5, 0.5, 0.5} }
--
-- DoRotateTo           旋转到某个值
--                      参数1:时间(秒), 参数2:xy统一(角度0~360)
-- {"ui", 0, {"DoRotateTo", 1.5, 0.5} }
--                      参数1:时间(秒), 参数2:x, 参数3:y
-- {"ui", 0, {"DoRotateTo", 1.5, 0.5, 0.5} }
--
-- DoRotateBy           旋转变化值
--                      参数1:时间(秒), 参数2:xy统一(角度0~360)
-- {"ui", 0, {"DoRotateBy", 1.5, 0.5} }
--                      参数1:时间(秒), 参数2:x, 参数3:y
-- {"ui", 0, {"DoRotateBy", 1.5, 0.5, 0.5} }
--
-- DoBezierBy           贝塞尔变化值
--                      参数1:时间(秒), 参数2:cc.p(end), 参数3:cc.p(control_1), 参数4:cc.p(control_2)
-- {"ui", 0, {"DoBezierBy", 1.5, cc.p(100, 100), cc.p(100, 100), cc.p(100, 100)} }
--
-- DoBezierTo           贝塞尔到某个值
--                      参数1:时间(秒), 参数2:cc.p(end), 参数3:cc.p(control_1), 参数4:cc.p(control_2)
-- {"ui", 0, {"DoBezierTo", 1.5, cc.p(100, 100), cc.p(100, 100), cc.p(100, 100)} }
--
--
-- DoSequence           动作队列，依次执行
--                      参数...:动作
-- {"ui", 0, {"DoSequence", {{"DoDelayTime", 1}, {"DoFadeIn", 1}}} }
--
-- DoSpawn              动作队列，同时执行
--                      参数...:动作
-- {"ui", 0, {"DoSpawn", {{"DoFadeIn", 1}, {"DoMoveTo", 1, cc.p(100, 100)}}} }
--
-- DoRepeat             重复动作
--                      参数1:动作, 参数2:次数
-- {"ui", 0, {"DoRepeat", {{"DoMoveBy", 1, cc.p(100, 100)}, 3}} }
--
-- DoRepeatForever      无限重复动作
--                      参数1:动作
-- {"ui", 0, {"DoRepeatForever", {{"DoMoveBy", 1, cc.p(100, 100)}}} }
--
--
-- DoEaseIn             由慢至快
--                      参数1:动作, 参数2:时间指数(rate)
-- {"ui", 0, {"DoEaseIn", {"DoMoveTo", 1.5, cc.p(100, 100)}, 1} }
--
-- DoEaseOut            由快至慢
--                      参数1:动作, 参数2:时间指数(rate)
-- {"ui", 0, {"DoEaseOut", {"DoMoveTo", 1.5, cc.p(100, 100)}, 1} }
--
-- DoEaseInOut          DoEaseIn&DoEaseOut
--                      参数1:动作, 参数2:时间指数(rate)
-- {"ui", 0, {"DoEaseInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}, 1} }
--
-- DoEaseExponentialIn  指数缓冲，由慢至快
--                      参数1:动作
-- {"ui", 0, {"DoEaseExponentialIn", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseExponentialOut 指数缓冲，由快至慢
--                      参数1:动作
-- {"ui", 0, {"DoEaseExponentialOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseExponentialInOut 指数缓冲
--                      参数1:动作
-- {"ui", 0, {"DoEaseExponentialInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseSineIn         赛因缓冲，由慢至快
--                      参数1:动作
-- {"ui", 0, {"DoEaseSineIn", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseSineOut        赛因缓冲，由快至慢
--                      参数1:动作
-- {"ui", 0, {"DoEaseSineOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseSineInOut      赛因缓冲
--                      参数1:动作
-- {"ui", 0, {"DoEaseSineInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseElasticIn      弹性缓冲，先弹
--                      参数1:动作
-- {"ui", 0, {"DoEaseElasticIn", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--                      参数1:动作, 参数2:period(默认0.3)
-- {"ui", 0, {"DoEaseElasticIn", {"DoMoveTo", 1.5, cc.p(100, 100)}, 1.5} }
--
-- DoEaseElasticOut     弹性缓冲，后弹
--                      参数1:动作
-- {"ui", 0, {"DoEaseElasticOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--                      参数1:动作, 参数2:period(默认0.3)
-- {"ui", 0, {"DoEaseElasticOut", {"DoMoveTo", 1.5, cc.p(100, 100)}, 1.5} }
--
-- DoEaseElasticInOut   弹性缓冲，前后弹
--                      参数1:动作
-- {"ui", 0, {"DoEaseElasticInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--                      参数1:动作, 参数2:period(默认0.3)
-- {"ui", 0, {"DoEaseElasticInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}, 1.5} }
--
-- DoEaseBounceIn       跳跃缓冲，先跳跃
--                      参数1:动作
-- {"ui", 0, {"DoEaseBounceIn", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseBounceOut      跳跃缓冲，后跳跃
--                      参数1:动作
-- {"ui", 0, {"DoEaseBounceOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseBounceInOut    跳跃缓冲，前后跳跃
--                      参数1:动作
-- {"ui", 0, {"DoEaseBounceInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseBackIn         回弹缓冲，先回弹
--                      参数1:动作
-- {"ui", 0, {"DoEaseBackIn", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseBackOut        回弹缓冲，后回弹
--                      参数1:动作
-- {"ui", 0, {"DoEaseBackOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--
-- DoEaseBackInOut      回弹缓冲，前后回弹
--                      参数1:动作
-- {"ui", 0, {"DoEaseBackInOut", {"DoMoveTo", 1.5, cc.p(100, 100)}} }
--

local POS   = "ui_pos"
local FUNC  = "ui_func"
local NAME  = "ui_name"
local WAIT  = -1
local SYNC  = -2
local INIT  = -1

local NODE  = nil
local DELAY = 0
local TIME  = 0
local COUNT = 0
local UNDO  = false
local FUNCS = {}
local NAMES = {}

function DoAction.RunAction(ui_root, config, undo, funcs, names)
--    print("-------------------------------")
--    print("DoAction.RunAction")
--    print(config)
--    print(undo)
--    print(funcs)
--    print(names)
--    print("-------------------------------")
    --
    if not ui_root then
        print("DoAction.RunAction ui_root is nil")
        return false
    end
    --
    NODE  = nil
    DELAY = 0
    TIME  = 0
    COUNT = 0
    UNDO  = false
    --
    FUNCS = {}
    if type(funcs) == "table" then
        FUNCS = clone(funcs)
    end
    --
    NAMES = {}
    if type(names) == "table" then
        NAMES = clone(names)
    end
    --
    for __, data in pairs(config) do
        local node = nil
        --
        if type(data[1]) == "string" then
            if "" == data[1] then
                NODE = ui_root
            elseif data[1] == NAME then
                local name = NAMES[1]
                table.remove(NAMES, 1)
                if type(name) == "string" then
                    NODE = wolf.UnitUIMgr:GetUINode(ui_root, name)
                else
                    NODE = nil
                    print("DoAction._Create UnPack name error")
                end
            else
                NODE = wolf.UnitUIMgr:GetUINode(ui_root, data[1])
            end
            if not NODE then
                print("DoAction.RunAction ui_node is nil: " .. data[1])
            else
                NODE:RemoveAllAction()
                --
                COUNT = COUNT+1
                --
                UNDO = false
                if type(undo) == "table" then
                    for __, index in pairs(undo) do
                        if index == COUNT then
                            UNDO = true
                            break
                        end
                    end
                end
                if not UNDO then
                    if type(data[2]) == "number" then
                        if data[2] >= 0 then
                            DELAY = data[2]
                        elseif data[2] == WAIT then
                            DELAY = DELAY + TIME
                        elseif data[2] == SYNC then
                            DELAY = DELAY
                        else
                            print("DoAction.RunAction data delay error")
                            DELAY = 0
                        end
                    else
                        print("DoAction.RunAction data delay error")
                        DELAY = 0
                    end
                    --
                    if type(data[3]) == "number" then
                        if data[3] >= 0 then
                            TIME = data[3]
                        else
                            print("DoAction.RunAction data time error")
                            TIME = 0
                        end
                    else
                        print("DoAction.RunAction data time error")
                        TIME = 0
                    end
                end
            end
        elseif type(data[1]) == "number" then
            if not NODE then
                print("DoAction.RunAction ui_node is nil")
            else
                local function Do(delay)
                    local node  = NODE
                    local anime = {""}
                    if type(data[2]) ~= "table" then
                        print("DoAction.RunAction Do anime is not tabel")
                        node = nil
                    else
                        anime = clone(data[2])
                        --
                        if delay > 0 then
                            anime = {"DoSequence", {"DoDelayTime", delay}, anime}
                        end
                    end
                    --
                    if node then
                        local tmp = anime[1]
                        table.remove(anime, 1)
                        local act = DoAction._Create(tmp, anime)
                        if act then
                            node:RunActionAP(act)
                        else
                            print("DoAction.RunAction Do DoAction.Create error")
                        end
                    end
                end
                --
                local function OVER()
                    local node = NODE
                    if node then
                        local tmp = anime[1]
                        table.remove(anime, 1)
                        local act = DoAction._Create(tmp, anime)
                        if act then
                            wolf.DoActionMgr:GetInstance():RemoveAction(act)
                        else
                            print("DoAction.RunAction OVER DoAction.Create error")
                        end
                    end
                end
                --
                if UNDO then
                    if data[1] < 0 then
                        Do(0)
                    else
                        OVER()
                    end
                else
                    local delay = 0
                    if data[1] >= 0 then
                        delay = DELAY + data[1]
                    end
                    Do(delay)
                end
            end
        else
            print("DoAction.RunAction data error")
        end
    end
    --
    return true
end

function DoAction._Create(_act, _arg)
--    print("-------------------------------")
--    print("DoAction._Create")
--    print(_act)
--    print(_arg)
--    print("-------------------------------")
    --
    if not _act then
        print("DoAction._Create act is nil")
        return false
    elseif type(_act) ~= "string" then
        print("DoAction._Create act is not string")
        return false
    end
    local act = _act
    --
    local arg = {}
    if not _arg then
        --
    elseif type(_arg) == "table"  then
        arg = _arg
    elseif type(_arg) == "number" then
        arg = {_arg}
    elseif type(_arg) == "string" then
        arg = {_arg}
    elseif type(_arg) == "function" then
        arg = {_arg}
    else
        --
    end
    --
    local function Create(value)
--        print("-------------------------------")
--        print("DoAction._Create Create")
--        print(value)
--        print("-------------------------------")
        --
        local args = {}
        for __, data in pairs(value) do
            if type(data) == "table" then
                if data.x and data.y or data.r and data.g and data.b then
                    table.insert(args, data)
                else
                    local tmp = clone(data)
                    table.remove(tmp, 1)
                    tmp = DoAction._Create(data[1], tmp)
                    if tmp then
                        table.insert(args, tmp)
                    else
                        for __, tmp in pairs(args) do
                            if type(tmp) == "userdata" then
                                wolf.DoActionMgr:GetInstance():RemoveAction(tmp)
                            end
                        end
                        print("DoAction._Create Create error")
                        return nil
                    end
                end
            elseif type(data) == "number" then
                table.insert(args, data)
            elseif type(data) == "string" then
                table.insert(args, data)
            elseif type(data) == "function" then
                table.insert(args, data)
            else
                --
            end
        end
        return args
    end
    --
    local function UnPack(value)
--        print("-------------------------------")
--        print("DoAction._Create UnPack")
--        print(value)
--        print("-------------------------------")
        --
        if type(value) == "table" then
            local tmp = {}
            for __, data in pairs(value) do
                if type(data) == "string" then
                    if data == POS then
                        if NODE then
                            table.insert(tmp, NODE:GetDataPos())
                        else
                            print("DoAction._Create UnPack ui_node is nil")
                            table.insert(tmp, cc.p(0, 0))
                        end
                    elseif data == FUNC then
                        local func = FUNCS[1]
                        table.remove(FUNCS, 1)
                        if type(func) == "function" then
                            table.insert(tmp, func)
                        else
                            print("DoAction._Create UnPack func error")
                            table.insert(tmp, function() end)
                        end
                    else
                        table.insert(tmp, data)
                    end
                else
                    table.insert(tmp, data)
                end
            end
            return unpack(tmp)
        else
            print("-------------------------------")
            print("DoAction._Create UnPack error")
            print(value)
            print("-------------------------------")
            return nil
        end
    end
    --
    if "" == act then
        print("DoAction._Create act is empty")
        return nil
    --
    elseif "DoShow" == act then
        return wolf.DoShow:Create()
    elseif "DoHide" == act then
        return wolf.DoHide:Create()
    elseif "DoToggleVisibility" == act then
        return wolf.DoToggleVisibility:Create()
    elseif "DoPlaceTo" == act then
        return wolf.DoPlaceTo:Create(UnPack(arg))
    elseif "DoPlaceBy" == act then
        return wolf.DoPlaceBy:Create(UnPack(arg))
    elseif "DoScaleInTo" == act then
        return wolf.DoScaleInTo:Create(UnPack(arg))
    elseif "DoScaleInBy" == act then
        return wolf.DoScaleInBy:Create(UnPack(arg))
    elseif "DoRotateInTo" == act then
        return wolf.DoRotateInTo:Create(UnPack(arg))
    elseif "DoRotateInBy" == act then
        return wolf.DoRotateInBy:Create(UnPack(arg))
    elseif "DoColor" == act then
        return wolf.DoColor:Create(arg)
    elseif "DoAlpha" == act then
        return wolf.DoAlpha:Create(UnPack(arg))
    elseif "DoCallFunc" == act then
        return wolf.DoCallFunc:Create(UnPack(arg))
    --
    elseif "DoDelayTime" == act then
        return wolf.DoDelayTime:Create(UnPack(arg))
    elseif "DoFadeTo" == act then
        return wolf.DoFadeTo:Create(UnPack(arg))
    elseif "DoFadeIn" == act then
        return wolf.DoFadeIn:Create(UnPack(arg))
    elseif "DoFadeOut" == act then
        return wolf.DoFadeOut:Create(UnPack(arg))
    elseif "DoTintTo" == act then
        return wolf.DoTintTo:Create(UnPack(arg))
    elseif "DoTintBy" == act then
        return wolf.DoTintBy:Create(UnPack(arg))
    elseif "DoMoveBy" == act then
        return wolf.DoMoveBy:Create(UnPack(arg))
    elseif "DoMoveTo" == act then
        return wolf.DoMoveTo:Create(UnPack(arg))
    elseif "DoScaleTo" == act then
        return wolf.DoScaleTo:Create(UnPack(arg))
    elseif "DoScaleBy" == act then
        return wolf.DoScaleBy:Create(UnPack(arg))
    elseif "DoRotateTo" == act then
        return wolf.DoRotateTo:Create(UnPack(arg))
    elseif "DoRotateBy" == act then
        return wolf.DoRotateBy:Create(UnPack(arg))
    elseif "DoBezierBy" == act then
        return wolf.DoBezierBy:Create(UnPack(arg))
    elseif "DoBezierTo" == act then
        return wolf.DoBezierTo:Create(UnPack(arg))
    --
    elseif "DoSequence" == act then
        return wolf.DoSequence:Create(UnPack(Create(arg)))
    elseif "DoSpawn" == act then
        return wolf.DoSpawn:Create(UnPack(Create(arg)))
    elseif "DoRepeat" == act then
        return wolf.DoRepeat:Create(UnPack(Create(arg)))
    elseif "DoRepeatForever" == act then
        return wolf.DoRepeatForever:Create(UnPack(Create(arg)))
    --
    elseif "DoEaseIn" == act then
        return wolf.DoEaseIn:Create(UnPack(Create(arg)))
    elseif "DoEaseOut" == act then
        return wolf.DoEaseOut:Create(UnPack(Create(arg)))
    elseif "DoEaseInOut" == act then
        return wolf.DoEaseInOut:Create(UnPack(Create(arg)))
    elseif "DoEaseExponentialIn" == act then
        return wolf.DoEaseExponentialIn:Create(UnPack(Create(arg)))
    elseif "DoEaseExponentialOut" == act then
        return wolf.DoEaseExponentialOut:Create(UnPack(Create(arg)))
    elseif "DoEaseExponentialInOut" == act then
        return wolf.DoEaseExponentialInOut:Create(UnPack(Create(arg)))
    elseif "DoEaseSineIn" == act then
        return wolf.DoEaseSineIn:Create(UnPack(Create(arg)))
    elseif "DoEaseSineOut" == act then
        return wolf.DoEaseSineOut:Create(UnPack(Create(arg)))
    elseif "DoEaseSineInOut" == act then
        return wolf.DoEaseSineInOut:Create(UnPack(Create(arg)))
    elseif "DoEaseElasticIn" == act then
        return wolf.DoEaseElasticIn:Create(UnPack(Create(arg)))
    elseif "DoEaseElasticOut" == act then
        return wolf.DoEaseElasticOut:Create(UnPack(Create(arg)))
    elseif "DoEaseElasticInOut" == act then
        return wolf.DoEaseElasticInOut:Create(UnPack(Create(arg)))
    elseif "DoEaseBounceIn" == act then
        return wolf.DoEaseBounceIn:Create(UnPack(Create(arg)))
    elseif "DoEaseBounceOut" == act then
        return wolf.DoEaseBounceOut:Create(UnPack(Create(arg)))
    elseif "DoEaseBounceInOut" == act then
        return wolf.DoEaseBounceInOut:Create(UnPack(Create(arg)))
    elseif "DoEaseBackIn" == act then
        return wolf.DoEaseBackIn:Create(UnPack(Create(arg)))
    elseif "DoEaseBackOut" == act then
        return wolf.DoEaseBackOut:Create(UnPack(Create(arg)))
    elseif "DoEaseBackInOut" == act then
        return wolf.DoEaseBackInOut:Create(UnPack(Create(arg)))
    --
    else
        print("DoAction._Create act is unknown: " .. act)
        return nil
    end
    --
    print("DoAction._Create act error: " .. act)
    return nil
end
