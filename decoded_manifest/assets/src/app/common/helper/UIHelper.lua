UIHelper = UIHelper or {}

local cale_rich_text = nil

function UIHelper.Init()
    cale_rich_text = display.newRichText()
    cale_rich_text:NotReleaseByParent()
end

function UIHelper.Free()
    cale_rich_text:UnActive()
    cale_rich_text = nil
end

-- 获得一个存在的UI节点(独立的layout中)
-- file:文件名
-- path:路径(和wolf.UnitUIMgr:GetUINode相同)
function UIHelper.GetUINodeByLayout(file, path)
    local ui = nil
    --
    local root = wolf.UnitUIMgr:GetInstance():GetBG(file)
    if root then
        root = wolf.UnitUIMgr:GetInstance():GetUI(file, false)
        ui = wolf.UnitUIMgr:GetUINode(root, path)
    end
    --
    return ui
end

-- 获得一个存在的UI节点(box/page中，先UIHelper.GetUINodeByLayout获得box/page)
-- type:节点类型(1:box;2:page;...)
-- node:节点
-- item:所在逻辑位置
-- path:路径(和wolf.UnitUIMgr:GetUINode相同)
function UIHelper.GetUINodeByBox(type, node, item, path)
    if not node then
        return nil
    end
    --
    local ui = nil
    --
    if     1 == type then
        ui = node:GetItemControl(item)
    elseif 2 == type then
        ui = node:GetPageControl(item)
    end
    --
    if ui then
        ui = wolf.UnitUIMgr:GetUINode(ui, path)
    end
    --
    return ui
end

function UIHelper.SetUISize(ui_node, w, h)
    if nil == ui_node then return end
    --
    if "table" == type(w) and w.x then
        h = w.y
        w = w.x
    end
    --
    ui_node:UseCloneControlData()
    local ui_node_data = ui_node:GetDataUI()
    if nil ~= w then
        ui_node_data:SetWidth(w)
    end
    if nil ~= h then
        ui_node_data:SetHeight(h)
    end
    local pos = ui_node:GetLocalPos()
    ui_node_data:SetPosX(pos.x)
    ui_node_data:SetPosY(pos.y)
    ui_node_data:SetNodeName(ui_node:GetNodeName())
    ui_node:SetControl(ui_node_data)
end

function UIHelper.HintLableSize(ui_node)
    if nil == ui_node then return end
    --
    if HighWolfVer("1.0.14") then
        ui_node:UseCloneControlData()
        local ui_node_data = ui_node:GetDataUI()
        local pos = ui_node:GetLocalPos()
        ui_node_data:SetPosX(pos.x)
        ui_node_data:SetPosY(pos.y)
        ui_node_data:SetNodeName(ui_node:GetNodeName())
        --
        ui_node:HintSize(ui_node:GetContentSize())
    else
        if 12 == ui_node:UIControlType() then
            UIHelper.SetUISize(ui_node, ui_node:GetRichText():GetContentSize())
        else
            UIHelper.SetUISize(ui_node, ui_node:GetContentSize())
        end
    end
end

function UIHelper.InitWithSize(tObj, parent, offX, offY, disX, disY)--, row, column
    offX = offX or 0
    offY = offY or 0
    disX = disX or 0
    disY = disY or 8
    local width, height = 0, offY
    local max_w = 0
    if parent then
        width = parent:GetSize().x
        height = parent:GetSize().y
    end

    parent = parent or wolf.UnitUIMgr:CreateUITemplate("common_panel_template", true)
    for i = 1, #tObj do
        local obj = tObj[i]
        local obj_size = obj:GetSize()
        local x = offX
        local y = offY
        local add_height = obj_size.y + disY
        height = height + add_height
        if max_w < obj_size.x then
            max_w = obj_size.x
        end

        local child_count = parent:GetChildNum()
        for i = 0, child_count - 1 do
            local child = parent:GetChildAt(i)
            child:SetLocalPos(cc.p(child:GetLocalPos().x, child:GetLocalPos().y + add_height))
        end

        --obj:SetLocalPos(cc.p(x, y))
        parent:AddChild(obj)
        obj:SetNodeName(i)
    end
    UIHelper.SetUISize(parent, max_w, height-disY)
    return parent
