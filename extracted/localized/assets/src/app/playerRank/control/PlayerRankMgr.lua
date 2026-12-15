PlayerRankMgr = tableEx("PlayerRankMgr",PlayerRankMgr)

local max_row = 300

function PlayerRankMgr.Init( ... )
	-- body
end

function PlayerRankMgr.Free( ... )
	-- body
end

function PlayerRankMgr.Start( type )
	Utils.SetLogTagEnable("PlayerRank",true)
	PlayerRankMgr.operationQueue = {}
	PlayerRankMgr.dataMgr = require("src.app.playerRank.model.PlayerRankData").new()
	PlayerRankMgr.view = require("src.app.playerRank.view.PlayerRankView").new()
	UITitle.SetTitle("PlayerRankMgr","list_rank.layout",0,"san_slg_btn_common_rank")
	type = type or 1
	PlayerRankMgr.view:InitTabByIdx(type - 1)
	-- PlayerRankMgr.ShowRankByType(type)
end

function PlayerRankMgr.ShowRankInOtherMgr( type,view )
	type = type or 1
	PlayerRankMgr.operationQueue = {}
	PlayerRankMgr.dataMgr = require("src.app.playerRank.model.PlayerRankData").new()
	PlayerRankMgr.view = view
	PlayerRankMgr.ShowRankByType(type)
end

function PlayerRankMgr.Over(  )
	PlayerRankMgr.operationQueue = {}
	PlayerRankMgr.dataMgr = nil
	PlayerRankMgr.isCross = false
	if PlayerRankMgr.view ~= nil then
		PlayerRankMgr.view:Over()
	end
	
	PlayerRankMgr.view = nil
end

function PlayerRankMgr.CheckShow(  )
	
end

function PlayerRankMgr.ShowRankByType( type, from, to , calBack )
	
	if type ~= PlayerRankMgr.cur_type then
		PlayerRankMgr.dataMgr:ClearData()
	end

	PlayerRankMgr.cur_type = type

	from = from or 1
	to = to or 20

	calBack = calBack or PlayerRankMgr.ShowRank 
	if type == 4 then
        calBack = function ( ... )
            local rank_info = PlayerRankMgr.dataMgr:GetRankInfo()
            if rank_info then
                PlayerRankMgr.ShowRank()
                PlayerRankMgr.LoadChestInfo()
            end
        end
    end

	local params = {}
	params.name = "rank"
	params.rankType = type
	params.fromRank = from
	params.toRank = to
	PlayerRankMgr.lock = true
	PlayerRankMgr.operationQueue[#PlayerRankMgr.operationQueue + 1] = calBack

	PlayerRankMgr.dataMgr:SetRequestParams(params)
	PlayerRankMgr.dataMgr:LoadRankInfo()

end

function PlayerRankMgr.RemoveDelegateAndOverMgr(  )
	PlayerRankMgr.view = nil
	PlayerRankMgr.Over()
end

function PlayerRankMgr.ShowRank( )
	local rank_info = PlayerRankMgr.dataMgr:GetRankInfo()

	if rank_info then
		PlayerRankMgr.view:Show(rank_info)
		PlayerRankMgr.CheckMineRank(rank_info.self)
	end
	PlayerRankMgr.lock = false
end

function PlayerRankMgr.CheckMineRank( rank_info )
	if not rank_info then
		return
	end
	local cur = rank_info.rank
	local key = PlayerData.uniqueId.."_rank_"..PlayerRankMgr.cur_type
	local last = RoleLocalData.GetValueForKey(key)
	local dis = 0
	Utils.DebugLog("PlayerRank","CheckMineRank",key,last)

	if last == 0 then
		last = cur
	end

	if cur == 0 then
		cur = 150
		last = cur
	end
	Utils.DebugLog("PlayerRank","CheckMineRank_1",cur,last,dis)
	if last then
		dis = last - cur
	else
		RoleLocalData.SetValueForKey(key, cur)
	end

	if dis ~= 0 then
		RoleLocalData.SetValueForKey(key, cur)
	end

	PlayerRankMgr.view:SetChangeNum(dis)
end

function PlayerRankMgr.CheckDatas( )

	if PlayerRankMgr.lock then
		return
	end

	local rank_info = PlayerRankMgr.dataMgr:GetRankInfo()
	local count = #rank_info
	Utils.DebugLog("PlayerRank","CheckDatas",count)
	if count < PlayerRankMgr.dataMgr.allCount and count < max_row then
		local function ShowNext( )
			local rank_info = PlayerRankMgr.dataMgr:GetRankInfo()
			local scroll = nil
			if #rank_info > count then
				if PlayerRankMgr.view.box then
					scroll = wolf.UnitUIMgr:GetUINode(PlayerRankMgr.view.box,"rank"):GetCurScroll()
				elseif PlayerRankMgr.view.box_rank then
					scroll = wolf.UnitUIMgr:GetUINode(PlayerRankMgr.view.box_rank,"rank"):GetCurScroll()
				elseif PlayerRankMgr.view.rank_box then
					scroll = wolf.UnitUIMgr:GetUINode(PlayerRankMgr.view.rank_box,"rank"):GetCurScroll()
				end
				PlayerRankMgr.view:SetRankNum(#rank_info,rank_info.self,scroll)
			end
			PlayerRankMgr.lock = false
		end
		PlayerRankMgr.ShowRankByType(PlayerRankMgr.cur_type,count + 1,count + 20,ShowNext)
	end
end

function PlayerRankMgr.GetDatasByIdx( idx )
    local data = PlayerRankMgr.dataMgr:GetRankInfoByIdx( idx + 1 )

    return data
end

function PlayerRankMgr.SetCross(cross)
	PlayerRankMgr.isCross = cross
end

function PlayerRankMgr.ShowPlayerInfo( idx )
	local info = nil
	if idx then
		info = PlayerRankMgr.dataMgr:GetRankInfoByIdx( idx + 1 )
	else
		info = PlayerRankMgr.dataMgr:GetRankInfo().self
	end

	local playerId = info.playerId
	if PlayerRankMgr.isCross == PlayerHeroInfoType.CROSS_ARENA then
        UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.CROSS_ARENA, info.uniqueId, info.serverId)
	elseif PlayerRankMgr.isCross == PlayerHeroInfoType.SECRET_ARENA then
        UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.SECRET_ARENA, info.uniqueId, info.serverId)  
	else
		UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, playerId)
	end
