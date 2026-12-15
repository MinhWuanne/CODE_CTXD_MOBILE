
UITitle = UITitle or {}

---------------------------------------------------------------

local function __ChangeResLabelAnchorPoint()
    local res_names = {"food", "gold", "diamond", "lumber"}
    local label = nil
    local pos   = nil
    local size  = nil
    for i=1,#res_names do
        label = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/" .. res_names[i] .. "/num")
        size  = label:GetSize()
        pos   = label:GetLocalPos()
        label:SetAnchorPoint(cc.p(0.5, 0.5))
        label:SetLocalPos(cc.p(pos.x + size.x / 2, pos.y + size.y / 2))
        local icon = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/" .. res_names[i] .. "/icon")
            or wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/" .. res_names[i] .. "/img")
        if icon then
            local ip = icon:GetLocalPos()
            if ip then
                icon:SetLocalPos(cc.p(ip.x - 4, ip.y))
            end
        end
    end
end

---------------------------------------------------------------

function UITitle.Init()
    UITitle.ui_title = wolf.UnitUIMgr:CreateUITemplate("common_title_title")
    UITitle.ui_mid_2 = wolf.UnitUIMgr:CreateUITemplate("common_title_mid_2")
    UITitle.ui_back  = wolf.UnitUIMgr:CreateUITemplate("common_title_back")
    UITitle.ui_coin  = wolf.UnitUIMgr:CreateUITemplate("common_title_coin")
    UITitle.ui_bg    = wolf.UnitUIMgr:CreateUITemplate("common_title_bg")
    UITitle.ui_bg_2  = wolf.UnitUIMgr:CreateUITemplate("common_title_bg_2")
    UITitle.ui_auto  = wolf.UnitUIMgr:CreateUITemplate("common_ui_auto")
    --
    UITitle.ui_title:NotReleaseByParent();
    UITitle.ui_mid_2:NotReleaseByParent();
    UITitle.ui_back:NotReleaseByParent();
    UITitle.ui_coin:NotReleaseByParent();
    UITitle.ui_bg:NotReleaseByParent();
    UITitle.ui_bg_2:NotReleaseByParent();
    UITitle.ui_auto:NotReleaseByParent();
    --
    UITitle.pagelist = {}
    __ChangeResLabelAnchorPoint()
end

function UITitle.Free()
    if UITitle.ui_title then
        UITitle.ui_title:UnActive()
        UITitle.ui_title = nil
    end
    if UITitle.ui_mid_2 then
        UITitle.ui_mid_2:UnActive()
        UITitle.ui_mid_2 = nil
    end
    if UITitle.ui_back then
        UITitle.ui_back:UnActive()
        UITitle.ui_back = nil
    end
    if UITitle.ui_coin then
        UITitle.ui_coin:UnActive()
        UITitle.ui_coin = nil
    end
    if UITitle.ui_bg then
        UITitle.ui_bg:UnActive()
        UITitle.ui_bg = nil
    end
    if UITitle.ui_bg_2 then
        UITitle.ui_bg_2:UnActive()
        UITitle.ui_bg_2 = nil
    end
    if UITitle.ui_auto then
        UITitle.ui_auto:UnActive()
        UITitle.ui_auto = nil
    end
end

function UITitle.Start()

end

function UITitle.Over()

end