end

function UIHelper.CalcSizeRichText(html_string, width)
    local data = cale_rich_text:GetTextData()
    data:SetHtmlStr(html_string or "")
    data:SetRectW(width or 0)
    cale_rich_text:SetTextData(data)
    return cale_rich_text:GetSize()
end

function UIHelper.CreateText( str,font_template,font_size,rect )
    str = str or ""
    str = wolf.TranslateMgr:GetInstance():GetText(str)
    font_template = font_template or ""
    font_size = font_size or "24"
    rect = rect or {w = 0,h = 0}

    local text = display.newText()
    local text_data = text:GetTextData()
    text_data:SetFontTemplate(font_template)
    text_data:SetFontSize(font_size)
    text_data:SetRectW(rect.w)
    text_data:SetRectH(rect.h)
    text_data:SetText(str)
    text:SetText(text_data)
    return text
end

function UIHelper.CreateRichText(html_string, width, height)
    local rich_text = display.newRichText()
    local data = rich_text:GetTextData()
    data:SetHtmlStr(html_string or "")
    data:SetRectW(width or 0)
    if height then
        data:SetRectH(height)
    end
    rich_text:SetTextData(data)
    return rich_text
end

function UIHelper.CreateRichText2(width, ...)
    local str = Utils.GenerateHtmlStr(...)
    local rich_text = UIHelper.CreateRichText(str, width or 690)
    return rich_text
end

function UIHelper.CreateUIRichText(width, ...)
    local str = Utils.GenerateHtmlStr(...)
    local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
    UIHelper.SetUISize(rich_text, width)
    rich_text:SetTextStr(str)
    UIHelper.HintLableSize(rich_text)
    return rich_text
end

function UIHelper.CreateUIRichText2(width, ...)
    local str  = Utils.GenerateHtmlStr(...)
    local size = UIHelper.CalcSizeRichText(str, width)
    local rich_text = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
    UIHelper.SetUISize(rich_text, size.x, size.y)
    rich_text:SetTextStr(str)
    return rich_text
end

