--精灵
SSpriteMgr = SSpriteMgr or {}
SSpriteMgr.__name = "SSpriteMgr"

SSpriteMgr.Limit = 10

function SSpriteMgr.Init()
end

function SSpriteMgr.Free()
end

function SSpriteMgr.Start()
    SSpriteMgr.quene = {}
    SSpriteMgr.heroids = HeroConfig.GetExclueRedHeroId()
end

function SSpriteMgr.Over()
    if SSpriteMgr.quene then
        for k,wsprite in pairs(SSpriteMgr.quene) do
            wsprite:Free()
        end
        SSpriteMgr.quene = {}
    end
end

function SSpriteMgr.AddSprite(data)
    if table.GetN(SSpriteMgr.quene) > SSpriteMgr.Limit then
        print("quene has enough.")
        return
    end
    local id = data.id..os.clock()
    SSpriteMgr.quene[id] = SSpriteModel.new(data)
    SSpriteMgr.quene[id]:Play(id,function (backid)
         SSpriteMgr.quene[backid]:Free()
         SSpriteMgr.quene[backid] = nil
    end)
    AudioMgr.PlaySound(AudioMgr.WorldSound.Dupl)
end

function SSpriteMgr.DelSprite(uid)
    local wsprite = SSpriteMgr.quene[uid]
    if wsprite then
        wsprite:Free()
    end
    SSpriteMgr.quene[uid] = nil
end

function SSpriteMgr.PushSprite(data)
    --官員令
    if data.way == "MUSTER" then
        if data.isIn then
            SSpriteMgr.AddSprite(data) 
        else
            SSpriteMgr.DelSprite(id) 
        end      
    end
end

function SSpriteMgr.TestPush()
    local herodata = HeroConfig.GetHeroDataByID(SSpriteMgr.heroids[math.random(1, #SSpriteMgr.heroids)])

    local data = {
        armyId=3,
        mainGeneralId=105,
        force=1,
        playerId=472,
        way="MUSTER",
        playerName="story_chapter_tjsb",
        mainGeneralPic=herodata.pic,
        serverId=101,
        isIn=true,
        mainGeneralTroopId=301,
        type=101,
        mainGeneralName=herodata.name,
        areaId=133,
        id=math.random(1,10000),
    }
    SSpriteMgr.PushSprite(data)
end

 