function UITitle.InitValueModify()
    local food          = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/food/num")
    local gold          = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/gold/num")
    local diamond       = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/diamond/num")
    local lumber        = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/lumber/num")
    local celeration    = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/celeration/num")
    local banquet       = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/banquet/num")
    --
    local function FormatNum(ui, num)
        local str = Utils.GetValueStr(num)
        ui:SetTextStr(str)
    end
    local function FoodModify()
        if food.numValue then
            Utils.PlayNumChangeAction(food, nil, tonumber(ValueModify.GetValue(ValueModify.type.food)))
        else
            FormatNum(food, tonumber(ValueModify.GetValue(ValueModify.type.food)))
        end
    end
    local function GoldModify()
        if gold.numValue then
            Utils.PlayNumChangeAction(gold, nil, tonumber(ValueModify.GetValue(ValueModify.type.gold)))
        else
            FormatNum(gold, tonumber(ValueModify.GetValue(ValueModify.type.gold)))
        end
    end
    local function DiamondModify()
        if diamond.numValue then
            Utils.PlayNumChangeAction(diamond, nil, tonumber(ValueModify.GetValue(ValueModify.type.diamond)), nil, nil, nil, true)
        else
            local str = Utils.GetSPValueStr(ValueModify.GetValue(ValueModify.type.diamond))
            diamond:SetTextStr(str)
        end
    end
    local function LumberModify()
        if lumber.numValue and lumber:IsVisible() then
            Utils.PlayNumChangeAction(lumber, nil, tonumber(ValueModify.GetValue(ValueModify.type.lumber)))
        else
            FormatNum(lumber, tonumber(ValueModify.GetValue(ValueModify.type.lumber)))
        end
    end
    local function CelerationModify()
        if celeration.numValue then
            Utils.PlayNumChangeAction(celeration, nil, tonumber(ValueModify.GetValue(ValueModify.type.celerationBi)), nil, nil, nil, true)
        else
            local str = Utils.GetSPValueStr(ValueModify.GetValue(ValueModify.type.celerationBi))
            celeration:SetTextStr(str)
        end
    end
    local function BanquetModify()
        if banquet.numValue and banquet:IsVisible() then
            Utils.PlayNumChangeAction(banquet, nil, tonumber(ValueModify.GetValue(ValueModify.type.banquetBi)))
        else
            FormatNum(banquet, tonumber(ValueModify.GetValue(ValueModify.type.banquetBi)))
        end
    end
    --
    ValueModify.AddEventListen(ValueModify.type.food, FoodModify)
    ValueModify.AddEventListen(ValueModify.type.gold, GoldModify)
    ValueModify.AddEventListen(ValueModify.type.diamond, DiamondModify)
    ValueModify.AddEventListen(ValueModify.type.lumber, LumberModify)
    ValueModify.AddEventListen(ValueModify.type.celerationBi, CelerationModify)
    ValueModify.AddEventListen(ValueModify.type.banquetBi, BanquetModify)

    --
    FoodModify()
    food.numValue = ValueModify.GetValue(ValueModify.type.food)
    GoldModify()
    gold.numValue = ValueModify.GetValue(ValueModify.type.gold)
    DiamondModify()
    diamond.numValue = ValueModify.GetValue(ValueModify.type.diamond)
    LumberModify()
    lumber.numValue = ValueModify.GetValue(ValueModify.type.lumber)
    CelerationModify()
    celeration.numValue = ValueModify.GetValue(ValueModify.type.celerationBi)
    BanquetModify()
    banquet.numValue = ValueModify.GetValue(ValueModify.type.banquetBi)
    --
    local function BuyGold()
        if not UnLockMgr.GetUnLockStateMsg(UnLock.JSJB) then return end
        local mgr_name = PageMgr.GetCurMgrName()
        if mgr_name then
            if mgr_name == "SacrificeMgr" then
                return
            elseif mgr_name == "ChargeMgr" then
                PageMgr.CloseStackMgr("ChargeMgr")
            end
            PageMgr.OpenMgr("SacrificeMgr",{0})
        end
    end
    local gold_buy = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/gold/buy")
    gold_buy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BuyGold)
    --
    local function BuyDiamond()
        local mgr_name = PageMgr.GetCurMgrName()
        if mgr_name then
            if mgr_name == "ChargeMgr" then
                return
            -- elseif mgr_name == "SacrificeMgr" then
            --     PageMgr.CloseStackMgr("SacrificeMgr")
            end
            PageMgr.OpenMgr("ChargeMgr")
        end
    end
    local diamond_buy = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/diamond/buy")
    diamond_buy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BuyDiamond)
end

---------------------------------------------------------------

local function __HideTitleUI()
    UITitle.ui_title:LeaveParent()
    UITitle.ui_mid_2:LeaveParent()
    UITitle.ui_back:LeaveParent()
    UITitle.ui_coin:LeaveParent()
    UITitle.ui_bg:LeaveParent()
    UITitle.ui_bg_2:LeaveParent()
    UITitle.ui_auto:LeaveParent()