function UIHelper.InitItemsCenterH(parent, tObj, offX, disX)
    parent:ClearChild()
    if #tObj == 0 then return end
    offX = offX or 0
    disX = disX or 0
    local size = parent:GetSize()
    local node = display.newNode()
    node:SetAnchorPoint(cc.p(0, 0))
    local width = (#tObj)*(tObj[1]:GetSize().x)
    local total_width = width + (#tObj-1)*disX
    if size.x <= total_width then
        disX = (size.x-width)/(#tObj-1)
        total_width = width + (#tObj-1)*disX
    end
    local height = tObj[1]:GetSize().y
    --UIHelper.SetSize(node, total_width, height)
    for i = 1, #tObj do
        local obj = tObj[i]
        obj:SetLocalPos(cc.p((obj:GetSize().x+disX)*(i-1)+offX, 0))
        node:AddChild(obj)
    end
    local pos = parent:GetLocalPos()
    --parent:SetLocalPos(cc.p(pos.x+(size.x-total_width)/2, pos.y+(size.y-height)/2))
    node:SetLocalPos(cc.p((size.x-total_width)/2, 0))
    parent:AddChild(node)
end

function UIHelper.InitItemsCenterV(tObj, height, offX, disY, objH)
    local obj_cnt = #tObj
    if 0 == obj_cnt then return end
    objH = objH or tObj[1]:GetSize().y
    local offY = (height-obj_cnt*objH-(obj_cnt-1)*disY)/2
    local deltaY = offY - tObj[1]:GetLocalPos().y
    for k, obj in ipairs(tObj) do
        obj:SetLocalDeltaPos(cc.p(offX or 0, deltaY))
    end
end

function UIHelper.GenerateRichtextWith(width, rt, ...)
    rt:SetTextStr(Utils.GenerateHtmlStr(...))
    return richText
end

function UIHelper.MakeFlagAttr(ui, flag_num, text)
    local flag = wolf.UnitUIMgr:GetUINode(ui, "flag")
    --
    for i=1,9 do
        local img_flag = wolf.UnitUIMgr:GetUINode(ui, "flag/" .. i)
        if img_flag then
            img_flag:Hide()
        end
    end
    local img_flag = wolf.UnitUIMgr:GetUINode(ui, "flag/" .. flag_num)
    img_flag:Show()
    local label = wolf.UnitUIMgr:GetUINode(ui, "label")
    label:SetTextStr(text)
end

function UIHelper.GenerateAttrTitle(title_name)
    local attr = wolf.UnitUIMgr:CreateUITemplate("soldier_attr_title", true)
    wolf.UnitUIMgr:GetUINode(attr, "lbl_title"):SetTextStr(title_name)
    return attr
end

function UIHelper.SetBoxLRBtnActive(btn_left, btn_right, box, width)
    local function Left()
        if box:GetCurScroll()-width >= 0 then
            box:SetCurScroll(box:GetCurScroll()-width, false)
        else
            box:SetCurScroll(0, false)
        end
    end
    local function Right()
        if box:GetCurScroll()+width <= box:GetScrollLength() then
            box:SetCurScroll(box:GetCurScroll()+width, false)
        else
            box:SetCurScroll(box:GetScrollLength(), false)
        end
    end
    btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Left)
    btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Right)
    
    local function BoxChangeScroll(event)
        NEquipmentData.SetBoxLRBtnActive(box, btn_right, btn_left)
    end
    box:GetScroll():SendEvtWhenChange()
    box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
end

function UIHelper.RunImageAction(img_action, callback)
    img_action:Show()
    local action = img_action:GetImage():GetAction()
    local function OnOver()
        img_action:Hide()
        if callback then callback() end
    end
    action:AddEventLua(Evt.Evt_Core_Action_Over, OnOver)
    action:Replay()
end

-- dragonbones
function UIHelper.RunImageDB(img_db,callback)
    img_db:Show()
    local img = img_db:GetImage()
    if img then
        local db = img:GetDragonBones()
        if db then
            local function OnOver()
                img_db:Hide()
                if callback then
                    callback()
                end
            end
            db:AddEventLua(Evt.Evt_Core_DB_COMPLETE, OnOver)
            db:Play()
        end
    end
end

-- dragonbones(循环DB，只播放一次)
function UIHelper.RunImageDB2(img_db,callback)
    img_db:Show()
    local img = img_db:GetImage()
    if img then
        local db = img:GetDragonBones()
        if db then
            local function OnOver()
                img_db:Hide()
                if callback then
                    callback()
                end
            end
            db:AddEventLua(Evt.Evt_Core_DB_LOOP_COMPLETE, OnOver)
            db:Play()
        end
    end
end

function UIHelper.SetImageDB( img_db, file, dbname )
    local img = img_db:GetImage()
    if img then
        local db = img:GetDragonBones()
        db:SetFileInfo(file)
        db:SetDragonBones(dbname)
    end
end

function UIHelper.AddUITouch(item_node, touthType, callfunc1, callfunc2)
    local Panel_info_touch = wolf.UnitUIMgr:CreateUITemplate("Panel_info_touch") 
    item_node:AddChild(Panel_info_touch)
    Panel_info_touch:SetLocalPos(cc.p(0,0))

    local btn = wolf.UnitUIMgr:GetUINode(Panel_info_touch, "btn")
    -- WLog("btn size", item_node:GetSize())
    UIHelper.SetUISize(btn, item_node:GetSize())

    local evt = nil

    if touthType == "click" then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, callfunc1)
    else
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Press, callfunc1)
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, callfunc2)
    end
