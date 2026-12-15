
TouchEffect = TouchEffect or {}

function TouchEffect.Init()
    print('TouchEffect.Init')
    --
    TouchEffect.ROOT = display.newNode()
    display.getRootTop():AddChild(TouchEffect.ROOT)
end

function TouchEffect.Free()
    print('TouchEffect.Free')
    --
    TouchEffect.ROOT = nil
end

function TouchEffect.Clear()
    TouchEffect.ROOT:ClearChild()
end

function TouchEffect.Touch(x, y)
    local effect = display.newDragonBones()
    effect:SetFileInfo("Data/Art/DragonBones/shubiaodianji/shubiaodianji.xml")
    effect:SetResData("export/shubiaodianji/shubiaodianji")
    effect:SetLocalScale(wolf.SystemData:GetScaleMin())
    effect:SetLocalRotate(math.random()*360)
    effect:SetWorldPos(cc.p(x, y))
    --
    TouchEffect.ROOT:AddChild(effect)
    --
    local function Over(evt_data)
        effect:UnActive()
    end
    effect:AddEventLua(Evt.Evt_Core_DB_COMPLETE, Over)
    effect:Play()
end

function TouchEffect.TouchRipple(x, y)
    if EffectType.none == wolf.GameRoot:GetInstance():GetEffectType() then
        wolf.GameRoot:GetInstance():MakeRippleImg(1.2, 8, 4, 10, 40)
    end
    if EffectType.ripple_img == wolf.GameRoot:GetInstance():GetEffectType() then
        wolf.GameRoot:GetInstance():TouchRippleImg(cc.p(x, y), 512, 8)
    end
end

---------------------------------------------------------------

local _touch_func = {}
_touch_func[Touch.press]   = {}
_touch_func[Touch.release] = {}
_touch_func[Touch.move]    = {}
_touch_func[Touch.cancel]  = {}

function TouchEffect.AddTouchFunc(state, name, func)
    _touch_func[state][name] = func
end

function TouchEffect.RemoveTouchFunc(state, name)
    _touch_func[state][name] = nil
end

function TouchEffect.TouchFunc(state, x, y)
    for name,func in pairs(_touch_func[state]) do
        func(x, y)
    end
end
