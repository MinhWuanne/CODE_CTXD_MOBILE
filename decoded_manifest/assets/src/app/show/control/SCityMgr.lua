--世界地图秀
SCityMgr = SCityMgr or {}
SCityMgr.__name = "SCityMgr"

function SCityMgr.Init()
	SCityMgr.firelist = {}
	SCityMgr.soundplaying    = false

end

function SCityMgr.Start()

end

function SCityMgr.Over()
	SCityMgr.CloseSound()
end

function SCityMgr.Free()
	SCityMgr.CloseSound()
	for k,v in pairs(SCityMgr.firelist) do
		v:Stop()
		v:LeaveParent()
		v:UnActive()
		v = nil
	end
end

--添加城池戰火
function SCityMgr.PlayFightFire(fireid)
	SCityMgr.CheckSound()
	if SCityMgr.firelist[fireid] then
		return 
	end
	local fire = display.newDragonBones()
    fire:NotReleaseByParent()
    fire:SetFileInfo("Data/Art/DragonBones/world/fire/fire.xml")
    fire:SetResData("effect_shijie_fire/effect_shijie_fire")
    fire:Play()
    fire:SetLocalScale(fireid == 1 and cc.p(2,2) or cc.p(1,1))
    fire:SetLocalPos(ShowCfg.firelist[fireid])
    SMapMgr.mapview1.rdview:AddChildAt(fire,0)
    SCityMgr.firelist[fireid] = fire
end

--检查是否播放战火音效
function SCityMgr.CheckSound()
    if table.GetN(SCityMgr.firelist) > 0 then
        if not SCityMgr.soundplaying then
            AudioMgr.PlaySound(AudioMgr.AmbienceSound.Fire, true)
            SCityMgr.soundplaying = true
        end
    else
        if SCityMgr.soundplaying then 
            AudioMgr.StopSound(AudioMgr.AmbienceSound.Fire)
            SCityMgr.soundplaying = false
        end
    end
end

function SCityMgr.CloseSound()
    if SCityMgr.soundplaying then
        AudioMgr.StopSound(AudioMgr.AmbienceSound.Fire)
    end
    SCityMgr.soundplaying = false
end