end

function UIHelper.InitLayout(root)
    local num = root:GetChildNum()
    for i = 0, num-1 do
        local child = root:GetChildAt(i)
        root[child:GetNodeName()] = child
        UIHelper.InitLayout(child)
    end
end

function UIHelper.CreateUIClass(clas_name, path)
    local cls = class(clas_name, function()
        local view = wolf.UnitUIMgr:GetInstance():GetUI(path, true)    
        wolf.UnitUIMgr:GetInstance():ShowUI(view)
        wolf.UnitUIMgr:GetInstance():ToTop(view)

        UIHelper.InitLayout(view)
        return view
    end)

    return cls
end

-- 结点上下浮动
function UIHelper.FloatUpAndDown(node, height, delay)
    assert(node)
    height = height or 10
    delay = delay or 1
    local up = wolf.DoMoveBy:Create(delay/2, cc.p(0, height))
    local down = wolf.DoMoveBy:Create(delay/2, cc.p(0, -height))
    local sq = wolf.DoSequence:Create(up, down)
    local rf = wolf.DoRepeatForever:Create(sq)
    local action = node:RunAction(rf)
    return action
end

function UIHelper.SortChildrenByY(node)
    local numChild = node:GetChildNum()
    local children = {}
    for i = 0, numChild - 1 do
        table.insert(children, node:GetChildAt(i))
    end

    local function SortFunc(node1, node2)
        return node1:GetLocalPos().y > node2:GetLocalPos().y
    end
    table.sort(children, SortFunc)

    for _, child in ipairs(children) do
        node:AddChild(child)
    end
end

function UIHelper.TextNodeScale(txt, pos, template, font_size, duration, scale, parent)
    local txt_n = display.newText()
    txt_n:SetAnchorPoint(cc.p(0.5, 0.5))
    parent:AddChild(txt_n)
    local textdata = txt_n:GetTextData()
    textdata:SetFontSize(font_size)
    textdata:SetFontTemplate(template)
    textdata:SetText(Utils.GetString(txt))
    txt_n:SetText(textdata)
    local txt_size = txt_n:GetContentSize()
    local x = pos.x + txt_size.x/2
    local y = pos.y + txt_size.y/2
    txt_n:SetLocalPos(cc.p(x, y))

    local scale = wolf.DoScaleTo:Create(duration, scale)
    local fadeout = wolf.DoFadeOut:Create(duration)
    local sp = wolf.DoSpawn:Create(scale, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        txt_n:LeaveParent()
        txt_n:UnActive()
    end)
    local action = txt_n:RunAction(wolf.DoSequence:Create(sp, callback))
    return action
end

-- "panel_tuzhang"  模板
function UIHelper.SetTuZhang(tz_node, img, txt, template)
    local frame = wolf.UnitUIMgr:GetUINode(tz_node, "frame")
    local label = wolf.UnitUIMgr:GetUINode(tz_node, "label")
    --
    frame:SetImageInfo(img)
    label:SetTextStr(txt)
    label:SetTextTemplate(template)
end

-- 获得玩法一般规则
-- 格式：1、********
function UIHelper.GetRule(pre_fix, rule_cnt, font, font_size)
    local firstSection = {}
    local secondSection = {}
    font = font or "new_common"
    font_size = font_size or 24
    for i = 1, rule_cnt do    
        local str_rule = Utils.GetString(pre_fix .. i)  
        local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), font, font_size})
        local second = Utils.GenerateHtmlStr({str_rule, font, font_size})
        table.insert(firstSection, first)
        table.insert(secondSection, second)
    end
    return firstSection, secondSection
end

