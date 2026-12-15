
Utils = Utils or {}

function Utils.GetStrToolInstance( )
    if not Utils.strUtils then
        Utils.strUtils = require "src.app.roleInfo.view.StrUtils"
    end
    return Utils.strUtils
end

-- 获得势力颜色
function Utils.GetAreaColor(id)
    -- 1.魏;2.蜀;3.吴;3.蛮
    if 1 == id then
        return cc.c4b(0, 194, 255, 255)
    elseif 2 == id then
        return cc.c4b(255, 0, 0, 255)
    elseif 3 == id then
        return cc.c4b(115, 247, 88, 255)
    elseif 4 == id then
        return cc.c4b(182, 83, 234, 255)
    elseif 5 == id then
        return cc.c4b(255, 255, 19, 255)
    elseif 7 == id then
        return cc.c4b(255, 255, 19, 255)
    elseif 8 == id then
        return cc.c4b(16,16,16,120)
    else
        return cc.c4b(255, 255, 255, 255)
    end
end

function Utils.GetAreaColorTemplate(id)
    -- 1.魏;2.蜀;3.吴;3.蛮
    if 1 == id then
        return wolf.FontMgr:GetInstance():GetFTColor("0, 194, 255")
    elseif 2 == id then
        return wolf.FontMgr:GetInstance():GetFTColor("255, 0, 0")
    elseif 3 == id then
        return wolf.FontMgr:GetInstance():GetFTColor("115, 247, 88")
    elseif 4 == id then
        return wolf.FontMgr:GetInstance():GetFTColor("182, 83, 234")
    elseif 8 == id then
        return wolf.FontMgr:GetInstance():GetFTColor("16,16,16")
    else
        return wolf.FontMgr:GetInstance():GetFTColor("255, 255, 255")
    end
end

function Utils.GetQualityColor(quality)
    if nil == quality or 0 == quality or 1 == quality then
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_white")
    elseif 2 == quality then
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_green")
    elseif 3 == quality then
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_blue")
    elseif 4 == quality then
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_purple")
    elseif 5 == quality then
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_orange")
    elseif 6 == quality then
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_red")
    else
        return wolf.FontMgr:GetInstance():GetFTColor("ui_icon_title_white")
    end
end

function Utils.GetQualityBoxImg(quality)
    if nil == quality or 0 == quality or 1 == quality then
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    elseif 2 == quality then
        return "icon_daoju_120_green","common_buzhen_di2","common_buzhen_xian2"
    elseif 3 == quality then
        return "icon_daoju_120_blue","common_buzhen_di3","common_buzhen_xian3"
    elseif 4 == quality then
        return "icon_daoju_120_purple","common_buzhen_di4","common_buzhen_xian4"
    elseif 5 == quality then
        return "icon_daoju_120_orange","common_buzhen_di5","common_buzhen_xian5"
    elseif 6 == quality then
        return "icon_daoju_120_red","common_buzhen_di6","common_buzhen_xian6"
    else
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    end
end


function Utils.GetNameBgByQuality( quality )
    if nil == quality or 0 == quality or 1 == quality then
        return "common_pinzhi_white"
    elseif 2 == quality then
        return "common_pinzhi_green"
    elseif 3 == quality then
        return "common_pinzhi_blue"
    elseif 4 == quality then
        return "common_pinzhi_purple"
    elseif 5 == quality then
        return "common_pinzhi_orange"
    elseif 6 == quality then
        return "common_pinzhi_red"
    else
        return "common_pinzhi_hui"
    end
end


function Utils.UpdateFontColorByQuality(txt, quality, prefix, word)
    if not prefix then
        prefix = "ui_icon_title_"
    end
    local color = Utils.GetQuality(quality)
    local template = prefix .. color
    txt:SetTextTemplate(template)
    if word then
        txt:SetTextStr(word or "")
    end
end

function Utils.GetQualityColorName(aptitude, quality_lv, has_sub_lv)
    local color = Utils.GetColorByAptitude(aptitude)
    local color_name = "hero_quality_aptitude_" .. color
    if has_sub_lv then
        if 0 ~= quality_lv then
            color_name = Utils.GetString(color_name) .. "+" .. quality_lv
        end
    end
    return color_name
end

-- 获得势力名称
function Utils.GetAreaName(id)
    -- 1.魏;2.蜀;3.吴;4.蛮、群
    if 1 == id then
        return "san_slg_wei"
    elseif 2 == id then
        return "san_slg_shu"
    elseif 3 == id then
        return "san_slg_wu"
    elseif 4 == id then
        return "san_slg_man"
    elseif 5 == id then
        return "san_slg_huang"
    elseif 6 == id then
        return "san_slg_han"
    elseif 7 == id then
        return "san_slg_zheng"
    elseif 8 == id then
        return " "
    else
        return "san_slg_wei"
    end
end

function Utils.GetSpecialAreaName(id)
    -- 1.魏;2.蜀;3.吴;4.蛮、群
    if 1 == id then
        return "san_slg_wei"
    elseif 2 == id then
        return "san_slg_shu"
    elseif 3 == id then
        return "san_slg_wu"
    elseif 4 == id then
        return "san_slg_man"
    elseif 5 == id then
        return "san_slg_huang"
    elseif 6 == id then
        return "san_slg_han"
    elseif 7 == id then
        return "san_slg_zheng"
    elseif 8 == id then
        return "san_slg_qun"
    else
        return "san_slg_wei"
    end
end

-- 获得势力名称
function Utils.GetAreaName2(id)
    -- 1.魏;2.蜀;3.吴;4.蛮、群
    if 1 == id then
        return "san_slg_wei_2"
    elseif 2 == id then
        return "san_slg_shu_2"
    elseif 3 == id then
        return "san_slg_wu_2"
    elseif 4 == id then
        return "san_slg_man_2"
    elseif 5 == id then
        return "san_slg_huangjin_2"
    elseif 7 == id then
        return "san_slg_zheng_2"
    elseif 8 == id then
        return " "
    else
        return "san_slg_wei_2"
    end
end

-- Area(force_id/势力/魏蜀吴蛮)不同于nation(nation/武将的一个属性/魏蜀吴群)
-- 括号里的force_id/nation是配置表中的字段，也是服务器一般发过来的变量名
function Utils.GetNationName(id)
    -- 1.魏;2.蜀;3.吴;4.群
    if 1 == id then
        return "san_slg_wei"
    elseif 2 == id then
        return "san_slg_shu"
    elseif 3 == id then
        return "san_slg_wu"
    elseif 4 == id then
        return "san_slg_qun"
    elseif 8 == id then
        return " "
    else
        return "san_slg_wei"
    end
end

function Utils.GetMapNationName( nation )
    if SanNation.WEI == nation then
        return "san_slg_wei"
    elseif SanNation.SHU == nation then
        return "san_slg_shu"
    elseif SanNation.WU == nation then
        return "san_slg_wu"
    elseif SanNation.OTHER == nation then
        return "san_slg_man"
    elseif SanNation.Huang == nation then
        return "san_slg_huang"
    else
        return ""
    end
end

function Utils.GetNationIcon(id)
    -- 1.魏;2.蜀;3.吴;4.群
    if 1 == id then
        return "common_zhenying_wei"
    elseif 2 == id then
        return "common_zhenying_shu"
    elseif 3 == id then
        return "common_zhenying_wu"
    elseif 4 == id then
        return "common_zhenying_qun"
    elseif 8 == id then
        return "common_zhenying_han_hw"
    else
        return "common_zhenying_wei"
    end
end

function Utils.GetNationAliasIcon(forceId)
    -- 1.魏;2.蜀;3.吴;4.群
    if 1 == forceId then
        return "common_zhenying_yuan_wei"
    elseif 2 == forceId then
        return "common_zhenying_yuan_shu"
    elseif 3 == forceId then
        return "common_zhenying_yuan_wu"
    elseif 4 == forceId then
        return "common_zhenying_yuan_man"
    elseif 5 == forceId then
        return "common_zhenying_yuan_huangjinjun"
    elseif 7 == forceId then
        return "common_zhenying_yuan_huangjinjun"
    elseif 8 == forceId then
        return "common_zhenying_yuan_han2"
    else
        return "common_zhenying_yuan_wei"
    end
end

function Utils.GetAliasByForceId(forceId)
    if forceId > 0 and forceId <= 3 then
        for _, info in pairs(PlayerData.forceInfo) do
            if info.forceId then
                if forceId == info.forceId then
                    if info.forceName and "" ~= info.forceName then
                        return info.forceName or ""
                    else
                        return Utils.GetString(Utils.GetAreaName(forceId)) or ""
                    end
                end
            else
                return Utils.GetString(Utils.GetAreaName(forceId)) or ""
            end
        end
        return ""
    else
        return Utils.GetAreaName(forceId)
    end
end

-- 暂只支持本服
--@ node
--@ forceId: 势力Id
--@ alias: 国号名称
function Utils.GetNationAlias(node, forceId, alias, offset)
    if node then
        node:SetImageFileInfo("Data/Art/UI_new/func_common_other.plist")
        node:SetImageInfo(Utils.GetNationAliasIcon(forceId))
    else
        node = display.newFrame()
        node:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        node:SetFrame(Utils.GetNationAliasIcon(forceId))
    end
    local size = node:GetRect()
    if not alias or "" == alias then
        -- alias = Utils.GetNationName(forceId)
        alias = Utils.GetAliasByForceId(forceId)
    end
    local richText = node:GetChildByName("NATION_ALIAS")
    if not richText then
        richText = wolf.UnitUIMgr:CreateUITemplate("ui_richtext", true)
        UIHelper.SetUISize(richText, size.w, size.h)
        richText:SetCreateRenderLayer(true)
        richText:SetRenderLayer(999)

        richText:SetLocalPos(offset ~= nil and offset or cc.p(-1, -1))
        richText:GetRichText():SetHorAligment(1)
        richText:GetRichText():Format()
        node:AddChild(richText)
        richText:SetNodeName("NATION_ALIAS")
    end
    richText:SetTextStr(Utils.GenerateHtmlStr({alias, "new_zhanyi_title", 40}))
    return node
end

function Utils.GetNationIconHW(id)
    -- 1.魏;2.蜀;3.吴;4.蛮族;5.黄巾军
    local sfx = ""
    if 1 == id then
        return "common_zhenying_wei"..sfx
    elseif 2 == id then
        return "common_zhenying_shu"..sfx
    elseif 3 == id then
        return "common_zhenying_wu"..sfx
    elseif 4 == id then
        return "common_zhenying_qun"..sfx
    elseif 5 == id then
        return "common_zhenying_huangjinjun"..sfx
    elseif 7 == id then
        return "common_zhenying_zheng"..sfx
    elseif 8 == id then
        return "common_zhenying_han_hw"
    else
        return "common_zhenying_wei"..sfx
    end
end

function Utils.GetForceIcon(id)
    -- 1.魏;2.蜀;3.吴;4.蛮
    if 1 == id then
        return "common_zhenying_wei"
    elseif 2 == id then
        return "common_zhenying_shu"
    elseif 3 == id then
        return "common_zhenying_wu"
    elseif 4 == id then
        return "common_zhenying_man"
    elseif 5 == id then
        return "common_zhenying_huangjinjun"
    elseif 7 == id then
        return "common_zhenying_zheng"
    elseif 8 == id then
        return "common_zhenying_han_hw"
    else
        return "common_zhenying_wei"
    end
end

