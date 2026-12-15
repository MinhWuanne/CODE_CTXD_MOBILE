--世界战报
WReportMgr = WReportMgr or {}
WReportMgr.__name = "WReportMgr"

WReportMgr.JSGY = 1
WReportMgr.ZJLS = 2
WReportMgr.PTJS = 3

function WReportMgr.Init()
	WReportMgr.isover = false
end

function WReportMgr.Free()
	WReportMgr.Over()
end

function WReportMgr.Start()
	WReportMgr.isover    = false

	WReportMgr.msglist   = {}
	WReportMgr.winview   = nil
	WReportMgr.btlrun    = false
	WReportMgr.winlist   = {}

	WReportMgr.forceview = nil
	WReportMgr.forcerun  = false
	WReportMgr.forcelist = {}
end

function WReportMgr.Intent()
	WReportMgr.btlrun    = false
	WReportMgr.forcerun  = false
end

function WReportMgr.FreeWinView()
	if WReportMgr.winview then
		WPoolMgr.ReturnWin(WReportMgr.winview)
		WReportMgr.winview = nil
	end
end

function WReportMgr.Over()
	WReportMgr.isover = true
	WReportMgr.FreeWinView()
	WReportMgr.winlist = {}

	if WReportMgr.forceview then
		WReportMgr.forceview:Return()
		WReportMgr.forceview = nil
	end
	WReportMgr.forcelist = {}

	if WReportMgr.msglist then
		for k,v in pairs(WReportMgr.msglist) do
			v:Over()
		end
	end
	WReportMgr.msglist = {}

	WReportMgr.btlrun = false
	WReportMgr.forcerun  = false
end

--世界战斗部队输赢推送(只有赢的推送)
function WReportMgr.WorldBtlResult(result)
	if WReportMgr.isover == true then return end

	table.insert(WReportMgr.winlist,1,result)
	if WReportMgr.btlrun == false then
		WReportMgr.ShowBtlQuene()
	end
end

function WReportMgr.ShowBtlQuene()
	if WReportMgr.isover == true then return end

	if #WReportMgr.winlist > 0 then
		local temp = WPoolMgr.BorrowWin()
		if temp then
			local result = table.remove(WReportMgr.winlist)
			WReportMgr.FreeWinView()
			WReportMgr.winview = temp
			WReportMgr.winview:SetParent(WUIMgr.UIBM1)
			WReportMgr.winview:PlayShow(result,function ()
				WReportMgr.FreeWinView()
				WReportMgr.ShowBtlQuene()
			end)
		end
	end
end

--世界战斗完成事件推送
function WReportMgr.WorldEvtResult(result)
	--占领城池
	if result.occupyAssist ~= nil then
		WReportMgr.WorldForceArea(result.occupyAssist)
		return
	end
	table.insert(WReportMgr.msglist,WReportView.new(result,WUIMgr.UITM,cc.p(0,-180)))
end

--世界占领城池事件推送
function WReportMgr.WorldForceArea(result)
	if result.occupy == nil and result.assist == nil then
		print("WReportMgr.WorldForceArea result is error.")
        return
    end

	table.insert(WReportMgr.forcelist,1,result)
	if WReportMgr.forcerun == false then
		WReportMgr.ShowForceQuene()
	end
end

function WReportMgr.ShowForceQuene()
	if #WReportMgr.forcelist > 0 then
		if WReportMgr.forcerun == false then
			WReportMgr.forcerun = true
			local result = table.remove(WReportMgr.forcelist)
			WReportMgr.forceview = WPoolMgr.BorrowForce()
			WReportMgr.forceview:SetParent(WUIMgr.UIBM1)
			WReportMgr.forceview:PlayShow(result,function ()
				if WReportMgr.forceview then
					WReportMgr.forceview:Return()
				end
				WReportMgr.forcerun = false
				WReportMgr.ShowForceQuene()
			end)
		end
	else
		WReportMgr.forcerun = false
	end
end

--测试用例
function WReportMgr.Test()
	local result = {
		state=4,
		data={
			winner={
				playerId=142,
				forceId=1,
				playerName="无忌",
				armyId=1,
				mainGeneralPic="xiaoqiao",
				killNum=0,
				maxHp = 10000,
				hp = 5000, 
				playerLv = 50,
				hurt = 3000,
			},
			loser={
				playerId=1,
				forceId=2,
				playerName="月初",
				armyId=1,
				mainGeneralPic="diaochan",
				killNum=0,
				maxHp = 10000,
				hp = 0, 
				hurt = 10000,
				playerLv = 40,
			},
		}
	}
	WReportMgr.WorldBtlResult(result.data)

	-- local result = {
	-- 	["state"] = 4,
	-- 	["data"] = {
	-- 	    ["killOfficial"] = {
	-- 	        ["winner"] = {
	-- 	            ["playerName"] = "艾代丝",
	-- 	            ["forceId"] = 2,
	-- 	        },
	-- 	        ["loser"] = {
	-- 	            ["forceId"] = 1,
	-- 	            ["playerName"] = "魏国远征军",
	-- 	            ["officialLv"] =1,
	-- 	        },
	-- 	    },
	-- 	},
	-- }


	-- local result = {
	-- 	state = 4,
	-- 	data = {
	-- 	    occupyAssist = {
	-- 	        areaId= 201,
	-- 	        orgForceId= 1,
	-- 	        occupy = {
	-- 	            {
	-- 	                mainGeneralPic= "caiwenji"
	-- 	            }
	-- 	        },
	-- 	        assist= {
	-- 	            {
	-- 	                mainGeneralPic= "zhangliang"
	-- 	            },
	-- 	            {
	-- 	                mainGeneralPic= "caiwenji"
	-- 	            }
	-- 	        }
	-- 	    },
	-- 	},
	-- }
	-- WReportMgr.WorldEvtResult(result.data)
end