end

local function __TitleUI(root, index, mode)
    if not mode then mode = 1 end
    --
    if not root then
        print("__TitleUI not root")
        return
    end
    --
    __HideTitleUI()
    --
    local num = root:GetChildNum()
    num = num - index
    --
    if 1 == mode then
        root:AddChildAt(UITitle.ui_title, num)
        root:AddChildAt(UITitle.ui_back,  num)
        root:AddChildAt(UITitle.ui_coin,  num)
        root:AddChildAt(UITitle.ui_bg,    num)
    elseif 2 == mode then
        root:AddChildAt(UITitle.ui_title, num)
        root:AddChildAt(UITitle.ui_mid_2, num)
        root:AddChildAt(UITitle.ui_back,  num)
        root:AddChildAt(UITitle.ui_bg_2,  num)
    elseif 3 == mode then
        root:AddChildAt(UITitle.ui_back,  num)
    elseif 4 == mode then
        root:AddChildAt(UITitle.ui_back,  num)
        root:AddChildAt(UITitle.ui_mid_2,  num)
    end
    --
    root:AddChildAt(UITitle.ui_auto,  0)
    --
    wolf.UnitUIMgr:GetUINode(UITitle.ui_auto, "bg"):Show()
end

local function __SetTitleUI(ui_file, index, mode)
    if not ui_file or not index then
        return
    end
    if "string" ~= type(ui_file) or "number" ~= type(index) then
        print("SetTitleUI ui_file not string or index not number")
        return
    end
    local root = wolf.UnitUIMgr:GetInstance():GetBG("Data/Art/Layout/" .. ui_file)
    if not root then
        print("SetTitleUI " .. ui_file .. " not load")
        return
    end
    root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/" .. ui_file, false)
    __TitleUI(root, index, mode)
end

local function __SetTitleName(name, mode)
    if not mode then mode = 1 end
    --
    local title_1 = wolf.UnitUIMgr:GetUINode(UITitle.ui_title, "root/name")
    local title_2 = wolf.UnitUIMgr:GetUINode(UITitle.ui_mid_2, "name")
    local bg_1_1  = wolf.UnitUIMgr:GetUINode(UITitle.ui_title, "root/bg_1_1")
    local bg_1_2  = wolf.UnitUIMgr:GetUINode(UITitle.ui_title, "root/bg_1_2")
    local bg_2    = wolf.UnitUIMgr:GetUINode(UITitle.ui_title, "root/bg_2")
    local back_1  = wolf.UnitUIMgr:GetUINode(UITitle.ui_back,  "root/bg_1")
    local back_2  = wolf.UnitUIMgr:GetUINode(UITitle.ui_back,  "root/bg_2")
    --
    title_1:Hide()
    title_2:Hide()
    bg_1_1:Hide()
    bg_1_2:Hide()
    bg_2:Hide()
    back_1:Hide()
    back_2:Hide()
    --
    if 1 == mode then
        title_1:Show()
        title_1:SetTextStr(name)
        if title_1:GetContentSize().x < 150 then
            bg_1_1:Show()
        else
            bg_1_2:Show()
        end
        back_1:Show()
    elseif 2 == mode then
        title_2:Show()
        title_2:SetTextStr(name)
        bg_2:Show()
        back_2:Show()
    elseif 3 == mode then
        back_1:Show()
    elseif 4 == mode then
        title_2:Show()
        title_2:SetTextStr(name)
        bg_2:Show()
        back_2:Show()
    end
end

local function __SetTitleBack(func)
    local btn = wolf.UnitUIMgr:GetUINode(UITitle.ui_back, "root/back")
    btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    if func and "function" == type(func) then
        local function TemFunc()
            func()
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, TemFunc)
        --
        UITitle.back_func = func
    end
end

