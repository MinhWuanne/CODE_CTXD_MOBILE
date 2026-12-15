
UIbg = UIbg or {}

local BgNode  = nil
local BgFrame = nil
local BgFile  = nil
local BgRes   = nil

local function set_bg(ui, file, res, node, frame)
    assert(ui)
    assert(node)
    assert(frame)
    --
    ui:AddChild(node)
    --
    frame:SetImageFileInfo(file)
    frame:SetImageInfo(res)
    --
    node:UseShader(ShaderType.null, true)
end

local function get_frame_file(file, res)
    if "" == file or "" == res then
        return ""
    elseif string.find(file, ".plist") then
        return file
    elseif string.find(file, ".module") then
        local path = string.sub(file, 0, string.find(file, "/[^/]*$"))
        return path .. res .. ".plist"
    else
        assert(false, "UIbg file error")
    end
end

function UIbg.Init()
    BgNode  = wolf.UnitUIMgr:CreateUITemplate("common_pic")
    BgFrame = wolf.UnitUIMgr:GetUINode(BgNode, "pic")
    BgFile  = ""
    BgRes   = ""
    BgNode:NotReleaseByParent()
end

function UIbg.Free()
    if BgNode then
        BgNode:UnActive()
    end
    BgNode  = nil
    BgFrame = nil
    BgFile  = nil
    BgRes   = nil
end

-- ui   (ui节点)
-- file (文件)
-- res  (资源)
function UIbg.SetBG(ui, file, res)
    set_bg(ui, file, res, BgNode, BgFrame)
    local cur_frame = get_frame_file(file, res)
    local old_frame = get_frame_file(BgFile, BgRes)
    if cur_frame ~= old_frame then
        wolf.FrameMgr:GetInstance():RemoveFileImage(old_frame)
        BgFile = file
        BgRes  = res
    end
end