function UIHelper.MergeAttribute(reward)
    local _tKey, _tAttrStr, _tKeyVal = {}, {}, {}
    for _, attr in ipairs(string.split(reward, ";")) do
        local _t = string.split(attr, ",")
        local val = tonumber(_t[#_t])
        _t[#_t] = nil
        if not _tKey[table.concat(_t, ",")] then
            _tKey[table.concat(_t, ",")] = val
        else
            _tKey[table.concat(_t, ",")] = _tKey[table.concat(_t, ",")] + val
        end
    end
    --
    for key, val in pairs(_tKey) do
        local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(key .. "," .. val)
        table.insert(_tAttrStr, attrDef:GetNameString()..attrDef:GetValueString())
        _tKeyVal[attrDef.attribute_type] = attrDef:GetValueString(true)
    end
    return _tAttrStr, _tKeyVal
end

-- 
--@ serverId:为空或者与本服serverId时，请求本服的玩家信息
--@ uId:uniqueId或者playerId
function UIHelper.ShowPlayerHeroInfo(type, uId, serverId)
    if PlayerHeroInfoType.NORMAL == type then
        PageMgr.OpenView("src.app.playerHeroInfo.PlayerHeroInfoView", Common.Pack(PlayerHeroInfoType.NORMAL, uId))
    elseif PlayerHeroInfoType.CROSS_ARENA == type then
        PageMgr.OpenView("src.app.playerHeroInfo.PlayerHeroInfoView", Common.Pack(PlayerHeroInfoType.CROSS_ARENA, uId, serverId))
    elseif PlayerHeroInfoType.SECRET_ARENA == type then
        PageMgr.OpenView("src.app.playerHeroInfo.PlayerHeroInfoView", Common.Pack(PlayerHeroInfoType.SECRET_ARENA, uId, serverId))
    end
end


UIHelper.Follow_right = 0
UIHelper.Follow_left = 1
UIHelper.Follow_up = 2
UIHelper.Follow_down = 3
--[[
    parent:被跟随的控件
    follower:按照parent进行相应的坐标换算，以满足自动跟随
    dir:
        UIHelper.Follow_right, follower 在parent右侧，calcFollow之后 y 不变
        UIHelper.Follow_left = 1, follower 在parent左侧，calcFollow之后 y 不变
        UIHelper.Follow_up = 2, follower 在parent下方，calcFollow之后 x 不变
        UIHelper.Follow_down = 3, follower 在parent上方，calcFollow之后 x 不变
    interval：自动跟随后，parent和follower两个控件的间距
--]]
function UIHelper.calcFollow(parent, follower, dir, interval)
    interval = interval or 0
    dir = dir or UIHelper.Follow_right
    local pPos = parent:PosLocal2World(parent:GetLocalPos())
    local pRect = parent:GetAABBRect()
    local pAnchor = parent:GetAnchorPoint()
    local fPos = follower:PosLocal2World(follower:GetLocalPos())
    local fRect = follower:GetAABBRect()
    local fAnchor = follower:GetAnchorPoint()
    print("parent++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++")
    print(parent:GetLocalPos())
    print(pPos)
    print(pRect)
    print(parent:GetRect())
    print(parent:GetArea())
    -- print(pAnchor)
    print("follower++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++")
    print(follower:GetLocalPos())
    print(fPos)
    print(fRect)
    -- print(fAnchor)

    if dir == UIHelper.Follow_right then -- follower 在parent右侧
        fPos = cc.p(pPos.x + pRect.w + interval + fRect.w * fAnchor.x * follower:GetLocalScale().x, fPos.y)
    elseif dir == UIHelper.Follow_left then -- follower 在parent左侧
        fPos = cc.p(pPos.x - interval - fRect.w * (1 - fAnchor.x) * follower:GetLocalScale().x, fPos.y)
    elseif dir == UIHelper.Follow_down then -- follower 在parent下方
        fPos = cc.p(fPos.x, pPos.y - interval - fRect.h * (1 - fAnchor.y) * follower:GetLocalScale().y)
    elseif dir == UIHelper.Follow_up then -- follower 在parent上方
        fPos = cc.p(fPos.x, pPos.y + pRect.h + interval + fRect.h * fAnchor.y * follower:GetLocalScale().y)
    end

    local result = follower:GetParent():PosWorld2Local(fPos)
    follower:SetLocalPos(result)
    -- follower:SetLocalPos(follower:PosWorld2Local(fPos))
    print("result=======")
    print(fPos)
    print(result)

    -- interval = interval or 0
    -- dir = dir or UIHelper.Follow_right
    -- local pPos = cc.p(parent:getPosition())
    -- local pSize = parent.getVirtualRendererSize and parent:getVirtualRendererSize() or parent:getContentSize()
    -- local pAnchor = cc.p(parent:getAnchorPoint())
    -- local fPos = cc.p(follower:getPosition())
    -- local fSize = follower.getVirtualRendererSize and follower:getVirtualRendererSize() or follower:getContentSize()
    -- local fAnchor = cc.p(follower:getAnchorPoint())

    -- local pLeft = pPos.x - pSize.width * pAnchor.x * parent:getScaleX()
    -- local pRight = pLeft + pSize.width * parent:getScaleX()
    -- local pBottom = pPos.y - pSize.height * pAnchor.y * parent:getScaleY()
    -- local pTop = pBottom + pSize.height * parent:getScaleY()

    -- if dir == UIHelper.Follow_right then -- follower 在parent右侧
    --     fPos = cc.p(pRight + interval + fSize.width * fAnchor.x * follower:getScaleX(), fPos.y)
    -- elseif dir == UIHelper.Follow_left then -- follower 在parent左侧
    --     fPos = cc.p(pLeft - interval - fSize.width * (1 - fAnchor.x) * follower:getScaleX(), fPos.y)
    -- elseif dir == UIHelper.Follow_down then -- follower 在parent下方
    --     fPos = cc.p(fPos.x, pBottom - interval - fSize.height * (1 - fAnchor.y) * follower:getScaleY())
    -- elseif dir == UIHelper.Follow_up then -- follower 在parent上方
    --     fPos = cc.p(fPos.x, pTop + interval + fSize.height * fAnchor.y * follower:getScaleY())
    -- end
    -- follower:setPosition(fPos)
end

function UIHelper.center(left, right, center, interval, dir) -- 有描边的时候最好anchorpoint 和对齐方式都设置为cc.p(0.5, 0.5), 居中对齐
    -- interval = interval or 0
    -- dir = dir or 0 -- 0 is horizon , 1 is virtical
    -- local center = center or display.dcenter
    -- local lSize = left.getVirtualRendererSize and left:getVirtualRendererSize() or left:getContentSize()
    -- local rSize = right.getVirtualRendererSize and right:getVirtualRendererSize() or right:getContentSize()
    -- if dir == 0 then --横向相对坐标center水平居中， left在左，right在右侧
    --     local totalwidth = lSize.width * left:getScaleX() + rSize.width * right:getScaleX() + interval
    --     local leftx = center.x - totalwidth / 2 + lSize.width * left:getAnchorPoint().x * left:getScaleX()
    --     left:setPositionX(leftx)
    --     follow(left, right, UIHelper.Follow_right, interval)
    -- elseif dir == 1 then --纵向相对坐标center垂直居中， left在上， right在下
    --     local totalheight = lSize.height * left:getScaleY() + rSize.height * right:getScaleY() + interval
    --     local lefty = center.y + totalheight / 2 - lSize.height * (1 - left:getAnchorPoint().y) * left:getScaleY()
    --     left:setPositionY(lefty)
    --     follow(left, right, UIHelper.Follow_down, interval)
    -- end
end

--选择数量控件
function UIHelper.ShowSlide(ui, cur_num, max_num, update_func)
    local scroll = wolf.UnitUIMgr:GetUINode(ui, "bg_bar/scroll")
    local btn_remove = wolf.UnitUIMgr:GetUINode(ui, "Btn_remove")
    local btn_add = wolf.UnitUIMgr:GetUINode(ui, "Btn_add")
    local prog_bar = wolf.UnitUIMgr:GetUINode(ui, "bg_bar/prog_bar")
    if max_num <= 1 then
        local percentage = max_num == 1 and 100 or 0
        scroll:SetPercentage(percentage)
        prog_bar:SetPercentage(percentage)

        scroll:SetUIState(false)
        btn_remove:SetUIState(false)
        btn_add:SetUIState(false)
        if update_func then
            update_func(cur_num)
        end
        return
    else
        scroll:SetUIState(true)
    end

    local function setBtnState(isAdd)
        btn_remove:SetUIState(true)
        btn_add:SetUIState(true)

        if cur_num == 1 and not isAdd then
            btn_remove:SetUIState(false)
        elseif cur_num == max_num and isAdd then
            btn_add:SetUIState(false)
        end
    end

    if cur_num == 1 then
        setBtnState(false)
    elseif cur_num == max_num then
        setBtnState(true)
    end

    scroll:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, function(event)
        local lastPer = prog_bar:GetPercentage()
        local percentage = event:GetData_float()
        prog_bar:SetPercentage(percentage)
        local isAdd = false
        if percentage > lastPer or percentage == 1 then
            isAdd = true
        end

        cur_num = math.floor(percentage * max_num)
        if cur_num == 0 then
            cur_num = 1
        end
        setBtnState(isAdd)

        if update_func then
            update_func(cur_num)
        end
    end)

    local function setPercentage(isAdd, init)
        if not init then
            if isAdd then
                cur_num = cur_num + 1
            else
                cur_num = cur_num - 1
            end
            setBtnState(isAdd)
        end
        local percentage = (cur_num - 1) / (max_num - 1)
        prog_bar:SetPercentage(percentage)
        scroll:SetPercentage(percentage)
        if update_func then
            update_func(cur_num)
        end
    end

    setPercentage(true, true)

    btn_remove:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if cur_num == 1 then
            return
        end
        setPercentage(false)
    end)

    btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if cur_num == max_num then
            return
        end
        setPercentage(true)
    end)