function Utils.GetNationCapital(forceId)
    if 1 == forceId then
        return "world_addr_luoyang"
    elseif 2 == forceId then
        return "world_addr_chengdu"
    elseif 3 == forceId then
        return "world_addr_jianye"
    else
        return "world_addr_luoyang"
    end
end

function Utils.GetForceFontTemplate(id)
    -- 1.魏;2.蜀;3.吴;4.蛮
    if 1 == id then
        return "new_wei"
    elseif 2 == id then
        return "new_shu"
    elseif 3 == id then
        return "new_wu"
    elseif 4 == id then
        return "new_man"
    elseif 5 == id then
        return "new_huangjin"
    elseif 7 == id then
        return "new_zheng"
    else
        return "new_wei"
    end
end

function Utils.GetMapNationIcon(id)
    -- 1.魏;2.蜀;3.吴;4.蛮族;5.黄巾军
    local sfx = "_dl"
    
    if 1 == id then
        return "common_zhenying_wei"..sfx
    elseif 2 == id then
        return "common_zhenying_shu"..sfx
    elseif 3 == id then
        return "common_zhenying_wu"..sfx
    elseif 4 == id then
        return "common_zhenying_man"..sfx
    elseif 5 == id then
        return "common_zhenying_huangjinjun"..sfx
    elseif 7 == id then
        return "common_zhenying_zheng"..sfx
    elseif 8 == id then
        return "common_zhenying_han_hw"
    else
        return "common_zhenying_wei"..sfx
    end
end

function Utils.GetMapNationIconNew(id)
    -- 1.魏;2.蜀;3.吴;4.蛮族;5.黄巾军
    local sfx = "_dl"
    if 1 == id then
        return "shijie_guojia_icon_wei"..sfx
    elseif 2 == id then
        return "shijie_guojia_icon_shu"..sfx
    elseif 3 == id then
        return "shijie_guojia_icon_wu"..sfx
    elseif 4 == id then
        return "shijie_guojia_icon_man"..sfx
    elseif 5 == id then
        return "shijie_guojia_icon_huang"..sfx
    elseif 7 == id then
        return "shijie_guojia_icon_zheng"..sfx
    elseif 8 == id then
        return "shijie_guojia_icon_han_hw"
    else
        return "shijie_guojia_icon_wei"..sfx
    end
end

--获取连杀模板
function Utils.GetMultkillTmp(killnum)
    local multkill = {
        [1] = {2, 3,   "new_green2" },
        [2] = {4, 5,   "new_blue2"  },
        [3] = {6, 8,   "new_purple2"},
        [4] = {9, 12,  "new_orange2"},
        [5] = {13,1000,"new_red2"},
    }

    for k,v in pairs(multkill) do
        if killnum >= v[1] and killnum <= v[2] then
            return v[3]
        end
    end
    return "new_white2"
end

--获取连杀颜色
function Utils.GetMultkillColor(killnum)
    local multkill = {
        [1] = {2, 3},
        [2] = {4, 5},
        [3] = {6, 8},
        [4] = {9, 12},
        [5] = {13,1000},
    }

    for k,v in pairs(multkill) do
        if killnum >= v[1] and killnum <= v[2] then
            return Utils.GetQualityColor(k)
        end
    end
    return Utils.GetQualityColor(0)
end

function Utils.GetHeroInfo( hero_id , key )
    print("GetHeroInfo: ".. hero_id.." . "..key)
    local result = Config.tCHAMP_ID[tostring(hero_id)]
    if result and key then
        print("enter")
        result = result[key]
    end
    print(result)
    return result
end

function Utils.GetHeroFunctions(role)
    -- 1.攻;2.防;3.辅
    if 1 == role then
        return "san_slg_gong"
    elseif 2 == role then
        return "san_slg_fang"
    elseif 3 == role then
        return "san_slg_fu"
    else
        return "san_slg_gong"
    end
end

function Utils.GetForceName(id)
    -- 1.魏;2.蜀;3.吴;4.蛮族
    if 1 == id then
        return "wei"
    elseif 2 == id then
        return "shu"
    elseif 3 == id then
        return "wu"
    elseif 4 == id then
        return "man"
    elseif 5 == id then
        return "huangjin"
    elseif 8 == id then
        return " "
    else
        return "wei"
    end
end

function Utils.GetHeroArms(role, prefix)
    -- 1.攻;2.防;3.辅
    prefix = prefix or "icon_bingzhong_"
    if 1 == role then
        return prefix .. "gongji"
    elseif 2 == role then
        return prefix .. "fangyu"
    elseif 3 == role then
        return prefix .. "fuzhu"
    else
        return prefix .. "gongji"
    end
end

function Utils.GetTerrainName(type)
    if 1 == type then
        return "san_slg_terrain_1"
    elseif 2 == type then
        return "san_slg_terrain_2"
    elseif 3 == type then
        return "san_slg_terrain_3"
    elseif 4 == type then
        return "san_slg_terrain_4"
    else
        return ""
    end
end

function Utils.GetTerrainIcon(type)
    if 1 == type then
        return "shijie_icon_dixing_chengchi"
    elseif 2 == type then
        return "shijie_icon_dixing_shandi"
    elseif 3 == type then
        return "shijie_icon_dixing_shuiyu"
    elseif 4 == type then
        return "shijie_icon_dixing_pingyuan"
    else
        return ""
    end
end

function Utils.GetNationName_2(nation)
    if SanNation.WEI == nation then
        return "san_slg_wei_2"
    elseif SanNation.SHU == nation then
        return "san_slg_shu_2"
    elseif SanNation.WU == nation then
        return "san_slg_wu_2"
    elseif SanNation.OTHER == nation then
        return "san_slg_other_nation"
    else
        return ""
    end
end

-- 获得势力代号
function Utils.GetAreaType(type)
    -- 1.魏;2.蜀;3.吴;4.蛮
    if 1 == tonumber(type) then
        return "wei"
    elseif 2 == tonumber(type) then
        return "shu"
    elseif 3 == tonumber(type) then
        return "wu"
    elseif 4 == tonumber(type) then
        return "man"
    elseif 5 == tonumber(type) then
        return "huangjin"
    elseif 6 == tonumber(type) then
        return "han"
    elseif 7 == tonumber(type) then
        return "zheng"
    elseif 8 == tonumber(type) then
        return "common2"
    else
        return "wei"
    end
end

-- 获取国家代号
function Utils.GetNationType(type)
    -- 1.魏;2.蜀;3.吴;4.群
    if 1 == type then
        return "wei"
    elseif 2 == type then
        return "shu"
    elseif 3 == type then
        return "wu"
    elseif 4 == type then
        return "qun"
    elseif 8 == tonumber(type) then
        return " "
    else
        return "wei"
    end
end

-- 获取武将类型
function Utils.GetRoleType(type)
    -- 1.攻;2.守;3.辅
    if 1 == type then
        return "gong"
    elseif 2 == type then
        return "fang"
    elseif 3 == type then
        return "fu"
    else
        return "gong"
    end
end

-- 获得兵种代号
function Utils.GetUnitType(id)
    -- 1.步;2.弓;3.骑;4.车
    if 1 == id then
        return "bu"
    elseif 2 == id then
        return "gong"
    elseif 3 == id then
        return "qi"
    elseif 4 == id then
        return "che"
    else
        return "bu"
    end
end

-- 根据向量获得方向代号
function Utils.GetDir(x, y)
    -- 目前4方向
    -- 以x轴为角度0，逆时针计算
    --   0- 90 : 1
    --  90-180 : 3
    -- 180-270 : 5
    -- 270-360 : 7
    if x > 0 then
        if y > 0 then
            return 1
        else
            return 7
        end
    else
        if y > 0 then
            return 3
        else
            return 5
        end
    end
end

-- 获取人物状态
function Utils.GetRoleState(state)
    if WTag.UNIT_IDLE == state then
        return "world_unit_idle"
    elseif WTag.UNIT_MOVE == state then
        return "world_unit_move"
    elseif WTag.UNIT_BATTLE == state then
        return "world_unit_battle"
    elseif WTag.UNIT_FIGHT == state then
        return "world_unit_fight"
    elseif WTag.UNIT_DUEL == state then
        return "world_unit_duel"
    elseif WTag.UNIT_LEVY == state then
        return "world_unit_levy"
    else
        return "world_unit_unknown"
    end
end

-- 获取品质颜色
function Utils.GetQuality(quality)
    if     1 == quality then
        return "white"
    elseif 2 == quality then
        return "green"
    elseif 3 == quality then
        return "blue"
    elseif 4 == quality then
        return "purple"
    elseif 5 == quality then
        return "orange"
    elseif 6 == quality then
        return "red"
    elseif 7 == quality then
        return "golden"
    elseif 8 == quality then
        return "platinum"
    elseif 9 == quality then
        return "shenjiang"
    elseif 21 == quality then
        return "blue"
    elseif 22 == quality then
        return "green"
    elseif 23 == quality then
        return "purple"
    elseif 24 == quality then
        return "reduceD"
    elseif 25 == quality then
        return "att"
    else
        return "white"
    end
end

-- 获取品质颜色
function Utils.GetQuality2(quality)
    if     1 == quality then
        return "white"
    elseif 2 == quality then
        return "green"
    elseif 3 == quality then
        return "blue"
    elseif 4 == quality then
        return "purple"
    elseif 5 == quality then
        return "orange"
    elseif 6 == quality then
        return "red"
    elseif 7 == quality then
        return "golden"
    elseif 8 == quality then
        return "platinum"
    elseif 9 == quality then
        return "shenjiang"
    elseif 21 == quality then
        return "navy"
    elseif 22 == quality then
        return "cyan"
    elseif 23 == quality then
        return "pink"
    elseif 24 == quality then
        return "reduceD"
    elseif 25 == quality then
        return "att"
    else
        return "white"
    end
end

-- 其他

function Utils.GetResName(string)
    if "gold" == string then
        return wolf.TranslateMgr:GetInstance():GetText("san_slg_res_gold")
    elseif "diamond" == string then
        return wolf.TranslateMgr:GetInstance():GetText("san_slg_res_diamond")
    elseif "lumber" == string then
        return wolf.TranslateMgr:GetInstance():GetText("san_slg_res_lumber")
    else
        return "?"
    end
end

function Utils.GetAptitudeString(aptitude)
    if 1 == aptitude then return "B" end
    if 2 == aptitude then return "A" end
    if 3 == aptitude then return "S" end
    if 4 == aptitude then return "SS" end
    if 5 == aptitude then return "SSS" end
    return "?"
end

function Utils.GetColorByAptitude(aptitude)
    if 1 == tonumber(aptitude) then return "white" end
    if 2 == tonumber(aptitude) then return "green" end
    if 3 == tonumber(aptitude) then return "blue" end
    if 4 == tonumber(aptitude) then return "purple" end
    if 5 == tonumber(aptitude) then return "orange" end
    if 6 == tonumber(aptitude) then return "red" end
    if 7 == tonumber(aptitude) then return "golden" end
    if 8 == tonumber(aptitude) then return "platinum" end
    if 9 == tonumber(aptitude) then return "shenjiang" end
    return "white"    
end

function Utils.SetChariotBigModeByName( node,name )
    node:SetImageFileInfo("Data/Art/Action/role/car/" .. name .. ".action")
    node:SetImageInfo("idle_5")
