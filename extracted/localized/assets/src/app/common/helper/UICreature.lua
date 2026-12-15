UICreature = UICreature or {}

local creaturesMap

local function _SetImageTransform(templateNode, pos, posOffest, dirL, flipX)
    if nil == pos   then pos   = cc.p(0, 0) end
    if nil == dirL  then dirL  = true       end    
    if nil == flipX then flipX = false      end

    local size = templateNode.imageNode:GetSize()

    if flipX then
        templateNode.imageNode:SetLocalScale(cc.p(-1, 1))
        templateNode.imageNode:SetLocalPos(cc.p(size.x, 0))
    else
        templateNode.imageNode:SetLocalScale(cc.p(1, 1))
        templateNode.imageNode:SetLocalPos(cc.p(0, 0))
    end

    if not dirL then
        pos.x = - (size.x + pos.x)
    end

    if posOffest then
        pos = cc.pAdd(pos, posOffest)
    end

    templateNode:SetLocalPos(pos)
    
    return size
end

local function _ReleaseCreatureInfo(creatureInfo)
    creatureInfo.templateNode:LeaveParent()

    creatureInfo.templateNode.imageNode:SetImageInfo("")
    if creatureInfo.creatureExist then
        wolf.CreatureMgr:GetInstance():RemoveFileImage(creatureInfo.file)
    else
        wolf.FrameMgr:GetInstance():RemoveFileImage(creatureInfo.file)
    end

    creatureInfo.templateNode:UnActive()
end

------------------------------------------------------------------

function UICreature.Init()
    creaturesMap = {}
end

function UICreature.Free()
    UICreature.ReleaseAll()
    creaturesMap = nil
end

function UICreature.Set(key, ui, static, champId, heroConfigTarget, dirL, posOffest, releaseOthersWithSameKey)
    local pic = HeroConfig.GetName(champId)
    local creatureFile = "Data/Art/Creature/hero/" .. pic .. ".CreaExport/" .. pic .. "_character_data.creature_pack"
    local creatureStaticFile = "Data/Art/Creature/hero/" .. pic .. ".CreaExport/" .. pic .. "_character_data_idle.creature_pack"

    local file, pos, flipX, creatureExist
    if static then
        file = creatureStaticFile
        creatureExist = cc.FileUtils:getInstance():isFileExist(file)
        if not creatureExist then
            file = creatureFile
            creatureExist = cc.FileUtils:getInstance():isFileExist(file)
        end
    else
        file = creatureFile
        creatureExist = cc.FileUtils:getInstance():isFileExist(file)
        if not creatureExist then
            file = creatureStaticFile
            creatureExist = cc.FileUtils:getInstance():isFileExist(file)
            static = true
        end
    end
 
    if creatureExist then
        pos = HeroConfig.GetPos(champId, heroConfigTarget or HeroConfig.TARGET.Creature)
        flipX = HeroConfig.GetFlipX(champId, heroConfigTarget or HeroConfig.TARGET.Creature)
    else
        file = "Data/Art/Frame/pic/hero/" .. pic .. ".plist"
        pos = HeroConfig.GetPos(champId, heroConfigTarget or HeroConfig.TARGET.DEFAULT)
        flipX = HeroConfig.GetFlipX(champId, heroConfigTarget or HeroConfig.TARGET.DEFAULT)
    end

    if not dirL then
        flipX = not flipX
    end

    local creatureInfo = nil

    if nil == creaturesMap[key] then
        creaturesMap[key] = {}
    
    else
        local t
        for i = #creaturesMap[key], 1, -1 do
            t = creaturesMap[key][i]
            if t.ui == ui then
                creatureInfo = t
                if creatureInfo.file ~= file then
                    if creatureInfo.creatureExist then
                        wolf.CreatureMgr:GetInstance():RemoveFileImage(creatureInfo.file)
                    else
                        wolf.FrameMgr:GetInstance():RemoveFileImage(creatureInfo.file)
                    end
                end
            
                if not releaseOthersWithSameKey then
                    break
                end
         
            elseif releaseOthersWithSameKey then
                _ReleaseCreatureInfo(table.remove(creaturesMap[key], i))
            end
        end
    end

    if nil == creatureInfo then
        creatureInfo = {}
        creatureInfo.ui = ui
        creatureInfo.templateNode = wolf.UnitUIMgr:CreateUITemplate("common_pic")
        creatureInfo.templateNode:NotReleaseByParent()
        creatureInfo.templateNode.imageNode = wolf.UnitUIMgr:GetUINode(creatureInfo.templateNode, "pic")
        table.insert(creaturesMap[key], creatureInfo)

        ui:AddChild(creatureInfo.templateNode)
    end

    creatureInfo.templateNode:UseShader(ShaderType.null, true)

    if file ~= creatureInfo.file then
        creatureInfo.file = file
        creatureInfo.creatureExist = creatureExist
        creatureInfo.templateNode.imageNode:SetImageFileInfo(creatureInfo.file)   
        if creatureExist then
            creatureInfo.templateNode.imageNode:SetImageInfo("default")
            creatureInfo.templateNode.imageNode:SetImageScale(HeroConfig.GetScale(champId, heroConfigTarget or HeroConfig.TARGET.Creature))
            if static then
                creatureInfo.templateNode.imageNode:GetImage():GetCreature():Stop()
            end
        else
            creatureInfo.templateNode.imageNode:SetImageInfo(pic)
            creatureInfo.templateNode.imageNode:SetImageScale(1)
        end
    end

    return _SetImageTransform(creatureInfo.templateNode, pos, posOffest, dirL, flipX), creatureInfo.creatureExist
end

function UICreature.Play(key, ui)
    if creaturesMap[key] then
        for _, creatureInfo in pairs(creaturesMap[key]) do
            if creatureInfo.ui == ui then
                if creatureInfo.creatureExist then
                    creatureInfo.templateNode.imageNode:GetImage():GetCreature():Play("default")
                end
                break
            end
        end
    end
end

function UICreature.Stop(key, ui)
    if creaturesMap[key] then
        for _, creatureInfo in pairs(creaturesMap[key]) do
            if creatureInfo.ui == ui then
                if creatureInfo.creatureExist then
                    creatureInfo.templateNode.imageNode:GetImage():GetCreature():Stop()
                end
                break
            end
        end
    end
end

function UICreature.Release(key, ui)
    if creaturesMap and creaturesMap[key] then
        if ui then
            for i, creatureInfo in pairs(creaturesMap[key]) do
                if creatureInfo.ui == ui then
                    _ReleaseCreatureInfo(creatureInfo)
                    table.remove(creaturesMap[key], i)
                    break
                end
            end
        else
            for _, creatureInfo in pairs(creaturesMap[key]) do
                _ReleaseCreatureInfo(creatureInfo)
            end
            creaturesMap[key] = nil
        end
    end
end

function UICreature.ReleaseAll()
    for key, ui in pairs(creaturesMap) do
        UICreature.Release(key)
    end
end