end

--重新调整坐标
function UIHelper.RearrangementPos(parent, node_list)
    local nWidth = node_list[1]:GetSize().x * node_list[1]:GetLocalScale().x
    local pWidth = parent:GetSize().x

    local totalWidth = nWidth * #node_list
    local beginPosX = pWidth / 2 - totalWidth / 2
    for i=1, #node_list do
        node_list[i]:SetLocalPos(cc.p(beginPosX, node_list[i]:GetLocalPos().y))

        beginPosX = beginPosX + nWidth
    end
end

--等距重新调整坐标
function UIHelper.EquidistanceRearrangementPos(parent, node_list)
    local nWidth = node_list[1]:GetSize().x * node_list[1]:GetLocalScale().x
    local pWidth = parent:GetSize().x

    local totalWidth = nWidth * #node_list
    local diffW = (pWidth - totalWidth) / (#node_list + 1)

    local beginPosX = diffW
    for i=1, #node_list do
        node_list[i]:SetLocalPos(cc.p(beginPosX, node_list[i]:GetLocalPos().y))

        beginPosX = beginPosX + nWidth + diffW
    end
end

function UIHelper.SetToParentCenterPos(parent, son)
   local pSizeX = parent:GetSize().x * parent:GetLocalScale().x
   local pSizeY = parent:GetSize().y * parent:GetLocalScale().y

   local sSizeX = son:GetSize().x * son:GetLocalScale().x
   local sSizeY = son:GetSize().y * son:GetLocalScale().y
   son:SetLocalPos(cc.p(pSizeX / 2 - sSizeX / 2, pSizeY / 2 - sSizeY / 2))
end