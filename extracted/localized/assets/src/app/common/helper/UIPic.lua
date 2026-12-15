
UIPic = UIPic or {}

local PicPath = "Data/Art/Frame/pic/"
local PicMode = {}
PicMode[1] = "card/"
PicMode[2] = "hero/"
local PicSuffix = ".plist"

local PicNode  = nil
local PicFrame = nil
local PicFile  = nil

local PicNodeMult  = {}
local PicFrameMult = {}
local PicFileMult  = {}

local function get_frame_file(_type, pic)
    return PicPath .. PicMode[_type] .. pic .. PicSuffix
end

local function set_pic(ui, _type, pic, pos, flipX, dirL, pic_node, pic_frame)
    assert(ui)
    assert(pic_node)
    assert(pic_frame)
    assert(PicType.card == _type or PicType.hero == _type)
    if nil == pos   then pos   = cc.p(0, 0) end
    if nil == flipX then flipX = false      end
    if nil == dirL  then dirL  = true       end
    --
    ui:AddChild(pic_node)
    --
    local file = get_frame_file(_type, pic)
    pic_frame:SetImageFileInfo(file)
    pic_frame:SetImageInfo(pic)
    --
    pic_node:UseShader(ShaderType.null, true)
    --
    local size = pic_frame:GetSize()
    --
    if flipX then
        pic_frame:SetLocalScale(cc.p(-1, 1))
        pic_frame:SetLocalPos(cc.p(size.x, 0))
    else
        pic_frame:SetLocalScale(cc.p(1, 1))
        pic_frame:SetLocalPos(cc.p(0, 0))
    end
    --
    if dirL then
        pic_node:SetLocalPos(pos)
    else
        pic_node:SetLocalPos(cc.p(-(size.x+pos.x), pos.y))
    end
    --
    return size
end

function UIPic.Init()
    PicNode  = wolf.UnitUIMgr:CreateUITemplate("common_pic")
    PicFrame = wolf.UnitUIMgr:GetUINode(PicNode, "pic")
    PicFile  = ""
    PicNode:NotReleaseByParent()
    --
    for i=1,2 do
        PicNodeMult[i]  = {}
        PicFrameMult[i] = {}
        PicFileMult[i]  = {}
    end
end

function UIPic.Free()
    if PicNode then
        PicNode:UnActive()
    end
    PicNode  = nil
    PicFrame = nil
    PicFile  = nil
    --
    for __,list in pairs(PicNodeMult) do
        for __,node in pairs(list) do
            node:UnActive()
        end
    end
    PicNodeMult  = {}
    PicFrameMult = {}
    PicFileMult  = {}
end

-- ui    (ui节点)
-- _type (Common PicType)
-- pic   (英雄名)
-- pos   (偏移值，不填默认0,0)
-- flipX (图片是否左右翻转)
-- dirL  (偏移值是否参考左下角)
function UIPic.SetPic(ui, _type, pic, pos, flipX, dirL)
    if PicNode:InRenderTree() and ui ~= PicNode:GetParent() then
        print("UIPic.SetPic InRenderTree, use CreatePicMult, size:" .. table.GetN(PicNodeMult[2]))
        local var = nil
        for _var,node in pairs(PicNodeMult[2]) do
            if ui == node:GetParent() then
                var = _var
                break
            end
        end
        if var then
            return set_pic(ui, _type, pic, pos, flipX, dirL, PicNodeMult[2][var], PicFrameMult[2][var])
        else
            return UIPic.CreatePicMult(ui, _type, pic, pos, flipX, dirL, 2)
        end
    else
        UIPic.ReleasePicMult(2)
        --
        local size = set_pic(ui, _type, pic, pos, flipX, dirL, PicNode, PicFrame)
        local file = get_frame_file(_type, pic)
        if file ~= PicFile then
            wolf.FrameMgr:GetInstance():RemoveFileImage(PicFile)
            PicFile = file
        end
        return size
    end
end

-- 需要多个pic时使用，用完后需要主动释放
function UIPic.CreatePicMult(ui, _type, pic, pos, flipX, dirL, level)
    if not level or "number" ~= type(level) or 2 ~= level then level = 1 end
    --
    local pic_node  = wolf.UnitUIMgr:CreateUITemplate("common_pic")
    local pic_frame = wolf.UnitUIMgr:GetUINode(pic_node, "pic")
    local pic_file  = get_frame_file(_type, pic)
    --
    pic_node:NotReleaseByParent()
    --
    table.insert(PicNodeMult[level],  pic_node)
    table.insert(PicFrameMult[level], pic_frame)
    table.insert(PicFileMult[level],  pic_file)
    --
    return set_pic(ui, _type, pic, pos, flipX, dirL, pic_node, pic_frame)
end

function UIPic.ReleasePicMult(level)
    if not level or "number" ~= type(level) or 2 ~= level then level = 1 end
    --
    for __,data in pairs(PicFrameMult[level]) do
        data:SetImageInfo("")
    end
    --
    for __,data in pairs(PicNodeMult[level]) do
        data:UnActive()
    end
    --
    for __,data in pairs(PicFileMult[level]) do
        wolf.FrameMgr:GetInstance():RemoveFileImage(data)
    end
    --
    PicNodeMult[level]  = {}
    PicFrameMult[level] = {}
    PicFileMult[level]  = {}
end