end
--node:GetImage():GetAction():Stop()
function Utils.SetChariotSmallModeByName( node,name )
    node:SetImageFileInfo("Data/Art/Action/role/car/" .. name .. ".action")
    node:SetImageInfo("idle_5")
end

function Utils.GetPlayerActionPath()
    return "Data/Art/Action/role/hero/"
end

function Utils.GetEffectSkillActionPath()
    return "Data/Art/Action/effect/skill/"
end

function Utils.GetEffectActionPath()
    return "Data/Art/Action/effect/"
end

function Utils.GetFightBustPath()
    return "Data/Art/Frame/pic/card/"
end

function Utils.GetPlayerActionSuffix()
    return ".action"
end

function Utils.GetLayoutRoot()
    return "Data/Art/Layout/"
end

function Utils.GetEffectHittedActionPath()
    return "Data/Art/Action/effect/gongj"
end

function Utils.GetFightSkillNameActionPath()
    return "Data/Art/UI/fight_skill_name.action"
end

function Utils.GetFightRoleNormalIconPath()
    return "Data/Art/UI/icon_hero_120.plist"
end

function Utils.GetFightRoleLargeIconPath()
    return "Data/Art/UI/icon_hero_long.plist"
end

function Utils.GetItemIconPath()
    return "Data/Art/UI/icon_item.plist"
end

function Utils.GetEquipmentIconPath()
    return "Data/Art/UI/icon_equipment.plist"
end

function Utils.GetTreasureIconPath()
    return "Data/Art/UI/icon_treasure.plist"
end

function Utils.GetZcItemIconPath()
    return "Data/Art/UI/icon_zc_item.plist"
end

function Utils.GetDragonBonesPath()
    return "Data/Art/DragonBones/"
end

function Utils.GetSuffByFightPos(side)
    if side == 0 then
        return "_1"
    else
        return "_5"
    end
end

function Utils.GetLoadingTips()
    local tip_event = "loading_tips_event_" .. math.random(1, 54)
    local tip_skill = "loading_tips_skill_" .. math.random(1, 18)
    --
    local function Tip()
        if not PlayerData or not PlayerData.player_lv then
            return tip_skill
        end
        --
        if PlayerData.player_lv <= 25 then
            return tip_skill
        elseif PlayerData.player_lv <= 50 then
            if 1 == math.random(1, 2) then
                return tip_skill
            else
                return tip_event
            end
        else
            return tip_event
        end
    end
    --
    return wolf.TranslateMgr:GetInstance():GetText(Tip())
end

--游戏里面对数字的格式字符
function Utils.GetValueStr( value )
    if not value then
        return
    end
    local valueStr = nil
    local unit_strs = {"","mission_reward_speed","san_slg_unit_yi","san_slg_unit_zao"}
    local ranges = {{0,100000},{100000,100000000},{100000000,1000000000000},{1000000000000,-1}}
    if ProductLine.efunRPIN or ProductLine.efunXM then
        ranges = {{0,10000},{10000,1000000},{1000000,1000000000},{1000000000,-1}}
        unit_strs = {"","san_slg_unit_qian","san_slg_unit_baiwan","san_slg_unit_shiyi"}
    end

    local unit_str = nil
    local unit_num = 1
    local idx = 0
    local front_str = ""
    if value < 0 then
        front_str = "-"
        value = -value
    end

    for i=1,#unit_strs do
        local range = ranges[i]
        local raio = 1
        if i == 2 then
            raio = 10
        end
        if range[2] < 0 then
            if value >= range[1] then
                unit_str = wolf.TranslateMgr:GetInstance():GetText(unit_strs[i])
                unit_num = range[1]
                idx = i
                break
            end
        else
            if value >= range[1] and value < range[2] then
                unit_str = wolf.TranslateMgr:GetInstance():GetText(unit_strs[i])
                unit_num = math.max(1,range[1] / raio)
                idx = i
                break
            end
        end
    end
    if idx > 2 then
        valueStr = string.format("%0.1f",value / unit_num)..unit_str
    else
        valueStr = math.floor(value / unit_num)..unit_str
    end
    valueStr = front_str .. valueStr
    return valueStr
end

function Utils.GetSPValueStr( value )
    if value == nil then
        return
    end
    local valueStr = nil
    local valueStr = nil
    local unit_strs = {"","mission_reward_speed","san_slg_unit_yi","san_slg_unit_zao"}
    local ranges = {{0,100000},{100000,100000000},{100000000,1000000000000},{1000000000000,-1}}
    local unit_str = nil
    local unit_num = 1
    local idx = 0
    local front_str = ""
    if value < 0 then
        front_str = "-"
        value = -value
    end

    for i=1,#unit_strs do
        local range = ranges[i]
        local raio = 1
        if i == 2 then
            raio = 10
        end
        if range[2] < 0 then
            if value >= range[1] then
                unit_str = wolf.TranslateMgr:GetInstance():GetText(unit_strs[i])
                unit_num = range[1]
                idx = i
                break
            end
        else
            if value >= range[1] and value < range[2] then
                unit_str = wolf.TranslateMgr:GetInstance():GetText(unit_strs[i])
                unit_num = math.max(1,range[1] / raio)
                idx = i
                break
            end
        end
    end
    if idx > 2 then
        valueStr = string.format("%0.1f",value / unit_num)..unit_str
    else
        valueStr = math.floor(value / unit_num)..unit_str
    end
    valueStr = front_str .. valueStr
    return valueStr
end

