--精灵
WSpriteMgr = WSpriteMgr or {}
WSpriteMgr.__name = "WSpriteMgr"

WSpriteMgr.Limit = 10

function WSpriteMgr.Init()
    WSpriteMgr.quene = {}
end

function WSpriteMgr.Free()
    for k,wsprite in pairs(WSpriteMgr.quene) do
        wsprite:Free()
    end
    WSpriteMgr.quene = {}
end

function WSpriteMgr.Start()
end

function WSpriteMgr.Over()
end

function WSpriteMgr.AddSprite(data)
    if table.GetN(WSpriteMgr.quene) > WSpriteMgr.Limit then
        print("quene has enough.")
        return
    end
    local id = data.id..os.clock()
    WSpriteMgr.quene[id] = WSpriteModel.new(data)
    WSpriteMgr.quene[id]:Play(id,function (backid)
         WSpriteMgr.quene[backid]:Free()
         WSpriteMgr.quene[backid] = nil
         WArmyMgr.UpdatePos()
    end)
    AudioMgr.PlaySound(AudioMgr.WorldSound.Dupl)
end

function WSpriteMgr.DelSprite(uid)
    local wsprite = WSpriteMgr.quene[uid]
    if wsprite then
        wsprite:Free()
    end
    WSpriteMgr.quene[uid] = nil
end

function WSpriteMgr.PushSprite(data)
    --官員令
    if data.way == "MUSTER" then
        if data.isIn then
            WSpriteMgr.AddSprite(data) 
        else
            WSpriteMgr.DelSprite(id) 
        end      
    end
end

function WSpriteMgr.UpdatePos()
    -- WViewMgr.EfNd:SetLocalPos(WViewMgr.GetMapPos())
end

function WSpriteMgr.TestPush()
    local data = {
        armyId=3,
        mainGeneralId=105,
        force=1,
        playerId=472,
        way=6,
        playerName="任晓啸",
        mainGeneralPic="huangzhong",
        serverId=101,
        isIn=true,
        mainGeneralTroopId=301,
        type=101,
        mainGeneralName="黄忠",
        areaId=133,
        id=math.random(1,10000),
    }
    WViewMgr.MoveTo(WRoadMgr.GetCityPos(data.areaId))
    WSpriteMgr.PushSprite(data)
end

 