local function __SetLayout(res_names, ui_size)
    local interval = (720 - ui_size) / (#res_names + 1)
    local pos  = nil
    local size = nil
    local ui   = nil
    local startX = interval
    local total = {"lumber","food","gold","diamond","celeration","banquet"}
    for i=1,#total do
        ui   = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/" .. total[i])
        ui:Hide()
    end
    for i=1,#res_names do
        ui   = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/" .. res_names[i])
        size = ui:GetSize()
        pos  = cc.p(startX, 0)
        ui:SetLocalPos(pos)
        startX = startX + size.x + interval
        ui:Show()
    end
end

---------------------------------------------------------------

function UITitle.GetUICoin()
    return UITitle.ui_coin
end

function UITitle.GetUIBackBtn()
    return wolf.UnitUIMgr:GetUINode(UITitle.ui_back, "root/back")
end

---
-- Note: UITitle.HideTitle(name) is defined below and handles both 0-arg (hide title text only) and 1-arg (hide full bar).

function UITitle.HideMid_2()
    UITitle.ui_mid_2:LeaveParent()
end

function UITitle.HideBack()
    UITitle.ui_back:LeaveParent()
end

function UITitle.HideCoin()
    UITitle.ui_coin:LeaveParent()
end

function UITitle.HideBG()
    UITitle.ui_bg:LeaveParent()
end

function UITitle.HideBG_2()
    UITitle.ui_bg_2:LeaveParent()
end

function UITitle.HideAutoBG()
    UITitle.ui_auto:LeaveParent()
end

function UITitle.HideOnlyBG()
    wolf.UnitUIMgr:GetUINode(UITitle.ui_auto, "bg"):Hide()
end

---

function UITitle.SetTitleUIBack(func)
    __SetTitleBack(func)
end

---------------------------------------------------------------

--设置页面titlebar
--name   : page name(no matter class or mgr)
--uifile : uifile
--order  : display zorder
--title  : title key
--cb     : touch back
--lumber : show lumber UI
--mode   : Common.lua TitleType(if nil then TitleType.normal)
function UITitle.SetTitle(name, uifile, order, title, cb, res_names, mode)
    UITitle.pagelist[name] = {uifile = uifile, order = order, title = title, cb = cb, res_names = res_names, mode = mode}
    __SetTitleUI(uifile, order, mode)
    __SetTitleName(title, mode)
    local function callback()
        local curView = PageMgr.GetCurView()
        local isClosingThis = (curView == nil) or (curView.name == name)
        if cb then cb() end
        --
        if isClosingThis then
            __HideTitleUI()
            UITitle.pagelist[name] = nil
        end
        --
        PageMgr.Back()
        if not isClosingThis and UITitle.pagelist[name] then
            UITitle.ShowTitle(name, UITitle.pagelist[name].mode)
        end
        GuideMgr.CheckShow()
    end
    UITitle.pagelist[name]["func"] = callback
    __SetTitleBack(callback)

    res_names = res_names or {"lumber", "food", "gold", "diamond"}
    local ui_size   = 0
    local ui_lumber = wolf.UnitUIMgr:GetUINode(UITitle.ui_coin, "root/lumber")
    if #res_names > 3 then
        ui_size = 720
    else
        ui_size = 550
    end
    __SetLayout(res_names, ui_size)
end

function UITitle.SetTitleText( title,mode,name )
    __SetTitleName(title, mode)
    if name then
        local page = UITitle.pagelist[name]
        if page then
            page.title = title
        end
    end
end

--关闭title
function UITitle.CloseTitle()
    local name = PageMgr.GetCurPageName()
    local page = UITitle.pagelist[name]
    if page then
        page["func"]()
    else
        PageMgr.Back()
    end
end

function UITitle.HideTitle( name )
    if name == nil then
        UITitle.ui_title:LeaveParent()
    elseif UITitle.pagelist[name] then
        __HideTitleUI()
    end
end

--页面返回显示title
function UITitle.ShowTitle(name,mode)
    local page = UITitle.pagelist[name]
    if page then
        UITitle.SetTitle(name, page.uifile, page.order, page.title, page.cb, page.res_names, mode or page.mode)
    else
        print("error: pop up no exit name " .. name)
    end
end
