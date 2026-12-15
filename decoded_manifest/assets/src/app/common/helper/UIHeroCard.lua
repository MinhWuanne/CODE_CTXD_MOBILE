UIHeroCard = UIHeroCard or {}

function UIHeroCard.SetPanelCardUI(panel_card, hero_def)
    if nil == hero_def then return end
    local quality = hero_def.quality
    panel_card:SetUIState(hero_def.lv > 0)

    local label_lv = wolf.UnitUIMgr:GetUINode(panel_card, "label_lv")
    label_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), hero_def.lv))
    label_lv:Hide()
    local label_name = wolf.UnitUIMgr:GetUINode(panel_card, "label_name")
    local name = wolf.TranslateMgr:GetInstance():GetText(hero_def.name)
    if hero_def.quality_lv > 1 then
        name = name.."+"..(hero_def.quality_lv - 1)
    end
    label_name:SetTextStr(name)
    label_name:SetTextTemplate("new_" .. Utils.GetQuality(quality))

    local label_name_n = wolf.UnitUIMgr:GetUINode(panel_card, "label_name_n")
    label_name_n:Hide()

    local icon = wolf.UnitUIMgr:GetUINode(panel_card, "clip/icon")
    icon:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    icon:SetImageInfo(hero_def.pic)
    icon:SetLocalScale(1.25)
    local img_frame = wolf.UnitUIMgr:GetUINode(panel_card, "img_frame")
    if hero_def.batch >= 1 then
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_def.aptitude) .. "_" .. (hero_def.batch))
    else
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_def.aptitude))
    end

    local img_bz = wolf.UnitUIMgr:GetUINode(panel_card, "img_bz")
    local static_data = Config.GetData("hero")
    for _, hero_data in pairs(static_data) do
        if tonumber(hero_data.id) == hero_def.hero_id then
            img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))
            break
        end
    end

    -- local panel_star = wolf.UnitUIMgr:GetUINode(panel_card, "star")
    -- panel_star:Hide()
    -- Utils.ShowStar(panel_star, hero_def.star, false)
end

function UIHeroCard.ResetPanelCardUI( panel_card )
    -- local image_hero = wolf.UnitUIMgr:GetUINode(panel_card, "Mask/Image_hero")
    -- image_hero:Hide()
    -- local rich_name = wolf.UnitUIMgr:GetUINode(panel_card, "rich_name")
    -- rich_name:SetTextStr("")
    -- local box_stars = wolf.UnitUIMgr:GetUINode(panel_card, "Box_stars")
    -- box_stars:SetItemNum(0)
end
