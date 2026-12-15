
MessageInfo = MessageInfo or {}

function MessageInfo.Init()
    print('MessageInfo.Init')
    --
    MessageInfo.ROOT = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/message_info.layout", true)
    wolf.UnitUIMgr:GetInstance():SetUILevel(MessageInfo.ROOT, 3)
    --
    MessageInfo.message_image = wolf.UnitUIMgr:CreateUITemplate("message_info_image_layout")
    MessageInfo.ROOT:AddChild(MessageInfo.message_image)

    MessageInfo.message_image_sp = wolf.UnitUIMgr:CreateUITemplate("message_info_image_sp_layout")
    MessageInfo.ROOT:AddChild(MessageInfo.message_image_sp)

    MessageInfo.message_info_blue_image_layout = wolf.UnitUIMgr:CreateUITemplate("message_info_blue_image_layout")
    MessageInfo.ROOT:AddChild(MessageInfo.message_info_blue_image_layout)
end

function MessageInfo.Free()
    print('MessageInfo.Free')
    --
    MessageInfo.ROOT = nil
end

-- 显示普通飘字(可以同时弹出多个) --
local function show_mage(msg_data, pos, template)
    print("show_mage: " .. msg_data)
    --
    if not template then
        template = "message_info_layout"
    end
    --
    local msg = wolf.UnitUIMgr:CreateUITemplate(template)
    if not msg then
        msg = wolf.UnitUIMgr:CreateUITemplate("message_info_layout")
    end
    MessageInfo.ROOT:AddChild(msg)
    --
    local msg_panel = wolf.UnitUIMgr:GetUINode(msg, "message_info")
    if pos then
        msg_panel:SetWorldPos(pos)
    end
    --
    local data = wolf.UnitUIMgr:GetUINode(msg, "message_info/data")
    if data then
        data:Hide()
    end
    --
    local data_rich = wolf.UnitUIMgr:GetUINode(msg, "message_info/data_rich")
    if data_rich then
        data_rich:Hide()
    end
    --
    local data_bg = wolf.UnitUIMgr:GetUINode(msg, "message_info/data_bg")
    if data_bg then
        data_bg:Hide()
    end
    --
    local function Over(evt_data)
        msg:UnActive()
    end
    msg_panel:AddEventLua(Evt.Evt_Core_UI_Hide_Over, Over)
    msg_panel:Show()
    msg_panel:PlayHide()
    --
    return msg_panel
end

function MessageInfo.ShowMsg(msg_data, font, pos)
    local msg = show_mage(msg_data, pos)
    --
    local data = wolf.UnitUIMgr:GetUINode(msg, "data")
    data:Show()
    data:SetTextStr(msg_data)
    if font then
        data:SetTextTemplate(font)
    end
end

function MessageInfo.ShowMsgRich(msg_data, pos)
    local msg = show_mage(msg_data, pos)
    --
    local data_rich = wolf.UnitUIMgr:GetUINode(msg, "data_rich")
    data_rich:Show()
    data_rich:SetTextStr(msg_data)
end

function MessageInfo.ShowMsgTechnology(msg_data, pos)
    local msg = show_mage(msg_data, pos, "message_technology_layout")
    --
    local data_rich = wolf.UnitUIMgr:GetUINode(msg, "data_rich")
    data_rich:Show()
    data_rich:SetTextStr(msg_data)
    --
    local data_bg = wolf.UnitUIMgr:GetUINode(msg, "data_bg")
    data_bg:Show()
end

function MessageInfo.ShowMsgTips(msg_data, pos)
    local msg = show_mage(msg_data, pos, "message_tips_layout")
    --
    local data = wolf.UnitUIMgr:GetUINode(msg, "data")
    data:Show()
    data:SetTextStr(msg_data)
    --
    local data_bg = wolf.UnitUIMgr:GetUINode(msg, "data_bg")
    data_bg:Show()
    local w = data:GetContentSize().x + 70
    UIHelper.SetUISize(data_bg, w)
    data_bg:SetLocalPos(cc.p(-w/2+32, data_bg:GetLocalPos().y))
end

-- 用于显示服务器推送过来的attr变化
function MessageInfo.ShowMsgAttr(tips_data, pos)
    local attr = tips_data
    local _tName = {}
    local _tNum  = {}
    for k, v in pairs(attr) do
        table.insert(_tName, "san_slg_attribute_" .. k)
        table.insert(_tNum,  v)
    end
    --
    local timer = nil
    local index = 1
    local count = table.nums(attr)
    local function DelayTime()
        if index > count then
            wolf.TimerMgr:GetInstance():RemoveTimer(timer)
            timer = nil
            return
        end
        --
        local name = wolf.TranslateMgr:GetInstance():GetText(_tName[index])
        local num  = tonumber(_tNum[index]) >= 0 and "+" .. _tNum[index] or _tNum[index]
        --
        MessageInfo.ShowMsg(
            name .. num, 
            tonumber(_tNum[index]) >= 0 and "ui_green" or "ui_red", 
            pos)
        --
        index = index + 1
    end
    timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, false)
end

-- 显示带有底图提示字(一次只有一个，后一个会覆盖前一个)，比如错误提示 --
local function show_msg_image(msg_data)
    print("show_msg_image: " .. msg_data)
    --
    local info_root = wolf.UnitUIMgr:GetUINode(MessageInfo.message_image, "info_root")
    --
    local info_label = wolf.UnitUIMgr:GetUINode(info_root, "info")
    info_label:SetTextStr(msg_data)
    --
    local info_bg = wolf.UnitUIMgr:GetUINode(info_root, "info_bg")
    local w = info_label:GetContentSize().x + 70
    UIHelper.SetUISize(info_bg, w)
    info_bg:SetLocalPos(cc.p((1334-w)/2, info_bg:GetLocalPos().y))
    --
    info_root:BreakPlay()
    info_root:Show()
    info_root:PlayHide()