function Utils.PlayNumChangeAction( label, cur, target, callback , show_dis,config,isSP )
    if label.numValue and label.numValue == target then 
        return
    end

    local t_str = Utils.GetValueStr( target )

    if isSP then
        t_str = Utils.GetSPValueStr( target )
    end

    local c_str = label:GetTextStr()
    if label.timer then
        label.timer:TimerOver()
        label.timer = nil
    end

    if label.color then
        label.color:RemoveAllAction()
        label.color:LeaveParent()
        label.color:UnActive()
        label.color = nil
    end

    label:RemoveAllAction()
    label:SetLocalScale(1.0)
    cur = cur or label.numValue
    
    if type(show_dis) == "nil" then
        show_dis = true
    end
    
    if cur == target then
        label.numValue = target
        if callback then
            callback(false)
        end
        return
    end 

    config = config or {}

    --便于策划修改
    local duration = config.duration or 0.8                                     --放大缩小用的总时间
    local scale = config.scale or 1.5                                           --放大比例
    local color_duration = config.color_duration or 0.5                         --颜色字停留显示的时间
    local unit = config.unit or 0.09                                            --每次刷新所用的时间
    local font_size = config.font_size or 24                                    --颜色字的字体大小
    local templates = config.templates or {"new_touxiang_tishi","new_liansha"}  --绿，红字体
    local up = config.up or 20                                                  --颜色字往上偏移的距离
    local down = config.down or 5                                               --颜色字往下偏移的距离

    local change_value = target - cur
    local need_times = math.floor(duration / unit)
    local dis = change_value / need_times
    local idx = 1
    local strs = {}
    local l_str = c_str
    --计算字符串数组
    while cur ~= target do
        cur = cur + dis
        if dis > 0 then
            cur = math.min(target,cur)
        else
            cur = math.max(target,cur)
        end
        local str = Utils.GetValueStr(math.floor(cur))
        if isSP then
            str = Utils.GetSPValueStr( math.floor(cur) )
        end
        strs[#strs + 1] = str
        l_str = str
        print(cur.."/"..target)
    end

    label.numValue = target

    local idx = 1
    local timer = nil

    --数值变化动画播放
    local function ValueChange(  )

        if not label.SetTextStr then
            label.timer = nil
            timer:TimerOver()
            return
        end

        label:SetTextStr(strs[idx])

        if idx == #strs then
            timer:TimerOver()
            label.timer = nil
            --开始进行颜色插值字显示
            if show_dis then
                local size = label:GetSize()
                local c_size = label:GetContentSize()
                local color = display.newText()
                local template = templates[1]
                local add_str = "+"
                local textdata = color:GetTextData()
                if change_value < 0 then
                    template = templates[2]
                    add_str = ""
                end
                textdata:SetFontSize(font_size)
                textdata:SetFontTemplate(template)
                if isSP then
                    add_str = add_str..Utils.GetSPValueStr( change_value )
                else
                    add_str = add_str..Utils.GetValueStr(change_value)
                end
                textdata:SetText(add_str)
                color:SetText(textdata)
                color:SetLocalScale(cc.p(0,0))
                color:SetLocalPos(cc.p(0,-down))
                color:SetRenderLayer(1000)
                label:AddChild(color)
                label.color     = color
                local scale     = wolf.DoScaleTo:Create(color_duration, 1)
                local delay     = wolf.DoDelayTime:Create(color_duration)
                local fade_out  = wolf.DoFadeOut:Create(color_duration )
                local move      = wolf.DoMoveBy:Create(color_duration ,cc.p(0,up))
                local spawn     = wolf.DoSpawn:Create(fade_out, move)
                local calfuc    = wolf.DoCallFunc:Create(function (  )
                                    label.color:RemoveAllAction()
                                    label.color:LeaveParent()
                                    label.color:UnActive()
                                    label.color = nil
                                    if callback then
                                        callback(true)
                                    end
                                end)
                local acts      = {scale,delay,spawn,calfuc}
                local action    = wolf.DoSequence:Create(unpack(acts))
                color:RunAction(action)
            else
                if callback then
                    callback(true)
                end
            end
        end

        idx = idx + 1
    end

    timer = wolf.TimerMgr:GetInstance():CreateTimer(ValueChange, unit, false)
    label.timer = timer

    --放大缩小动画播放
    local targetScale = 1.5
    local scale = wolf.DoScaleTo:Create(duration / 2, targetScale)
    local reverse = wolf.DoScaleTo:Create(duration / 2, 1)
    local action = wolf.DoSequence:Create(scale, reverse)
    label:RunAction(action)
end

-- 工具函数
function Utils.CalRotByVec(x, y)
    if(y == 0) then
        if(x > 0) then 
            return 0
        else
            return 180
        end
    end
    if(x == 0) then
        if y > 0 then
            return 90
        else
            return 270
        end
    end
    
    local div = math.atan(y/x)
    local angle = Utils.CalAngleByRadius(div)
    if(x < 0) then
        angle = angle + 540
    else
        angle = angle + 360
    end
    angle = angle % 360
    return angle
end

-- 弧度转角度
function Utils.CalAngleByRadius(radius)
    return radius * 180/3.1415926
end

--根據弧度获取圆上的点 [point:圆心 radius:半径 radian:弧度]
function Utils:GetCirclePoint(point, radius, radian)
    local degree = radian*math.pi/180.0
    return cc.p(point.x + radius*math.cos(degree),point.y + radius*math.sin(degree))
end

--获取两个点向量弧度
function Utils.GetRotateByPoints(fm,to)
    local function GetQuadrantAngle(x,y)
        local theta = math.atan(y/x)
        if (x > 0 and y > 0) then return theta end
        if (x > 0 and y < 0) then return math.pi * 2 + theta end
        if (x < 0 and y > 0) then return theta + math.pi end
        if (x < 0 and y < 0) then return theta + math.pi end
        return theta
    end
    return GetQuadrantAngle(to.x - fm.x, to.y - fm.y)
end

function Utils.CloneArray(t)
    local t2 = {}
    local num = #t
    for i= 1, num do
        table.insert(t2, t[i])
    end
    return t2
end

-- 从一个数组中随机的取出值组成一个数组
function Utils.GetRandomKeyInArray(t, num)
    local res = {}
    local count = 0
    local tmp = Utils.CloneArray(t)
    while count < num do
        -- assert(#tmp > 0, "tmp must have more than 1 element")
        local ran = math.random(1, #tmp)
        table.insert(res, tmp[ran])
        table.remove(tmp, ran)
        count = count + 1
    end
    return res
end

-- 从一个数组中取出尾部的值组成一个数组
function Utils.GetTailKeyInArray(t, num)
    local res = {}
    local count = 0
    local tmp = Utils.CloneArray(t)
    while count < num do
        -- assert(#tmp > 0, "tmp must have more than 1 element")
        local ran = #tmp
        table.insert(res, tmp[ran])
        table.remove(tmp, ran)
        count = count + 1
    end
    return res
end

function Utils.RemoveTailFromArray(t, num)
    local count = 0
    while #t ~= 0 and count < num do
        table.remove(t, #t)
        count = count + 1
    end
end

-- 用一个表中删除值属于eles中的元素
function Utils.RemoveArrayFromArray(src, eles)
    local function isInArray(ele)
        for i = 1, #eles do
            if eles[i] == ele then
                return true
            end
        end
        return false
    end
    local indexs = {}
    for i=1, #src do
        if isInArray(src[i]) then
            table.insert(indexs, i)
        end
    end
    local function comp(t1, t2)
        return t1 > t2
    end
    table.sort(indexs, comp)
    for i=1, #indexs do
        table.remove(src, indexs[i])
    end
    return src
end

function Utils.GetItemPhotoByData(data)
    if data.type == 1 then
        -- 钻石
        return "icon_zuanshi1"
    elseif data.type == 2 then
        -- 金币
        return "icon_jinbi1"
    elseif data.type == 5 then
        -- exp
        return "icon_exp"
    elseif data.type == 11 then
        -- gongxun
        return "icon_gongxun"   
    else
        return data.pic
    end    
end

function Utils.GetItemZcPhotoByData(data)
    if data.type == 1 then
        -- 钻石
        return "zc_yuanbao"
    elseif data.type == 2 then
        -- 金币
        return "zc_tongbi"
    elseif data.type == 5 then
        -- exp
        return "zc_exp"
    elseif data.type == 7 then
        -- 石料
        return "zc_shiliao" 
    elseif data.type == 8 then
        -- 体力
        return "zc_tili"
    elseif data.type == 16 then
        -- 粮草
        return "zc_liangcao"
    else               
        return data.pic
    end
end

-- 通用的创建物品函数, 根据需求, 不仅创建, 当长按的时候,还需要显示详情
function Utils.CreateItemByData_Small(data, node)
    if nil == node then
        node  = wolf.UnitUIMgr:CreateUITemplate("fb_item_65")
    end
    Utils.InitItemByData_Small(node, data)
    return node
end

function Utils.InitItemByData_Small(node, data)
    -- 根据data决定边框,icon等
    -- quality
    local quality = 1
    if nil ~= data.quality then
        quality = data.quality
    end
    local bkImg = wolf.UnitUIMgr:GetUINode(node, "bk")
    bkImg:SetIndex(quality - 1)
    local zhezhaoImg = wolf.UnitUIMgr:GetUINode(node, "zhezhao")
    zhezhaoImg:SetIndex(quality - 1)
    -- icon
    local photoImg = wolf.UnitUIMgr:GetUINode(node, "clip/icon")
    local img = Utils.GetItemPhotoByData(data)
    if img ~= nil then
        photoImg:SetImageFileInfo(Utils.GetItemIconPath())
        photoImg:SetImageInfo(img)
    end
    local chip = wolf.UnitUIMgr:GetUINode(node, "clip/chip")
    if data.type == SanItemType.TYPE_CHIP then
        chip:Show()
    else
        chip:Hide()
    end
    
    -- num
    local numLabel = wolf.UnitUIMgr:GetUINode(node, "num")
    if data.num then
        --numLabel:SetTextStr("X" .. data.num)
        numLabel:SetTextStr(tostring(data.num))
        numLabel:Show()
    else
        numLabel:Hide()
    end
end

function Utils.CreateItemByData_Middle(data, node, use_quality_for_hero, show_num)
    if nil == node then
        node = wolf.UnitUIMgr:CreateUITemplate("fb_item_90")
    end

    Utils.UpdateItemByData(node, data, use_quality_for_hero, show_num)

    return node
end

function Utils.CreateItemByData_Large(data, node, use_quality_for_hero, show_num)
    if nil == node then
        node = wolf.UnitUIMgr:CreateUITemplate("fb_item_120")
    end
   
    Utils.UpdateItemByData(node, data, use_quality_for_hero, show_num)

    return node
end

function Utils.UpdateItemByData(node, data, use_quality_for_hero, show_num)
    if nil == use_quality_for_hero then
        use_quality_for_hero = false
    end

    if nil == show_num then
        if data.num and data.type ~= 9 then
            show_num = true
        else
            show_num = false
        end
    end

    -- num
    local numLabel = wolf.UnitUIMgr:GetUINode(node, "num")
    if show_num then
        --numLabel:SetTextStr("X" .. data.num)
        numLabel:SetTextStr(tostring(data.num))
        numLabel:Show()
    else
        numLabel:Hide()
    end

    -- quality
    local quality = 1
    -- 对于英雄，默认根据aptitude资质决定使用的边框
    if SanItemType.TYPE_HERO == data.type and not use_quality_for_hero and nil ~= data.aptitude then
        quality = data.aptitude
    elseif nil ~= data.quality then
        quality = data.quality
    end
    local bkImg = wolf.UnitUIMgr:GetUINode(node, "bk")
    bkImg:SetIndex(quality - 1)
    local zhezhaoImg = wolf.UnitUIMgr:GetUINode(node, "zhezhao")
    zhezhaoImg:SetIndex(quality - 1)

    -- icon
    local resImg = wolf.UnitUIMgr:GetUINode(node, "clip/icon")
    local heroImg = wolf.UnitUIMgr:GetUINode(node, "clip/hero")
    local photoImg = nil
    if SanItemType.TYPE_HERO == data.type or SanItemType.TYPE_CHIP == data.type then
        resImg:Hide()
        heroImg:Show()
        photoImg = heroImg
    else
        resImg:Show()
        heroImg:Hide()
        photoImg = resImg
        photoImg:SetImageFileInfo(Utils.GetItemIconPath())
    end
    local img = Utils.GetItemPhotoByData(data)
    local ret = true
    if img ~= nil then
        ret = photoImg:SetImageInfo(img)
    end

    --装备
    if not ret then
        photoImg:SetImageFileInfo(Utils.GetEquipmentIconPath())
        ret = photoImg:SetImageInfo(img)
    end

    --宝物
    if not ret then
        photoImg:SetImageFileInfo(Utils.GetTreasureIconPath())
        ret = photoImg:SetImageInfo(img)
    end


    local chipImage = wolf.UnitUIMgr:GetUINode(node, "Image_chip")
    if SanItemType.TYPE_CHIP == data.type then
        chipImage:Show()
    else
        chipImage:Hide()
    end
end

function Utils.ShowProclamation( proclamations,callback )
    PageMgr.OpenView("src.app.roleInfo.view.ProclamationView", nil,{proclamations,callback})
end

function Utils.RequestRandomChestRewards( vid,_num,cb )
    local callback = function ( ... )
        _num = _num or 1
        if cb then
            cb(_num)
        end
    end
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(recv_data.data.rewardList,callback)
        else

        end

    end
    local ret = nil
    local params = {bagVid = vid ,type = 122, num = _num}

    ret = Network.Send_A_2("bag@useOptionalChest",params,recv)
end

function Utils.RequestChestRewards( selects,rewards,vid ,cb, _num)
    selects = selects or {}
    local callback = function ( ... )
        _num = _num or 1
        if cb then
            cb(_num)
        end
    end
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(recv_data.data.rewardList,callback)
        else

        end

    end
    local ret = nil
    local params = {bagVid = vid , indexes = table.concat(selects,","),type = 120, num = _num}

    ret = Network.Send_A_2("bag@useOptionalChest",params,recv)
end

-- 接收参数: 一个物品data的数组
function Utils.ShowRewards(data, callback,treasureAnm, overCallback,reward_num,_num)
    reward_num = reward_num or 0
    if reward_num > 0 then
        PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(data, reward_num,nil,callback,nil,nil,nil,_num))
        return
    elseif reward_num < 0 then--随机宝箱开启请求
        local vid = data.bagVid
        data.bagVid = nil
        Utils.RequestRandomChestRewards( vid,_num,callback )
        return
    elseif data.bagVid then
        local vid = data.bagVid
        data.bagVid = nil
        Utils.RequestChestRewards( nil,data,vid,callback )
        return
    end

    local rewards = {}
    for _, info in pairs(data) do
        local data = UIicon.SacrificeRwdData(info)
        
        if info.heroInfo then
            data.pic = info.heroInfo.pic
            data.quality = tonumber(Utils.GetHeroInfo(info.heroInfo.champId, "aptitude"))
            data.champId = info.heroInfo.champId
            data.id = info.heroInfo.heroId
        end

        if not data.pic or #data.pic < 3 then
            data.pic = UIicon.GetPic( data.name )
        end

        table.insert(rewards, data)
    end
    PageMgr.OpenView("src.app.common.view.UIDialogPlayRewards", Common.Pack(rewards, "", callback, treasureAnm, nil, overCallback))
end

-- 接收参数: 一个物品data的数组
function Utils.ShowSimpleRewards( data, callback,treasureAnm )
    local rewards = {}
    local hero_datas = nil
    for _, info in pairs(data) do
        local data = UIicon.SacrificeRwdData(info)
        
        if info.heroInfo then
            -- print("_____________________-heroInfo")
            -- print(info.heroInfo)
            data.pic = info.heroInfo.pic
            data.quality = tonumber(Utils.GetHeroInfo(info.heroInfo.champId, "aptitude"))
            data.champId = info.heroInfo.champId
        end
        table.insert(rewards, data)
    end
    local view = require("src.app.common.view.UISimpleRewardView").new()
    view:Start(rewards,callback)
end

-- 根据品阶给出不同的颜色
function Utils.CreateItemNameByData_HA_center(data, nodeName, use_quality_for_hero, show_num)
    if nil == data then return end

    if nil == use_quality_for_hero then
        use_quality_for_hero = false
    end

    if nil == show_num then
        if data.num and data.type ~= 9 then
            show_num = true
        else
            show_num = false
        end
    end

    if nil == nodeName then
        nodeName = wolf.UnitUIMgr:CreateUITemplate("fb_item_name_HA_center")
    end

    -- quality
    local quality = 1
    -- 对于英雄，默认根据aptitude资质决定使用的边框
    if 9 == data.type and not use_quality_for_hero and nil ~= data.aptitude then
        quality = data.aptitude
    elseif nil ~= data.quality then
        quality = data.quality
    end
    nodeName:SetIndex(quality - 1)
    local str = data.name
    if show_num then
        str = data.name .. " X" .. data.num
    end
    nodeName:GetControlByIndex(quality - 1):SetTextStr(str)
    
    return nodeName
end

-- 返回富文本单独的回车换行
function Utils.GetRichStrEnter()
    return string.format("<FONT template=new_common size=12>\n</FONT>")
end

--str:{"text", "font_templete", 24 or nil, 2 or nil}
function Utils.GenerateHtmlStr(...)
    local html_string = ""

    local strs = {...}

    local function GenerateHtmlStrWithOther(str, str_other)
        local font = wolf.FontMgr:GetInstance():GetFTFont(str[2])
        if not HighWolfVer("1.0.13") then
            font = wolf.FontMgr:GetInstance():GetFontName(font)
        end
        local size = str[3] or str_other[3] or wolf.FontMgr:GetInstance():GetFTSize(str_other[2])
        local color = Utils.Color2Hex(wolf.FontMgr:GetInstance():GetFTColor(str_other[2]))
        local outline = wolf.FontMgr:GetInstance():GetFTOutline(str_other[2])
        local outline_color = Utils.Color2Hex(wolf.FontMgr:GetInstance():GetFTOutlineColor(str_other[2]))
        local image = wolf.FontMgr:GetInstance():GetFTImage(str_other[2])

        return "<FONT font=" .. font .. " size=" .. size .. " color=" .. color .. " outline=" .. outline .. " outlineColor=" .. outline_color .. " outline=" .. outline .. " texture=" .. image .. ">" .. wolf.TranslateMgr:GetInstance():GetText(str[1]) .. "</FONT>"
    end

    local function GenerateHtmlStrWithSize(str)
        return "<FONT template=" .. str[2] .. " size=" .. str[3] .. ">" .. wolf.TranslateMgr:GetInstance():GetText(str[1]) .. "</FONT>"
    end

    local function GenerateHtmlStringWithoutSize(str)
        return "<FONT template=" .. str[2] .. ">" .. wolf.TranslateMgr:GetInstance():GetText(str[1]) .. "</FONT>" 
    end

    for i, str in pairs(strs) do
        if nil == str then break end

        if nil ~= str[4] then
            html_string = html_string .. GenerateHtmlStrWithOther(str, strs[str[4]])
        elseif nil ~= str[3] then
            html_string = html_string .. GenerateHtmlStrWithSize(str)
        else
            html_string = html_string .. GenerateHtmlStringWithoutSize(str)
        end
    end

    return html_string
end

function Utils.Color2Hex(color)
    return string.format("%02X", color.r) .. string.format("%02X", color.g) .. string.format("%02X", color.b) .. string.format("%02X", color.a)
end

function Utils.GetSquadPos(table_dst, templateName, childName)
    assert(table_dst ~= nil)
    local node = wolf.UnitUIMgr:CreateUITemplate(templateName)
    local node_free = node
    if childName ~= nil then
        node = wolf.UnitUIMgr:GetUINode(node, childName)
    end
    local numOfAvartar = node:GetChildNum()
    for i=numOfAvartar, 1, -1 do
        local pos = node:GetChildAt(i-1):GetLocalPos()
        local t = {pos.x, pos.y}
        table.insert(table_dst, t)
    end
    node_free:UnActive()
end

-- 创建一个小分队
function Utils.CreateSquadById(id, isFaceRight)
--    local soldierType = Utils.GetUnitType(id) -- bu, qi, gong, che
--    local formate = FightEnum.AttackTable["" .. soldierType].mFormate
--    if isFaceRight == true then 
--        formate = FightEnum.AttackTable["" .. soldierType].mFormate2
--    end
--    print("soldierType: " .. soldierType)
--    local anis = {} 
--    for i = 1, #formate do
--        local act = display.newAction()
--        act:SetFileInfo(Utils.GetPlayerActionPath() .. soldierType .. Utils.GetPlayerActionSuffix())
--        local pSpace = cc.p(formate[i][1], formate[i][2])
--        local scale = FightEnum.Scale_Xiaobing
--        if i==1 then
--            scale = FightEnum.Scale_Zhujiang
--        end
--        act:SetLocalScale(cc.p(scale, scale))
--        act:SetLocalPos(pSpace)
--        table.insert(anis, act) -- 目前就只搞一个anim在节点上
--    end
--    -- 排序之后再添加到node
--    local org = Utils.CloneArray(anis)
--    local function OnSort(a, b)
--        return a:GetLocalPos().y > b:GetLocalPos().y 
--    end
--    table.sort(anis, OnSort)
--    return anis, org
    return {}, {}
end

function Utils._GetByteCount(c)
	local seq = c < 0x80 and 1 or c < 0xE0 and 2 or c < 0xF0 and 3 or 
		c < 0xF8 and 4 or c < 0xFC and 5 or c < 0xFE and 6 or error("invalid UTF-8 character sequence")
	return seq
end

function Utils.utf8Size(utf8Str,font_size)
    local len  = string.len(utf8Str)
    local left = len
    local cnt  = 0
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    local size = 0
    while left ~= 0 do
        local tmp = string.byte(utf8Str, -left)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - i
                break
            end
            i = i - 1
        end
        
        if i > 1 then
            size = size + font_size
        else
            size = size + font_size / 2
        end
    end
    return size
end

function Utils.DisposeUtf8String(utf8Str)
	assert(type(utf8Str) == "string")
	local res, index, seq = {}, 1, 0
	while index <= #utf8Str do
		local c = string.byte(utf8Str, index)
		seq = Utils._GetByteCount(c)
		table.insert(res, string.sub(utf8Str, index, index + seq - 1))
		index = index + seq
	end
	return res    
end

-------------------
-- 截取utf-8格式字符串
--@ str: 待截取的字符串
--@ bPos:起始位置
--@ len: 截取字符串的长度
--@ needEllipsis:是否需要省略号
function Utils.SubUtf8String(str, bPos, len, needEllipsis)
	local res = Utils.DisposeUtf8String(str)
    bPos = bPos or 1
    len = len > #res and #res or len
    if bPos >= #res then
        bPos = #res
    elseif bPos == -1 then
        bPos = #res - len + 1
    end
    local ePos = ((bPos+len) > #res) and #res or (bPos+len-1)
	local result = table.concat(res, "", bPos, ePos)
    if needEllipsis and #res > len then
        result = result .. "..."
    end
	return result
end

function Utils.SubUtf8String2(str, bPos, ePos, len)
    local res = Utils.DisposeUtf8String(str)
    bPos = bPos or 1
    len = len or 0
    ePos = (ePos or #res) - len
    local result = table.concat(res, "", bPos, ePos)
    return result
end

function Utils.AddModal(ui, alpha)
    if nil == alpha then alpha = 128 end
    
    local modal = wolf.UnitUIMgr:CreateUITemplate("Modal")
    
    modal:SetLocalAlpha(alpha)
    local parent = ui:GetParent()
    parent:AddChildAt(modal, parent:GetChildIndex(ui))
    modal:SetWorldPos(cc.p(0, 0))
    
    modal:Show()
    
    return modal, wolf.UnitUIMgr:GetUINode(modal, "Btn_modal")
end

function Utils.RemoveModal(modal, immediate)
    if nil == modal then return end
    
    local function DoRemove()
        wolf.UnitUIMgr:RemoveUITemplate(modal)
        modal:LeaveParent()
        modal:UnActive()
    end
    
    if true == immediate then
        DoRemove()
    else
        modal:AddEventLua(Evt.Evt_Core_UI_Hide_Over, DoRemove)
        modal:AddEventLua(Evt.Evt_Core_UI_Hide_Break, DoRemove)
        modal:PlayHide()
    end
end

-- 设置Tab文字切换
function Utils.SetTabTextShow(tab, curr_index)
    local tab_num = tab:GetChildNum()
    for i = 0, tab_num-1 do
        local btn = tab:GetTabControl(i)
        local con_label = wolf.UnitUIMgr:GetUINode(btn, "con_txt")
        if i == curr_index then
            con_label:SetIndex(0)
        else
            con_label:SetIndex(1)
        end
    end
end

-- 根据星数量显示（有灰态）
function Utils.ShowStar(parent, star_num, RtoL, anim --[[false]])
    star_num = star_num or 0
    local count = parent:GetChildNum()
    local start = RtoL and count or 1
    local len = RtoL and 1 or count
    local step = RtoL and -1 or 1
    local index = 1
    for var=start, len, step do
        local panel_star = parent:GetChildByName(var)
        if index <= star_num then
            if index == star_num and true == anim then
                DoAction.RunAction(panel_star, DoActionConfig.StarScale)
            else
                wolf.UnitUIMgr:GetUINode(panel_star, "Image_star"):Show()
            end
        else
            wolf.UnitUIMgr:GetUINode(panel_star, "Image_star"):Hide()
        end
        index = index + 1
    end
end

-- 根据星数量显示
function Utils.ShowStarEx(parent, star_num, RtoL, anim --[[false]])
    star_num = star_num or 0
    local count = parent:GetChildNum()
    local start = RtoL and count or 1
    local len = RtoL and 1 or count
    local step = RtoL and -1 or 1
    local index = 1
    for var=start, len, step do
        local img_star = parent:GetChildByName(var)
        if index <= star_num then
            if index == star_num and true == anim then
                DoAction.RunAction(img_star, DoActionConfig.StarScale)
            else
                img_star:UseShader(ShaderType.null, true)
            end
        else
            img_star:UseShader(ShaderType.grey, true)
        end
        index = index + 1
    end
end

function Utils.CalcSubQualityLv(quality_lv)
    local _t = {{1}, {2, 3}, {4, 5, 6, 7}, {8, 9, 10, 11, 12}, {13, 14, 15, 16, 17, 18}, {19, 20, 21}}

    for _, v in pairs(_t) do
        for sub_quality, v1 in pairs(v) do
            if v1 == quality_lv then
                return sub_quality-1
            end
        end
    end
    return 0
end

function Utils.CalcQuality(quality_lv)
    local _t = {{1}, {2, 3}, {4, 5, 6, 7}, {8, 9, 10, 11, 12}, {13, 14, 15, 16, 17, 18}, {19, 20, 21}}

    for quality, v in pairs(_t) do
        for _, v1 in pairs(v) do
            if v1 == quality_lv then
                return quality
            end
        end
    end
    return 1
end

function Utils.TryEnterSceneOrMgr(scene_name, base_mgr)
    local function DoEnterView( ... )
        if scene_name ~= nil and "Scene" == string.sub(scene_name, -5) then
            PageMgr.EnterScene(scene_name)
        elseif base_mgr ~= nil and "Mgr" == string.sub(base_mgr, -3) then
            PageMgr.OpenMgr(base_mgr)
        else
            -- do nothing.
        end
    end

    local mgr = GPageMap[base_mgr]
    if mgr == nil then
        DoEnterView()
    else
        if mgr.GetBaseData == nil then
            DoEnterView()
        else
            mgr.GetBaseData(DoEnterView)
        end
    end
end

function Utils.Jump(jumpStr)
    local jumpWithLv = string.split(jumpStr, ";")

    local array = string.split(jumpWithLv[1], ",")
    if nil ~= jumpWithLv[2] then
        if PlayerData.player_lv < tonumber(jumpWithLv[2]) then
            StoryMgr.Show(StoryMgr.LowLevel,function ()
                    PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.lv))
                end,true)
            return
        end
    end

    local dest = array[1]
    table.remove(array, 1)
    local params = array

    for i, param in pairs(params) do
        if param == "null" then
            params[i] = nil
        else
            params[i] = tonumber(param) or param
        end
    end

    if "Scene" == string.sub(dest, -5) then
        local name = string.gsub(dest, "Scene", "Mgr")

        local open,idx,top = PageMgr.IsMgrOpened(name)
        if open then
            if not top then
                PageMgr.BackToMgr(name, params)
            end

            if name == "CapitalMgr" then
                CapitalMgr.Intent(Common.Unpack(params))

            elseif name == "WorldMgr" then
                if "fog" == params[1] then
                    WFogMgr.LocateFogAtk()
                elseif "search" == params[1] then
                    
                elseif "SearchEnemyCity" == params[1] then
                    WCityMgr.SearchEnemyCity()
                end
            end
        else
            PageMgr.EnterScene(dest, params)
        end 
    
    else
--        if dest == "Fog" then
--            WFogMgr.LocateFogAtk()
--            return
--        end
        
        if dest == "StoreMgr" then
            local id = params[1]
            params[1] = nil
            -- id = 4007
            -- print("will jump 4007")
            StoreMgr.SetTargetItemId(id)
            PageMgr.OpenMgr(dest, params)
            
           --{Gold = 0,Equipment = 1,Treasure = 2, Honor = 8,TreasureRefining = 3,EquipmentRefining = 4,Official = 5}
        -- elseif dest == "SacrificeMgr" then
        --     local param = params[1]
        --     local types = {SacrificeMgr.prayTypes.Gold, SacrificeMgr.prayTypes.Equipment, SacrificeMgr.prayTypes.Treasure, SacrificeMgr.prayTypes.Honor, SacrificeMgr.prayTypes.TreasureRefining, SacrificeMgr.prayTypes.EquipmentRefining, SacrificeMgr.prayTypes.Official}
        --     local type = types[param + 1]
        --     PageMgr.OpenMgr(dest, {type})
        --     return
        elseif dest == "ChapterMgr" then
            PageMgr.OpenMgr(dest, Common.Pack(params[1], 0))

        elseif dest == "LevelTipView" then
            local level_control = require "src.app.fun_other.level_tip.LevelTipControl"
            level_control.OpenLevelTipView( )

        else 
            PageMgr.OpenMgr(dest, params)
        end
    end
end

function Utils.SetTextAddTimerUI( label,leftTime,callback,format,format_str,show_all,end_text,force_back )
    
    end_text = end_text or "san_slg_common_over"

    if label and (not leftTime or leftTime <= 0) then
        label:SetTextStr(end_text)
        if force_back and callback then
            callback()
        end
        return
    end
    leftTime = leftTime / 1000
    local timer = nil
    format_str = format_str or "common_time_text"
    format = format or {day = true,hours = true}

    if not label then
        if leftTime <= 0 then            
            if callback then
                callback()
            end
        end
        local temp = leftTime
        local day = math.floor(temp / (3600 * 24 ))
        temp = temp - (day *  3600 * 24)
        local hours = math.floor(temp / 3600)
        temp = temp - (hours *  3600)
        local minute = math.floor(temp / 60)
        temp = temp - (minute *  60)
        local seconds =  temp % 60

        local timeText = nil

        if format.day then
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),day,hours,minute,seconds)
        elseif format.hours then
            if show_all then
                hours = hours + day * 24
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),hours,minute,seconds)
        else
            if show_all then
                minute = minute + ( day * 24 + hours ) * 60
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),minute,seconds)
        end
        return timeText
    end

    local function UpdateTime(  )

        --异常处理
        if not label.SetTextStr then
            timer:TimerOver()
            return
        end

        if leftTime <= 0 then
            label:SetTextStr(end_text)
            if callback then
                callback()
            else
                timer:TimerOver()
            end
            return
        end
        local temp = leftTime
        local day = math.floor(temp / (3600 * 24 ))
        temp = temp - (day *  3600 * 24)
        local hours = math.floor(temp / 3600)
        temp = temp - (hours *  3600)
        local minute = math.floor(temp / 60)
        temp = temp - (minute *  60)
        local seconds =  temp % 60

        local timeText = nil

        if format.day then
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),day,hours,minute,seconds)
        elseif format.hours then
            if show_all then
                hours = hours + day * 24
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),hours,minute,seconds)
        else
            if show_all then
                minute = minute + ( day * 24 + hours ) * 60
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),minute,seconds)
        end

        label:SetTextStr(timeText)
        leftTime = leftTime + 1
    end

    timer = wolf.TimerMgr:GetInstance():CreateTimer(UpdateTime, 1, false)
    UpdateTime()
    return timer
