
--国家结盟
WUnionMgr = WUnionMgr or {}
WUnionMgr.__name = "WUnionMgr"
--Init,Free,Over都会初始化
function WUnionMgr.Alloc()
     --结盟列表
end

function WUnionMgr.Init()
    WUnionMgr.unionlist = nil
end

function WUnionMgr.Free()
	WUnionMgr.unionlist = nil
end

function WUnionMgr.Start()
end

function WUnionMgr.Over()
end

-- leagueMode    --1结盟   --2双雄争霸
-- forceId1      --弱      --强 
-- forceId2      --弱      --强
-- forceId3      --强

--1.魏;2.蜀;3.吴;4.蛮、群
function WUnionMgr.InitUnionList(union)
	if PageMgr.IsInWorldMgr() then 
		if union == nil  then 
			WUnionMgr.SetUnionVisible(false)
			return
		else
			WUnionMgr.SetUnionVisible(true)
		end
		WUnionMgr.unionlist = union
		WUnionMgr.UpdateUnionName(union)
		WUnionMgr.UpdateMiniUnion(union)
	else
		WUnionMgr.SetUnionVisible(false)
	end
end

--推送
function WUnionMgr.PushUnion(union)
	if union ~= nil and union.league ~= nil then
		WUnionMgr.InitUnionList(union.league)
	else
		print("XP:WUnionMgr.PushUnion == nil")
		WUnionMgr.SetUnionVisible(false)
	end
end

--推送
function WUnionMgr.UpdateMiniUnion(union)
	if not WUnionMgr.miniview then
		WUnionMgr.miniview = MainUI.GetMiniUnion()
		WUnionMgr.ivleft1  = wolf.UnitUIMgr:GetUINode(WUnionMgr.miniview, "left1")
		WUnionMgr.ivleft2  = wolf.UnitUIMgr:GetUINode(WUnionMgr.miniview, "left2")
		WUnionMgr.ivright  = wolf.UnitUIMgr:GetUINode(WUnionMgr.miniview, "right")
	end
	
	if union.leagueMode == WTag.NATION_LEAGUE then
		-- WUnionMgr.ivleft1:SetImageInfo(Utils.GetMapNationIcon(union.forceId1))
		-- WUnionMgr.ivleft2:SetImageInfo(Utils.GetMapNationIcon(union.forceId2))
		-- WUnionMgr.ivright:SetImageInfo(Utils.GetMapNationIcon(union.forceId3))
		Utils.GetNationAlias(WUnionMgr.ivleft1, union.forceId1,"",cc.p(-2,-2))
		Utils.GetNationAlias(WUnionMgr.ivleft2, union.forceId2,"",cc.p(-2,-2))
		Utils.GetNationAlias(WUnionMgr.ivright, union.forceId3,"",cc.p(-2,-2))
	else
		-- WUnionMgr.ivleft2:SetImageInfo(Utils.GetMapNationIcon(union.forceId1))
		-- WUnionMgr.ivright:SetImageInfo(Utils.GetMapNationIcon(union.forceId2))
		Utils.GetNationAlias(WUnionMgr.ivleft2, union.forceId1,"",cc.p(-2,-2))
		Utils.GetNationAlias(WUnionMgr.ivright, union.forceId2,"",cc.p(-2,-2))
	end
	WUnionMgr.ivleft1:SetVisible(union.leagueMode == WTag.NATION_LEAGUE)
	WUnionMgr.miniview:Show()
end

--获取联盟信息
function WUnionMgr.GetUnitList()
    return WUnionMgr.unionlist
end

--获取联盟信息
function WUnionMgr.UpdateUnionName(union)
	local name = Utils.GetString(Utils.GetNationName(union.forceId1))
				..
				Utils.GetString(Utils.GetNationName(union.forceId2))
				..
				Utils.GetString("san_slg_union")
	MainUI.SetUnionTips( name )
end

--获取联盟信息
function WUnionMgr.SetUnionVisible(visible)
	MainUI.SetUnionVisible(visible)
end