end

function MessageInfo.ShowMsgNormal(msg_data)
    show_msg_image(msg_data)
end

function MessageInfo.ShowMsgError(msg_data)
    show_msg_image(msg_data)
    -- 错误音效
    AudioMgr.PlaySound(AudioMgr.UISound.Wrong)
end

-- 目前用于战斗中的一个特殊版本
function MessageInfo.ShowMsgImageSP(msg_data, callback)
    print("show_msg_image: " .. msg_data)
    --
    local root = wolf.UnitUIMgr:GetUINode(MessageInfo.message_image_sp, "info_root")
    --
    if nil ~= root.hideDelay then
        root:RemoveAction(root.hideDelay, true)
        root.hideDelay = nil
    end

    root:RemoveEventLua(Evt.Evt_Core_UI_Hide_Over)
    --
    local label = wolf.UnitUIMgr:GetUINode(root, "info")
    label:SetTextStr(msg_data)

    local img1 = wolf.UnitUIMgr:GetUINode(root, "img1")
    img1:SetImageFileInfo("Data/Art/Particle/guojiarenwu.xml")
    img1:SetImageInfo("guojiarenwu")
    local img2 = wolf.UnitUIMgr:GetUINode(root, "img2")
    img2:SetImageFileInfo("Data/Art/DragonBones/guojiarenwu/guojiarenwu.xml")
    img2:SetImageInfo("shandian/shandian")
    --
    root:Hide()
    root:PlayShow()
    --
    root.hideDelay = wolf.DoDelayTime:Create(1)
    root.hideDelay:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        root.hideDelay = nil
        root:AddEventLua(Evt.Evt_Core_UI_Hide_Over, function()
            img1:SetImageInfo("")
            wolf.DragonBonesMgr:GetInstance():RemoveFileImage("Data/Art/DragonBones/suming2/suming2.xml")
            img2:SetImageInfo("")
            wolf.DragonBonesMgr:GetInstance():RemoveFileImage("Data/Art/DragonBones/guojiarenwu/action-guojiarenwu.xml")
        end)
        root:PlayHide()
        if nil ~= callback then callback() end
    end)
    root:RunAction(root.hideDelay)
end

-- 目前仅用于UIMain，若其他界面需要使用，需要调整
function MessageInfo.ReSetBlueRootParent(parent)
    MessageInfo.message_info_blue_image_layout:LeaveParent()
    parent:AddChild(MessageInfo.message_info_blue_image_layout)
end

function MessageInfo.ShowMsgBlueImage(msg_datas)
    if not msg_datas then
        return
    end

    local arr = {}
    if type(msg_datas) == "string" then
        arr[1] = msg_datas
    else
        arr = msg_datas
    end
    local info_root = MessageInfo.message_info_blue_image_layout
    local root = display.newScale9()
    root:SetFileInfo("Data/Art/UI_new/func_common_scale9.plist")
    root:SetFrame("duihua_bg",{x = 8, y = 8, w = 48, h = 48})

    -- 确定大小,上下各加10
    local totalHeight = 10
    local width = 210
    
    local text = nil
    for i=1,#arr do
        text = arr[i]
        local rich_text = UIHelper.CreateRichText(text, width)
        root:AddChild(rich_text)
        arr[i] = rich_text
        totalHeight = totalHeight + rich_text:GetSize().y
    end
    totalHeight = totalHeight + 10
    root:SetContentSize(cc.p(width,totalHeight))
    root:SetAnchorPoint(cc.p(0, 0))
    root:SetLocalPos(cc.p(- width/2, -128 - totalHeight))

    -- 添加小三角
    local sprite = display.newFrame()
    sprite:SetFileInfo("Data/Art/UI_new/func_common_scale9.plist")
    sprite:SetAnchorPoint(cc.p(0.5, 0.5))
    sprite:SetFrame("duihua_fangxiang")
    sprite:SetLocalRotate(180)
    root.arr = sprite
    root:AddChild(sprite)
    sprite:SetLocalPos(cc.p( 7 - sprite:GetRect().w / 2, totalHeight / 2))

    -- 开始确定文字的位置
    local rich_text = nil
    local size = nil
    totalHeight = totalHeight - 10
    for i=1,#arr do
        rich_text = arr[i]
        size = rich_text:GetSize()
        totalHeight = totalHeight - size.y
        rich_text:SetLocalPos(cc.p(width / 2 - size.x / 2,totalHeight))
    end

    info_root:AddChild(root)
    info_root:BreakPlay()
    info_root:Show()
    return root,arr
end

function MessageInfo.SetMsgBlueImageVisible(visible)
    if visible then
        MessageInfo.message_info_blue_image_layout:Show()
    else
        MessageInfo.message_info_blue_image_layout:Hide()
    end
end

function MessageInfo.ClearAllBlueImage()
   WEvtMessageInfo.ClearAllMessage()
   FeatMgr.SafeRemoveAutoTask()
   local count = MessageInfo.message_info_blue_image_layout:GetChildNum()
   local child = nil
   for i=0,count - 1 do
        child = MessageInfo.message_info_blue_image_layout:GetChildAt(i)
        if child then
            child:RemoveAllAction()
            child:LeaveParent()
            child:UnActive()
        end
   end
   MainUI.ClearGuideHornorUI()
end