end

--字符倒计时
function Utils.SetTextTimerUI( label,leftTime,callback,format,format_str,show_all,end_text,force_back )
    
    end_text = end_text or "san_slg_common_over"

    if label and (not leftTime or leftTime <= 0) then
        label:SetTextStr(end_text)
        if force_back and callback then
            callback()
        end
        return
    end
    leftTime = leftTime / 1000
    local timer = nil
    format_str = format_str or "common_time_text"
    format = format or {day = true,hours = true}

    if not label then
        if leftTime <= 0 then            
            if callback then
                callback()
            end
        end
        local temp = leftTime
        local day = math.floor(temp / (3600 * 24 ))
        temp = temp - (day *  3600 * 24)
        local hours = math.floor(temp / 3600)
        temp = temp - (hours *  3600)
        local minute = math.floor(temp / 60)
        temp = temp - (minute *  60)
        local seconds =  temp % 60

        local timeText = nil

        if format.day then
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),day,hours,minute,seconds)
        elseif format.hours then
            if show_all then
                hours = hours + day * 24
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),hours,minute,seconds)
        else
            if show_all then
                minute = minute + ( day * 24 + hours ) * 60
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),minute,seconds)
        end
        return timeText
    end

    local function UpdateTime(  )

        --异常处理
        if not label.SetTextStr then
            timer:TimerOver()
            return
        end

        if leftTime <= 0 then
            label:SetTextStr(end_text)
            if callback then
                callback()
            else
                timer:TimerOver()
            end
            return
        end
        local temp = leftTime
        local day = math.floor(temp / (3600 * 24 ))
        temp = temp - (day *  3600 * 24)
        local hours = math.floor(temp / 3600)
        temp = temp - (hours *  3600)
        local minute = math.floor(temp / 60)
        temp = temp - (minute *  60)
        local seconds =  temp % 60

        local timeText = nil

        if format.day then
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),day,hours,minute,seconds)
        elseif format.hours then
            if show_all then
                hours = hours + day * 24
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),hours,minute,seconds)
        else
            if show_all then
                minute = minute + ( day * 24 + hours ) * 60
            end
            timeText = string.format(wolf.TranslateMgr:GetInstance():GetText(format_str),minute,seconds)
        end

        label:SetTextStr(timeText)
        leftTime = leftTime - 1
    end

    timer = wolf.TimerMgr:GetInstance():CreateTimer(UpdateTime, 1, false)
    UpdateTime()
    return timer