end

function PlayerRankMgr.ShowPlayerPopMenu( idx,node )
	local info = nil
	if idx then
		info = PlayerRankMgr.dataMgr:GetRankInfoByIdx( idx + 1 )
	else
		info = PlayerRankMgr.dataMgr:GetRankInfo().self
	end
	local playerId = info.playerId
	local playerName = info.name
	ChatMgr.ShowPlayerPopup(playerId, playerName, node, info.serverId, info.uniqueId, PlayerRankMgr.isCross)
end

--others
function PlayerRankMgr.LoadChestInfo(  )
	PlayerRankMgr.operationQueue[#PlayerRankMgr.operationQueue + 1] = PlayerRankMgr.ShowChestPanel
	PlayerRankMgr.dataMgr:LoadOccupyChestSection()
end

function PlayerRankMgr.ShowChestPanel( )
	local info = PlayerRankMgr.dataMgr:GetOccupyChestSectionInfo()
	if info then
		PlayerRankMgr.view:ShowBoxPanel(info)
	end
end

function PlayerRankMgr.TryToGetChestRewards( id )
	local params = {}
	params.name = "getPlayerOccupySectionChest"
	params.id = id
	PlayerRankMgr.operationQueue[#PlayerRankMgr.operationQueue + 1] = PlayerRankMgr.ShowChestRewards

	PlayerRankMgr.dataMgr:SetRequestParams(params)
	PlayerRankMgr.dataMgr:RequestChestRewards()

end

function PlayerRankMgr.ShowChestRewards( )
	local rewards = PlayerRankMgr.dataMgr:GetChestRewards()

	if rewards then
		Utils.ShowRewards(rewards)
		PlayerRankMgr.LoadChestInfo()
	end

end

function PlayerRankMgr.NetWorkDidOver( )
	
	local cal = PlayerRankMgr.operationQueue[1]
	if cal then
		table.remove(PlayerRankMgr.operationQueue,1)
		cal()
	end
end