end

--时间戳转Hms(time 单位s)
function Utils.Time2HMS(time)
    local h = math.floor(time/3600)
    local m = math.fmod(math.floor(time/60), 60)
    local s = math.floor(math.fmod(time, 60))
    return string.format("%02d:%02d:%02d", h, m, s)
end

--时间戳转ms(time 单位s)
function Utils.Time2MS(time)
    local m = math.fmod(math.floor(time/60), 60)
    local s = math.floor(math.fmod(time, 60))
    return string.format("%02d:%02d", m, s)
end

-- hasColon:是否有冒号
function Utils.CreateHeroAttrNode(node, attr, hasColon)
    node = node or wolf.UnitUIMgr:CreateUITemplate("panel_attr_icon")
    wolf.UnitUIMgr:GetUINode(node, "img_icon"):SetImageInfo("common_icon_" .. attr)
    local str = "san_slg_attribute_" .. attr
    if hasColon then
        str = Utils.GetString(str) .. Utils.GetString("san_slg_colon")
    end
    wolf.UnitUIMgr:GetUINode(node, "lbl_attr"):SetTextStr(str)
    return node
end

function Utils.SetHeroFrameAction(pic, name)
    name = name or "machao"
    local actionPath = string.format("Data/Art/Action/role/hero_big/%s.action", name)
    if false == pic:SetImageFileInfo(actionPath) then
        pic:SetImageFileInfo("Data/Art/Action/role/hero_big/macao.action")
    end
    pic:SetImageInfo("idle_5")
end

-- 去除所有空格
function Utils.Trim(str)
    return string.gsub(str, " ", "")
end

function Utils.SetSoldierFrameAction(pic, name)
    name = name or "toushiche"
    local actionPath = string.format("Data/Art/Action/role/soldier/%s.action", name)
    if false == pic:SetImageFileInfo(actionPath) then
        pic:SetImageFileInfo("Data/Art/Action/role/soldier/toushiche.action")
    end
    pic:SetImageInfo("idle_5")
end

-- table逆序
function Utils.ReverseTable(tab)
    local tmp = {}  
    for i = 1, #tab do  
        local key = #tab  
        tmp[i] = table.remove(tab, key)  
    end  
  
    return tmp
end

--table更换掉同一个key的value
function Utils.InsteadValueByKey( table, key , value )
    if type(table) ~= "table" then
        return
    end

    for k,v in pairs(table) do
        if type(v) == "table" then 
            Utils.InsteadValueByKey( v, key , value )
        elseif k == key then
            table[k] = value
        end
    end
end


--延迟指定时间回调
function Utils.Delay(callback,delay)
    return wolf.TimerMgr:GetInstance():CreateTimer(function()
        if callback then callback() end
    end, delay, true)
end

--获取文本
function Utils.GetString(key)
    return wolf.TranslateMgr:GetInstance():GetText(key)
end

--获取布局文件UI
function Utils.GetUI(layout)
    return wolf.UnitUIMgr:GetInstance():GetUI(layout)
end

--删除布局文件UI
function Utils.RemoveUI(layout)
    return wolf.UnitUIMgr:GetInstance():RemoveUI(layout)
end

--收集客户端日志(tag 最好英文)
--该版本无法归类，不适合用于辅助报错日志
function Utils.RemoteLog(tag,msg)
    if Network.IsLogin() then
        local playId = tostring(ValueModify.GetValue(ValueModify.type.player_id))
        local playnm = tostring(ValueModify.GetValue(ValueModify.type.player_name))
        local time   = tostring(os.date("%Y_%m_%d_%H_%M_%S"))
        msg = "\n"..tag.."--"..playId.."--"..playnm.."--"..time.."\n"..msg
        local _info = "\n[+++lua+++]\n" .. "Ver: " .. ConstantConfig.buildVersion .. "\n" .. msg
        Network.Send_C("remoteLog", {["log"] = _info})
    end
end

--用于辅助报错日志
function Utils.RemoteErrorLog(msg)
    if Network.IsLogin() then
        Network.Send_C("remoteLog", {["log"] = msg})
    end
end

--记录红点日志(其他勿用)
local file = wolf.Utility:GetUserSaveDirectory() .. "Log/RedPoint_" .. os.date("%Y_%m_%d_%H_%M_%S") .. ".txt"
function Utils.RecordRp(msg)
    local info = cc.FileUtils:getInstance():getStringFromFile(file)
    cc.FileUtils:getInstance():writeStringToFile(info .." \n "..msg, file)
end

-- 跳转到浏览器
function Utils.JumpToBrowser(url)
    local application = cc.Application:getInstance()
    if not application then return end 
    --
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        print("...........jump to browser ( "..url.." )!...........")
        -- do nothing.
    elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local luaoc = require "src.cocos.cocos2d.luaoc"

        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "doJumpToBrowser", 
            { ls = url })
        if not ok then
            --print("...........jump to browser was wrong!...........")
        else
            --print("...........jump to browser is OK!...........")
        end
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"

        local ok, ret = luaj.callStaticMethod(clz, "doJumpToBrowser", { url }, "(Ljava/lang/String;)V")
        if not ok then
            --print("...........jump to browser was wrong!...........")
        else
            --print("...........jump to browser is OK!...........")
        end
    end
end

-- 获取安卓SD卡目录地址
function Utils.GetStorageDirectory()
    if not Utils.storage_directory then
        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
            Utils.storage_directory = ""
        elseif cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            Utils.storage_directory = ""
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local function setStorageDirectory( arg )
                Utils.storage_directory = arg
            end
            local luaj = require "src.cocos.cocos2d.luaj"
            local clz = "org/cocos2dx/lua/AppActivity"
            
            local ok, ret = luaj.callStaticMethod(clz, "getStorageDirectory", { setStorageDirectory }, "(I)V")
        end
    end

    if Utils.storage_directory ~= "" then
        Utils.storage_directory = Utils.storage_directory .. "/"
    end

    print(Utils.storage_directory)

    return Utils.storage_directory
end

-- 处理客户端的GM命令
function Utils.ClientDebugConfig(str)
    if true then
        local subStrs = string.split(str, " ")
        if subStrs[1] == "help" then
            str = "Input: \"*debug 1\" ..."
            return str
        elseif subStrs[1] == "debug" then
            if subStrs[2] == "1" then
                ClientLocalData.UserInfo.debug = "1"
            else
                ClientLocalData.UserInfo.debug = "0"
            end
            ClientLocalData.SaveUserInfo()
            wolf.Utility:DebugMode("0" ~= ClientLocalData.UserInfo.debug)
            return "Input ClientLocalData.UserInfo.debug " .. ClientLocalData.UserInfo.debug
        else
            return str
        end
    else
        return str
    end
end

function Utils.GetUnitsStr( num )
    local units_strs = {
    [10] = "san_slg_unit_shi",
    [100] = "san_slg_unit_bai",
    [1000] = "san_slg_unit_qian",
    [10000] = "san_slg_unit_wan", 
    [100000000] = "san_slg_unit_yi"
    }
    local unit_str = ""

    local function GetBaseUnit( _num )
        local str = ""
        for k,v in pairs(units_strs) do
            local result = _num / k
            if result >= 1 and result < 10  then
                str = v
                break
            end
        end
        return str
    end

    if num < 100000 then
        unit_str = GetBaseUnit(num)
        unit_str = wolf.TranslateMgr:GetInstance():GetText(unit_str)
    elseif num < 100000000 then
        unit_str = GetBaseUnit(num / 10000)
        unit_str = wolf.TranslateMgr:GetInstance():GetText(unit_str)..wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_wan")
    else
        unit_str = wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_yi")
    end
    return unit_str
end

--获得对应语言的数字文本(只支持到亿)
function Utils.GetNumTexts( num )
    if num == nil or type(tonumber(num)) ~= "number" then
        return "1234567"
    end

    if not ProductLine.UseMainland then
        return tostring(num)
    end
    num = tonumber(num)
    
    local remainder = 10
    local temp = 1
    local value = 0
    local texts = ""
    local valueStr = ""
    local add_str = ""
    local sign = 0
    while remainder <= num * 10 do
        value = num % remainder
        value = math.floor(value / temp)
        sign = sign + value * (remainder / 10)
        local key = string.format("san_slg_num_%d",value)
        add_str = Utils.GetUnitsStr(temp)
        if value <= 1 and num % remainder ~= num then
            if value < 1 and tonumber(sign) == 0 then
                valueStr = ""
            elseif tonumber(sign) < 10 then
                valueStr = wolf.TranslateMgr:GetInstance():GetText(key)
            else
                valueStr = add_str
            end
        elseif num < 20 and remainder == 100 then
            valueStr = add_str
        else
            valueStr = string.format("%s%s",wolf.TranslateMgr:GetInstance():GetText(key),add_str)
        end
        texts = string.format("%s%s",valueStr,texts)
        
        temp = remainder
        remainder = remainder * 10
    end
    if num == 0 then
        texts = wolf.TranslateMgr:GetInstance():GetText("san_slg_num_0")
    end
    return texts
end

--[[
 url 网址
 fit 适配
 owner 控制者,owner.web可以获得webview的指针
 start_cal 开始加载页面的回调,回调会返回一个bool类型来决定是否加载对应的页面
 fail_cal 加载失败回调
 finish_cal 加载完成回调
 close_cal webview关闭回调
]]

function Utils.OpenUrl( url,fit, owner, start_cal, fail_cal, finish_cal, close_cal,ui)
    local web = require "src.app.common.view.UIWebView"
    local web_data = web.GetUrlDataTemp()
    web_data.url = url
    web_data.fit = fit
    web_data.start_cal = start_cal
    web_data.fail_cal = fail_cal
    web_data.finish_cal = finish_cal

    if not ui then
        ui = MainUI.GetMainWebView()
        local _cal = close_cal
        close_cal = nil
        MainUI.AddCloseWebCalBack( _cal )
    end
    
    PageMgr.OpenView("src.app.common.view.UIWebView", {web_data,owner}, {ui,close_cal})
end

--[[
    str，要转换的字符串
    str后面第一个参数是用来表示富文本信息(template,size)
    之后的是填充富文本,根据#对应填充
]]
--富文本拼接
function Utils.CombinationRichText( str,... )
    str = wolf.TranslateMgr:GetInstance():GetText(tostring(str))
    local rich_texts = ""
    local pos = 0
    local end_pos = nil
    local sub_str = nil
    local input = {...}
    local font_info = input [1]
    table.remove(input,1)
    local count = 1
    while pos do
        end_pos = string.find(str,"#",pos)
        if end_pos then
            sub_str = string.sub(str,pos,end_pos - 1)
            rich_texts = rich_texts .. Utils.GenerateHtmlStr({sub_str, font_info.temp, font_info.size})
            rich_texts = rich_texts .. input[count]
            count = count + 1
            end_pos = end_pos + 1
        else
            sub_str = string.sub(str,pos,#str)
            rich_texts = rich_texts .. Utils.GenerateHtmlStr({sub_str, font_info.temp, font_info.size})
        end
        pos = end_pos
    end
    return rich_texts
end
-- 富文本字符串拼接
-- @str:  多语言字符串 以#***#分割不同字体的字符串
-- @...:  {temp="new_common", size = 24}, ...
function Utils.GenerateOtherHtmlStr(str, ...)
    local _tFont = {...}
    local _tWord = string.split(str, "#")
    local html_str = ""
    for k, font in ipairs(_tFont) do
        local str = _tWord[k]
        if str then
            local template = font.temp
            local size = font.size
            html_str = html_str .. Utils.GenerateHtmlStr({str, template, size, 2}, {"", template, size})
        end
    end
    return html_str
end

--[[
    Log输出，可以根据对应的tag开关来决定是否打印
    Utils.SetLogTagEnable 设置开关
    Utils.DebugLog 打印
]]
local LogTags = {}

function Utils.SetLogTagEnable( tag,enable )
    LogTags[tag] = false
end

function Utils.DebugLog( tag,... )
    if not ConstantConfig.enableLog then return end
    --
    if LogTags[tag] then
        local out_str = tostring(tag).." : "
        local param = nil
        for i=1,select("#",...) do
            param = select(i,...)

            if type(param) == "nil" then
                param = "nil"
            -- elseif type(param) == "string" then
            --     param = "\""..param.."\""
            elseif type(param) == "table" then
                local temp = "[lua] -- "..out_str
                param = "\ntable:\n"..Utils.GetTableStr( param ,string.len(temp))
            elseif type(param) == "userdata" then
                param = getmetatable(param)
                local temp = "[lua] -- "..out_str
                param = "\nuserdata_mtab:\n"..Utils.GetTableStr( param , string.len(temp) )
            elseif type(param) == "function" then
                param = tostring(param)
            else
                param = tostring(param)
            end
            out_str = out_str .. param.." "
        end
        print(out_str)
    end
end

--获得table的地址字符串
function Utils.GetTableAddressStr( table )
    if not table then
        return
    end

    local str = tostring(table)
    local pos = string.find(str,":")
    str = string.sub(str,pos + 2)

    return str
end

--获得table字符串
function Utils.GetTableStr( table,level )
    if type(table) ~= "table" then
        return type(table)
    end

    level = level or 0

    local getTableStr = nil
    local checkTable = nil
    local root_tables = {}
    local table_str = nil
    checkTable = function ( _table )
        local str = nil
        local key = Utils.GetTableAddressStr(_table)
        local root = root_tables[key]
        if root then
            str = "(root_table): " .. key
        end
        return str
    end
    getTableStr = function ( _table,front_str )
        local str = nil
        local param = nil
        for k,v in pairs(_table) do

            if type(k) == "string" then
                k = "\""..k.."\""
            elseif type(k) == "userdata" then
                k = "userdata"
            end

            if type(v) == "table" then
                local _str = checkTable(v)
                if _str then
                    param = _str
                else
                    local key = Utils.GetTableAddressStr(v)
                    root_tables[key] = {value = v , name = k}
                    param = "("..tostring(v)..")\n"..getTableStr(v,front_str.." ")
                end
            elseif type(param) == "userdata" then
                param = getmetatable(param)
                param = "userdata_mtab:\n"..getTableStr( param,front_str.." " )
            elseif type(v) == "string" then
                param = "\""..v.."\""
            else
                param = tostring(v)
            end 

            param = k..": "..param 

            if str == nil then
                str = front_str..param
            else
                str = str.."\n"..front_str..param
            end
        end
        str = str or ""
        return str
    end

    local front_str = ""
    for i=1,level do
        front_str = front_str.." "
    end

    table_str = getTableStr(table,front_str)
    return table_str
end

local timers = {}

function Utils.TimeBegain( name )
    if timers[name] then
        return
    end
    timers[name] = os.clock()
end

function Utils.TimeEnd( name )
    if not timers[name] then
        return
    end

    time = timers[name]
    timers[name] = nil
    time = os.clock() - time
    print(string.format("%s time cost : %s",name,tostring(time)))
end

function Utils.RunTime(func,tag)
   wolf.Utility:TraceTimeBegin(0)
   func()
   wolf.Utility:TraceTimeEnd("RunTime:"..tag)
end

-- 获取logo
function Utils.GetLogoName()
    local logo_name = ""
    local logo_names = {
        --deault 权倾三国
        ["110"]      = "logo_quanqingsanguo", --权倾三国
        ["22000101"] = "logo_zhengbasanguo",  --争霸三国
        ["22000103"] = "logo_kaijiangkuotu",  --开疆扩土
        ["22000105"] = "logo_zhengdedipan",   --朕的地盘
        ["22000106"] = "logo_qibingsanguo",   --起兵三国
        ["900024"]   = "logo_kongchengji",    --三国空城计
        ["900531"]   = "logo_junshitongmeng", --军师同盟
        ["900532"]   = "logo_jiangmousanguo", --将谋三国
        ["90061"]    = "logo_sanguoshengshi", --三国盛世
        ["90063"]    = "logo_guozhizhanhun",  --国之战魂
        ["900631"]   = "logo_guozhizhanhun",  --国之战魂
        ["22000120"] = "logo_guozhizhanhun",  --国之战魂
        ["22000121"] = "logo_sanguowangchao", --三国王朝
        ["22000122"] = "logo_sanguoshengshi", --三国盛世
        ["22000124"] = "logo_zhugong",        --主公受惊了
        ["22000125"] = "logo_junlingrushan",  --军令如山
        ["22000126"] = "logo_luanshi",        --乱世皇权
        ["22000127"] = "logo_quanshisanguo",  --权势三国
        ["22000128"] = "logo_quanqingsanguo", --权倾三国(2)
        ["22000200"] = "logo_guozhansanguo",  --国战三国
        ["22000241"] = "logo_sanguoce",       --三国策
        ["22000242"] = "logo_fenghuosanguo",  --烽火三国
        ["22000351"] = "logo_menglongguojiang",  --猛龙过江
        ["90077"]    = "logo_chuanxingsanguo",  --穿行三国
        ["22000360"] = "logo_chuanxingsanguo", --穿行三国(主包)
        ["22000361"] = "logo_juezhanlangyan",  --绝战狼烟
        ["22000362"] = "logo_sanguoqunxiong",  --三国群雄传
        ["22000363"] = "logo_quanlisanguozhi", --权利三国志
        ["22000364"] = "logo_chuanxinsanguo", --船新三国
        ["22000365"] = "logo_cxsg_zhwsw", --纵横魏蜀吴
        ["22000366"] = "logo_cxsg_qyby", --群英霸业
        ["22000440"] = "logo_sanguobaye", --海天空-三国霸业
        ["22000441"] = "logo_mouluesanguo", --海天空-谋略三国
        ["22000500"] = "logo_mouqujiuzhou", --谋取九州
        -- 海外
        ["500001"]   = "logo_hw_hk",          --雄据三国 安卓
        ["600001"]   = "logo_hw_hk",          --雄据三国 苹果
        ["700001"]   = "logo_hw_vn",          --越南 安卓
        ["800001"]   = "logo_hw_vn",          --越南 苹果
        ["300001"]   = "logo_hw_kor",         --韩国 谷歌女优包
        ["300002"]   = "logo_hw_kor",         --韩国 谷歌和谐包
        ["300003"]   = "logo_hw_kor",         --韩国 备份和谐包
        ["300004"]   = "logo_hw_kor",         --韩国 one女优包
        ["300005"]   = "logo_hw_kor",         --韩国 one和谐包
        ["400001"]   = "logo_hw_kor",         --韩国 苹果
        ["311001"]   = "logo_hw_jp",          --日本 安卓
        ["321001"]   = "logo_hw_jp",          --日本 苹果
        -- ["100001"]   = "logo_hw_yn_idn",      --印尼 安卓
        -- ["200001"]   = "logo_hw_yn_idn",      --印尼 苹果
        ["90102"]    = "logo_xiaoyongwushuang",  --爱上游戏专服 安卓
        ["901021"]   = "logo_xiaoyongwushuang",  --爱上游戏专服 ios
    }
    --
    if ProductLine.efunRPIN == true then
        if ClientLocalData.UserInfo.language == "6" then
            return "logo_hw_yn_idn" --印尼 印尼文logo
        else
            return "logo_hw_yn_en" --印尼 英文logo
        end
    elseif ProductLine.efunXM == true then
        return "logo_hw_sm"
    elseif logo_names[SdkMgr.CallGetChannelId()] ~= nil then
        logo_name = logo_names[SdkMgr.CallGetChannelId()]
    else
        logo_name = logo_names["110"]
    end

    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg)
            if arg == "1" then
                logo_name = "logo_zhugong"
            end
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getManifestValue", { "show_zhugong" , func }, "(Ljava/lang/String;I)V")
    end

    if "851" == ConstantConfig.buildChannel then
        logo_name = "logo_sgyh"
    end

    return logo_name
end

-- 获取背景图
function Utils.GetLoginBgName()
    local bg_name = ""
    local bg_names = {
        --deault 权倾三国
        ["110"]      = "gongcheng",      --权倾三国
        ["22000100"] = "gongcheng",      --权倾三国(临时)
        ["22000101"] = "liezhenchubing", --争霸三国
        ["22000103"] = "jitanshifa",     --开疆扩土
        ["22000105"] = "gongdian",       --朕的地盘
        ["22000106"] = "shuizhan",       --起兵三国
        ["900531"]   = "junshitongmeng", --军师同盟
        ["900532"]   = "jiangmousanguo", --将谋三国
        ["90061"]    = "yunwa",          --三国盛世
        ["90063"]    = "youwo",          --国之战魂
        ["900631"]   = "youwo",          --国之战魂
        ["22000120"] = "youwo",          --国之战魂
        ["22000121"] = "anfeng",         --三国王朝
        ["22000122"] = "yunwa",          --三国盛世
        ["22000124"] = "zhugong",        --主公受惊了
        ["22000125"] = "youwo_new",      --军令如山
        ["22000126"] = "anfenglogin",    --乱世皇权
        ["22000127"] = "qiangwan",       --权势三国
        ["22000128"] = "gongcheng",      --权倾三国(2)
        ["22000200"] = "liezhenchubing", --国战三国
        ["22000201"] = "gongcheng",      --三国英豪志
        ["22000241"] = "sanguoce",       --三国策
        ["22000242"] = "fenghuosanguo",  --烽火三国
        ["22000351"] = "menglongguojiang",  --猛龙过江
        ["22000360"] = "cxsg_main_login",  --穿行三国
        ["22000361"] = "juezhanlangyan",  --绝战狼烟
        ["22000362"] = "sanguoqunxiong",  --三国群雄传
        ["22000363"] = "quanlisanguozhi", --权利三国志
        ["22000364"] = "cxsg_login_1",     --船新三国
        ["22000365"] = "cxsg_zhwsw",     --纵横魏蜀吴
        ["22000366"] = "cxsg_qyby",     --群英霸业
        ["22000371"] = "qysgz_login",     --群英三国志
        ["22000440"] = "ytk_sanguobaye", --海天空-三国霸业
        ["22000441"] = "ytk_mouluesanguo", --海天空-谋略三国
        ["22000500"] = "mouqujiuzhou_login", --谋取九州
        ["90102"]    = "xiaoyongwushuang_loading", --爱上游戏专服 安卓
        ["901021"]   = "xiaoyongwushuang_loading", --爱上游戏专服 ios
        ["700001"]   = "hw_yn", --海外越南
        ["800001"]   = "hw_yn",  --海外越南
    }
    if bg_names[SdkMgr.CallGetChannelId()] ~= nil then
        bg_name = bg_names[SdkMgr.CallGetChannelId()]
    else
        bg_name = bg_names["110"]
    end

    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg)
            if arg == "1" then
                bg_name = "zhugong"
            end
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getManifestValue", { "show_zhugong" , func }, "(Ljava/lang/String;I)V")
    end

    if bg_name == "gongcheng" then
        bg_name = "celebration"
    end

    if "851" == ConstantConfig.buildChannel then
        bg_name = "sanguoyinghaozhi"
    end

    return bg_name
end

-- 获取背景图
function Utils.GetRandomBgName()
    if ProductLine.useEfun == true and cc.PLATFORM_OS_ANDROID == TargetPlatform then
        return "hw_kor_ex_" .. tostring(math.random(1, 10))
    elseif ProductLine.efunRPIN == true then
        if again ~= true then
            if Utils._idnImageStep == nil then
                Utils._idnImageStep = 1
            else
                Utils._idnImageStep = Utils._idnImageStep + 1
                if Utils._idnImageStep > 5 then
                    -- 5 图轮播
                    Utils._idnImageStep = 1
                end
            end
        end
        return "idn_loading_" .. tostring(Utils._idnImageStep)
    elseif ProductLine.efunXM == true then
        if again ~= true then
            if Utils._xmImageStep == nil then
                Utils._xmImageStep = 1
            else
                Utils._xmImageStep = Utils._xmImageStep + 1
                if Utils._xmImageStep > 5 then
                    -- 5 图轮播
                    Utils._xmImageStep = 1
                end
            end
        end
        return "xm_loading_" .. tostring(Utils._xmImageStep)
    elseif ProductLine.useMobo == true then
        return "hw_3q_" .. tostring(math.random(1, 7))
    else
        local bg_names = { "gongdian", "jitanshifa", "liangjunduizhi", "liezhenchubing", "shiji", "shuizhan", "zhuangyuan"}
        return bg_names[math.random(1, #bg_names)]
    end
end

function Utils.GetTextNum(num)
    --
    local base_unit = {"shi", "bai", "qian",}
    local super_unit = {"wan", "yi", "zao",}
    --
    local text_num = ""
    --
    local _tNums = {}
    while(0~=math.floor(num/10000)) do
        table.insert(_tNums, num%10000)
        num = math.floor(num/10000)
    end
    table.insert(_tNums, num)
    for i = #_tNums, 1, -1 do
        local _tNum = {}
        local num = _tNums[i]
        while(0~=math.floor(num/10)) do
            table.insert(_tNum, num%10)
            num = math.floor(num/10)
        end
        table.insert(_tNum, num)
        --
        for j = #_tNum, 1, -1 do
            local unit = ""
            if j > 1 and _tNum[j] > 0 then
                unit = Utils.GetString("san_slg_unit_"..base_unit[j-1])
            end
            text_num = text_num ..Utils.GetString("san_slg_num_".._tNum[j]) .. unit
        end
        if i > 1 then
            text_num = text_num .. Utils.GetString("san_slg_unit_"..super_unit[i-1])
        end
    end
    return text_num
end

-- 获取设备所在时区
function Utils.TimeZone()
    if Utils._timeZone == nil then
        Utils._timeZone = os.difftime(os.time(os.date("*t")), os.time(os.date("!*t", os.time())))/3600
    end
    return Utils._timeZone
end

-- 获取设备所在时区
function Utils.TimeToGMT(unix_timestamp, zone, isMSec)
    if zone == nil then
        if  ProductLine.useEfun == true or ProductLine.UseJPSixWaves then
            zone = 9
        elseif ProductLine.efunRPIN == true then
            zone = 7
        elseif ProductLine.useMobo == true then
            zone = 7
        else
            zone = 8
        end
    end
    --
    -- if os.date("!*t", unix_timestamp) == nil or (os.date("!*t", unix_timestamp).year ~= nil and os.date("!*t", unix_timestamp).year > 0 )then
    --     -- 转为秒数
    --     unix_timestamp = unix_timestamp / 1000
    -- end
    if isMSec == nil then isMSec = false end
    if isMSec then
        -- 转为秒数
        unix_timestamp = unix_timestamp / 1000
    end
    
    --
    local time = unix_timestamp - (Utils.TimeZone() - zone) * 3600 --转化目标时区
    return time
end

--数字转字符串以逗号隔开
function Utils.NumberFormat(amount, deperator)
    if type(amount) == "number" then
        if amount <= 0 then
            return 0
        end
        --取整
       amount = math.floor(amount)
    end
    local str1 =""

    amount = tostring(amount)
    local strLen = string.len(amount)

    if strLen < 5 then
        return amount
    end

    if deperator == nil then
        deperator = ","
    end
    deperator = tostring(deperator)
    
    --控制每3位加一个逗号
    local j = 0
    for i = strLen, 1 , -1 do
        j = j + 1
        local temp = tostring(string.sub(amount, i, i))
        str1 = temp..str1

        if j == 3 then
            --金额的最后一个数字正好满足3位时，其前面不用加逗号，例:500
            if i ~= 1 then
                str1 = deperator..str1
            end
            j = 0
        end
    end
    return str1
end