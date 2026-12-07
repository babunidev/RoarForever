"""Run with Python + lupa (Lua 5.1). No files are written to the game folder."""
from pathlib import Path
import re
from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]

def boot(locale='enUS', saved=None):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.globals().testLocale = locale
    lua.execute('''
        frames={}; sounds={}; soundKits={}; sent={}; stopped={}; timers={}; addonSent={}; SlashCmdList={}; hash_SlashCmdList={}; UISpecialFrames={}
        now=100; grouped=false; playerPos={x=0,y=0,instanceID=0}; addonSendResult=0; instanceType='none'
        secretValues={}; secretChecks={}
        function issecretvalue(v)
            if v==nil then return false end
            if secretValues[v] then
                secretChecks[v]=(secretChecks[v] or 0)+1
                return true
            end
            return false
        end
        units={player={name='Tester',realm='Home',guid='Player-self'},
            mouseover={name='Other',realm='Away',guid='Player-other'}}
        function GetLocale() return testLocale end
        local noop=function() end
        local methods={}
        for _,k in ipairs({'SetSize','SetFrameStrata','SetClampedToScreen',
            'SetMovable','EnableMouse','RegisterForDrag','StartMoving','StopMovingOrSizing',
            'SetWidth','SetJustifyH','SetScrollChild','SetTexture','SetOwner','RegisterForClicks',
            'SetHighlightTexture','SetFrameLevel','AddLine'}) do methods[k]=noop end
        function methods:ClearAllPoints() self.point=nil end
        function methods:SetPoint(...) self.point={...} end
        function methods:GetWidth() return 140 end
        function methods:GetHeight() return 140 end
        function methods:GetCenter() return 500,400 end
        function methods:GetEffectiveScale() return 1 end
        function methods:SetText(t) self.text=t end
        function methods:RegisterEvent(e) self.events[e]=true end
        function methods:SetScript(e,f) self.scripts[e]=f end
        function methods:GetChecked() return self.checked end
        function methods:SetChecked(v) self.checked=v end
        function methods:IsShown() return self.shown end
        function methods:Show() self.shown=true; if self.scripts.OnShow then self.scripts.OnShow(self) end end
        function methods:Hide() self.shown=false end
        function methods:CreateFontString() return CreateFrame('FontString') end
        function methods:CreateTexture() return CreateFrame('Texture') end
        function CreateFrame(kind,name,parent,template)
            local f=setmetatable({kind=kind,name=name,parent=parent,template=template,events={},scripts={}}, {__index=methods})
            if template=='BasicFrameTemplateWithInset' then f.TitleText=CreateFrame('FontString') end
            if name then _G[name]=f end
            frames[#frames+1]=f
            return f
        end
        UIParent=CreateFrame('Frame'); GameTooltip=CreateFrame('Tooltip')
        function UnitExists(u) return units[u]~=nil end
        function UnitGUID(u) return units[u] and units[u].guid end
        function UnitName(u) local p=units[u]; if p then return p.name,p.realm end end
        UnitFullName=UnitName
        guidRace={['Player-self']='Gnome',['Player-other']='Gnome',['Player-friend']='Gnome',['Player-stranger']='Gnome'}
        function UnitRace(u)
            local p=units[u]; local r=(p and guidRace[p.guid]) or 'Gnome'
            return r,r
        end
        function GetNormalizedRealmName() return 'Home' end
        function GetPlayerInfoByGUID(guid)
            local r=guidRace[guid] or 'Gnome'
            local sex=(guidSex[guid]) or ((r=='Orc' or r=='Human') and 2) or 3
            return 'Warrior','WARRIOR',r,r,sex
        end
        guidSex={}
        function UnitSex(u)
            local p=units[u]
            if p and guidSex[p.guid] then return guidSex[p.guid] end
            local r=p and guidRace[p.guid]
            if r=='Orc' or r=='Human' then return 2 end
            return 3
        end
        playerFaction='Horde'
        function UnitFactionGroup() return playerFaction end
        function IsInGroup() return grouped end
        function IsInRaid() return raided or false end
        function IsInInstance() return instanceType~='none', instanceType end
        function UnitInParty(u) return u:match('^party')~=nil end
        function GetTime() return now end
        function UnitPosition() return playerPos.x, playerPos.y, 0, playerPos.instanceID end
        soundChannels={}
        playerAuras={}
        function PlaySoundFile(id, channel)
            sounds[#sounds+1]=id
            soundChannels[#soundChannels+1]=channel
            return true,#sounds
        end
        C_UnitAuras={
            GetAuraDataByIndex=function(unit, index)
                local list=playerAuras[unit]
                local spellId=list and list[index]
                if not spellId then return nil end
                return {spellId=spellId}
            end,
        }
        function StopSound(id) stopped[#stopped+1]=id end
        C_Sound={PlaySound=function(id,_,_,_,_,volume)
            soundKits[#soundKits+1]={id=id, volume=volume or 1}
            return true, #soundKits
        end}
        function SendChatMessage(text, kind) sent[#sent+1]={text=text, kind=kind or 'SAY'} end
        -- Match production: prefer C_ChatInfo when present (pre-0.5.5 train path).
        C_ChatInfo={
            SendChatMessage=function(text, kind) sent[#sent+1]={text=text, kind='C_'..(kind or 'SAY')} end,
            RegisterAddonMessagePrefix=function(prefix) registeredPrefix=prefix end,
            SendAddonMessage=function(prefix, payload, channel)
                addonSent[#addonSent+1]={prefix=prefix, payload=payload, channel=channel}
                return addonSendResult
            end,
        }
        doEmoteCallsHook=true; doEmoteCalls={}
        function DoEmote(token, msg)
            doEmoteCalls[#doEmoteCalls+1]=token; lastEmoteMsg=msg
            if doEmoteCallsHook and emoteHook then emoteHook(token) end
        end
        function hooksecurefunc(_,fn) emoteHook=fn end
        C_Timer={After=function(_,fn) timers[#timers+1]=fn end}
        function flush() local pending=timers; timers={}; for _,f in ipairs(pending) do f() end end
        function upvalue(fn,key)
            for i=1,100 do local k,v=debug.getupvalue(fn,i); if k==key then return v end; if not k then break end end
        end
        function event(kind,text,sender,guid)
            for _,f in ipairs(frames) do if f.events[kind] then
                f.scripts.OnEvent(f,kind,text,sender,nil,nil,nil,nil,nil,nil,nil,nil,nil,guid)
            end end
        end
        function addon(prefix,payload,channel,sender)
            for _,f in ipairs(frames) do if f.events.CHAT_MSG_ADDON then
                -- Forever CHAT_MSG_ADDON has no sender GUID; model the real payload.
                f.scripts.OnEvent(f,'CHAT_MSG_ADDON',prefix,payload,channel,sender,nil,nil,nil,nil,nil)
            end end
        end
    ''')
    ns=lua.table()
    for name in ('Locales.lua','RoarForever.lua','Options.lua'):
        lua.execute((ROOT/name).read_text(encoding='utf-8'), 'RoarForever', ns)
    lua.globals().RF=ns
    if saved: lua.execute(saved)
    lua.execute('''
        for _,f in ipairs(frames) do
            if f.events.CHAT_MSG_TEXT_EMOTE then
                handler=f.scripts.OnEvent
                HandleChatEmote=upvalue(handler,'HandleChatEmote')
                DetectEmote=upvalue(HandleChatEmote,'DetectEmote')
                PlayTextFallback=upvalue(HandleChatEmote,'PlayTextEmote')
                IsLocalPlayer=upvalue(upvalue(PlayTextFallback,'ShouldRestoreFromText'),'IsLocalPlayer')
                CanPlayForSender=upvalue(PlayTextFallback,'CanPlayForSender')
                GetSenderVoiceKey=upvalue(PlayTextFallback,'GetSenderVoiceKey')
                FindUnitBySender=upvalue(GetSenderVoiceKey,'FindUnitBySender')
            end
        end
    ''')
    return lua,ns

count=0
for locale in ('enUS','deDE','frFR','esES','ruRU','enGB','esMX'):
    lua,ns=boot(locale)
    detect=lua.globals().DetectEmote
    for _,row in ns.locale.templates.items():
        text=row[2]
        text=re.sub(r'\|3-\d\((.*?)\)',r'\1',text).replace('|2 ', 'de ')
        text=re.sub(r'%(?:[12]\$)?s','Alice',text)
        result=detect(text,'CHAT_MSG_TEXT_EMOTE','Alice')
        assert result==(row[1] or None), (locale,text,row[1],result)
        count+=1
    ns.OpenOptions()
    assert len(lua.globals().RoarForeverOptions.rows)==0  # keyed table, checked below
    assert sum(1 for _ in lua.globals().RoarForeverOptions.rows.items())==39

lua,ns=boot()
lua.execute('''
local detect=DetectEmote
assert(detect('Other checks her mana potions.','CHAT_MSG_EMOTE','Other')==nil)
assert(detect('Other roars with laughter.','CHAT_MSG_EMOTE','Other')==nil)
assert(detect('Other checks her mana potions.','CHAT_MSG_TEXT_EMOTE','Other')==nil)
assert(detect('Other congratulates Dingle.','CHAT_MSG_TEXT_EMOTE','Other')=='congrats')
assert(detect('Dingbat congratulates everyone.','CHAT_MSG_TEXT_EMOTE','Dingbat')=='congrats')
assert(detect('Other congratulates Alice.','CHAT_MSG_TEXT_EMOTE','Other')=='congrats')
assert(detect('Other blows a train whistle. Choo choo!','CHAT_MSG_EMOTE','Other')=='train')
assert(detect('Other discusses a train whistle.','CHAT_MSG_EMOTE','Other')==nil)
assert(detect('Other cheers for the Horde! For the Horde!','CHAT_MSG_EMOTE','Other')=='forthehorde')
assert(detect('Other cheers for the Horde!','CHAT_MSG_EMOTE','Other')==nil)
assert(detect('Other yells for the Horde in general.','CHAT_MSG_EMOTE','Other')==nil)
assert(detect('Other cheers for the Alliance! For the Alliance!','CHAT_MSG_EMOTE','Other')=='forthealliance')
assert(detect('Other cheers for the Alliance!','CHAT_MSG_EMOTE','Other')==nil)
assert(detect('Other talks about the Alliance casually.','CHAT_MSG_EMOTE','Other')==nil)
local isSelf=IsLocalPlayer
assert(not isSelf('Tester-Away','Player-other'))
assert(not isSelf('Tester-Away',nil))
assert(isSelf('Tester-Home',nil))
assert(isSelf('Different display name','Player-self'))

-- Forever restricted maps can return secret unit identity values for target/focus/mouseover.
-- The simulator cannot create Blizzard-tagged secret Lua values, so mark ordinary sentinels
-- and assert the production guard detects and skips them before identity matching.
local originalTarget=units.target
units.target={name='DungeonMob',realm='Away',guid='Creature-secret'}
secretValues.DungeonMob=true
secretValues['Creature-secret']=true
local beforeSecretTargetChecks=secretChecks.DungeonMob or 0
assert(isSelf('Tester',nil))
assert((secretChecks.DungeonMob or 0)==beforeSecretTargetChecks)
assert(FindUnitBySender('Nobody',nil)==nil)
assert((secretChecks.DungeonMob or 0)>beforeSecretTargetChecks)
assert(FindUnitBySender('Nobody','Player-missing')==nil)
assert((secretChecks['Creature-secret'] or 0)>0)
secretValues.HiddenSender=true
assert(not isSelf('HiddenSender',nil))
assert((secretChecks.HiddenSender or 0)>0)
secretValues['Secret-event-guid']=true
assert(not isSelf('Other','Secret-event-guid'))
assert((secretChecks['Secret-event-guid'] or 0)>0)
units.target=originalTarget

event('CHAT_MSG_TEXT_EMOTE','Other cheers!','Other','Player-other'); assert(#sounds==1)
event('CHAT_MSG_TEXT_EMOTE','Other cheers!','Other','Player-other'); assert(#sounds==1)
now=101; RF.SettingsDB().emotes.cheer=false
event('CHAT_MSG_TEXT_EMOTE','Other cheers!','Other','Player-other'); assert(#sounds==1)
RF.SetAddonEnabled(false); now=102
event('CHAT_MSG_TEXT_EMOTE','Other roars with bestial vigor. So fierce!','Other','Player-other'); flush(); assert(#sounds==1)
-- Preview works even while automatic playback is disabled and sends no chat.
-- Preview stops only its previous preview sample.
local stoppedBeforePreview=#stopped
RF.Preview('cheer'); RF.Preview('joke'); assert(#sounds==3 and #stopped==stoppedBeforePreview+1 and #sent==0)
-- Same speaker restarts (spam): previous handle for that player is stopped.
RF.SetAddonEnabled(true); RF.SettingsDB().emotes.cheer=true; RF.SettingsDB().emotes.roar=true
now=102.5; event('CHAT_MSG_TEXT_EMOTE','Other roars with bestial vigor. So fierce!','Other','Player-other'); flush()
local roarHandle=#sounds
now=103; event('CHAT_MSG_TEXT_EMOTE','Other roars with bestial vigor. So fierce!','Other','Player-other'); flush()
assert(#sounds==roarHandle+1 and stopped[#stopped]==roarHandle)
-- Different speaker overlaps: does not stop the other player's voice.
local stoppedAfterSame=#stopped
units.party1={name='Friend',realm='Home',guid='Player-friend'}; grouped=true
now=103.2; event('CHAT_MSG_TEXT_EMOTE','Friend roars with bestial vigor. So fierce!','Friend','Player-friend'); flush()
assert(#sounds==roarHandle+2 and #stopped==stoppedAfterSame)
grouped=false; units.party1=nil
RF.SetAddonEnabled(false); RF.SettingsDB().emotes.cheer=false
local pools=upvalue(RF.Preview,'previewPools')
assert(#pools.joke>60 and #pools.cheer>16)
RF.OpenOptions()
local panel=RoarForeverOptions
assert(panel.master.checked==false and panel.rows.cheer.checked==false)
panel.rows.cheer.checked=true; panel.rows.cheer.scripts.OnClick(panel.rows.cheer)
assert(RF.EmoteEnabled('cheer'))
panel.master.checked=true; panel.master.scripts.OnClick(panel.master)
assert(RF.AddonEnabled())
panel.announce.checked=false; panel.announce.scripts.OnClick(panel.announce)
local beforeAddon=#addonSent
SlashCmdList.ROARFOREVERTRAIN(); flush(); assert(#sent==0)
-- Chat-only restoration never broadcasts addon packets.
assert(#addonSent==beforeAddon)
panel.announce.checked=true; panel.announce.scripts.OnClick(panel.announce)
SlashCmdList.ROARFOREVERTRAIN(); assert(#sent==1 and sent[1].text=='blows a train whistle. Choo choo!' and sent[1].kind=='C_EMOTE')
now=104; RF.SettingsDB().emotes.train=false
SlashCmdList.ROARFOREVERTRAIN(); assert(#sent==1)
RF.SettingsDB().emotes.train=true
grouped=true; units.party1={name='Friend',realm='Home',guid='Player-friend'}
now=105; event('CHAT_MSG_TEXT_EMOTE','Friend cheers!','Friend','Player-friend'); assert(#sounds==6)
units.mouseover={name='Friend',realm='Away',guid='Player-stranger'}
now=106; event('CHAT_MSG_TEXT_EMOTE','Friend cheers!','Friend','Player-stranger'); assert(#sounds==7)
-- Self/group roar still plays for races without a client roar.
now=107; event('CHAT_MSG_TEXT_EMOTE','You roar with bestial vigor. So fierce!','Tester','Player-self'); assert(#sounds==8)
now=108; event('CHAT_MSG_TEXT_EMOTE','Friend roars with bestial vigor. So fierce!','Friend','Player-friend'); flush(); assert(#sounds==9)
-- Skyborne roar follows the same rule as every other race.
guidRace['Player-self']='Skyborne'; guidRace['Player-friend']='Skyborne'
now=109; event('CHAT_MSG_TEXT_EMOTE','You roar with bestial vigor. So fierce!','Tester','Player-self'); assert(#sounds==10)
now=110; event('CHAT_MSG_TEXT_EMOTE','Friend roars with bestial vigor. So fierce!','Friend','Player-friend'); flush(); assert(#sounds==11)
-- Nearby non-grouped Skyborne roar is still restored.
guidRace['Player-stranger']='Skyborne'
now=111; event('CHAT_MSG_TEXT_EMOTE','Friend roars with bestial vigor. So fierce!','Friend','Player-stranger'); flush(); assert(#sounds==12)
-- /forthehorde: Horde orc plays locally via DoEmote hook; Alliance is refused.
guidRace['Player-self']='Orc'; guidRace['Player-friend']='Orc'; guidRace['Player-stranger']='Orc'; guidRace['Player-other']='Orc'
playerFaction='Alliance'; local beforeSent=#sent; local beforeSounds=#sounds
SlashCmdList.ROARFOREVERFTH(); flush()
assert(#sent==beforeSent and #sounds==beforeSounds)
playerFaction='Horde'; now=112
beforeAddon=#addonSent; local beforeDoEmote=#doEmoteCalls
SlashCmdList.ROARFOREVERFTH()
assert(#sent==beforeSent+1 and sent[#sent].text=='cheers for the Horde! For the Horde!' and sent[#sent].kind=='C_EMOTE')
assert(#sounds==beforeSounds+1 and sounds[#sounds]==1387394)
assert(#addonSent==beforeAddon and #doEmoteCalls==beforeDoEmote)
-- Own announce must not double-play; nearby and grouped others play once from received chat.
now=113; event('CHAT_MSG_EMOTE','cheers for the Horde! For the Horde!','Tester','Player-self'); flush(); assert(#sounds==beforeSounds+1)
now=114; event('CHAT_MSG_EMOTE','cheers for the Horde! For the Horde!','Other','Player-other'); flush(); assert(#sounds==beforeSounds+2)
now=115; event('CHAT_MSG_EMOTE','cheers for the Horde! For the Horde!','Friend','Player-friend'); flush(); assert(#sounds==beforeSounds+3)
RF.SetAddonEnabled(false); now=116
SlashCmdList.ROARFOREVERFTH(); assert(#sounds==beforeSounds+3)
RF.SetAddonEnabled(true)
-- /forthealliance: Alliance human plays; Horde is refused.
guidRace['Player-self']='Human'; guidRace['Player-friend']='Human'; guidRace['Player-other']='Human'
playerFaction='Horde'; beforeSent=#sent; beforeSounds=#sounds
SlashCmdList.ROARFOREVERFTA()
assert(#sent==beforeSent and #sounds==beforeSounds)
playerFaction='Alliance'; now=117
beforeAddon=#addonSent; beforeDoEmote=#doEmoteCalls
SlashCmdList.ROARFOREVERFTA()
assert(#sent==beforeSent+1 and sent[#sent].text=='cheers for the Alliance! For the Alliance!' and sent[#sent].kind=='C_EMOTE')
assert(#sounds==beforeSounds+1 and sounds[#sounds]==1502109)
assert(#doEmoteCalls==beforeDoEmote)
-- Legacy packets cannot replay local faction cries, even with another display name.
addon('RoarForever','1|E|forthealliance|HumanMale|1|||','PARTY','Different local display')
assert(#sounds==beforeSounds+1 and #addonSent==beforeAddon)
now=118; event('CHAT_MSG_EMOTE','cheers for the Alliance! For the Alliance!','Tester','Player-self'); flush(); assert(#sounds==beforeSounds+1)
now=119; event('CHAT_MSG_EMOTE','cheers for the Alliance! For the Alliance!','Other','Player-other'); flush(); assert(#sounds==beforeSounds+2)
now=120; event('CHAT_MSG_EMOTE','cheers for the Alliance! For the Alliance!','Friend','Player-friend'); flush(); assert(#sounds==beforeSounds+3)
-- Slash path is independent of DoEmote entirely; disabling the hook must not matter.
doEmoteCallsHook=false; now=121; beforeSent=#sent; beforeSounds=#sounds; beforeAddon=#addonSent; beforeDoEmote=#doEmoteCalls
SlashCmdList.ROARFOREVERFTA()
assert(#sent==beforeSent+1 and sent[#sent].kind=='C_EMOTE')
assert(#sounds==beforeSounds+1)
assert(#addonSent==beforeAddon and #doEmoteCalls==beforeDoEmote)
doEmoteCallsHook=true

-- Legacy COMM at any time/channel must never trigger sound. Text is authoritative.
grouped=true; units.party1={name='Friend Surname',realm='',guid='Player-friend'}
guidRace['Player-friend']='Human'
local payload='1|E|roar|HumanMale|7|||'
local before=#sounds
for _,channel in ipairs({'SAY','PARTY','RAID','INSTANCE_CHAT'}) do
    addon('RoarForever',payload,channel,'Friend Surname')
end
assert(#sounds==before)
now=130
event('CHAT_MSG_TEXT_EMOTE','Friend Surname roars with bestial vigor. So fierce!','Friend Surname','Player-friend')
assert(#sounds==before+1)
local handle=#sounds
for _,delay in ipairs({0.05,0.1,0.25,0.5,2,10}) do
    now=130+delay
    for _,channel in ipairs({'SAY','PARTY','RAID','INSTANCE_CHAT'}) do
        addon('RoarForever',payload,channel,'Friend Surname')
        addon('RoarForever',payload,channel,'Different local display')
    end
    flush()
    assert(#sounds==before+1)
end
-- Next real roar replaces that player's handle, never another player's handle.
now=141
event('CHAT_MSG_TEXT_EMOTE','Friend Surname roars with bestial vigor. So fierce!','Friend Surname','Player-friend')
assert(#sounds==before+2 and stopped[#stopped]==handle)
-- Group train and ordinary voices remain native; group faction cry is restored.
now=142; before=#sounds
event('CHAT_MSG_EMOTE','blows a train whistle. Choo choo!','Friend Surname','Player-friend')
event('CHAT_MSG_TEXT_EMOTE','Friend Surname cheers!','Friend Surname','Player-friend')
assert(#sounds==before)
event('CHAT_MSG_EMOTE','cheers for the Alliance! For the Alliance!','Friend Surname','Player-friend')
assert(#sounds==before+1)
-- Raid membership uses raid tokens and keeps the same native exclusions.
raided=true; units.raid1=units.party1; units.party1=nil
now=142.5; before=#sounds
event('CHAT_MSG_TEXT_EMOTE','Friend Surname cheers!','Friend Surname','Player-friend')
event('CHAT_MSG_EMOTE','blows a train whistle. Choo choo!','Friend Surname','Player-friend')
assert(#sounds==before)
event('CHAT_MSG_TEXT_EMOTE','Friend Surname roars with bestial vigor. So fierce!','Friend Surname','Player-friend')
assert(#sounds==before+1)
raided=false; units.party1=units.raid1; units.raid1=nil
-- Missing/secret coordinates are never read. No packet is required for text playback.
UnitPosition=function() error('chat-only playback must not query coordinates') end
now=143
event('CHAT_MSG_TEXT_EMOTE','Friend Surname roars with bestial vigor. So fierce!','Friend Surname','Player-friend')
assert(#sounds==before+2)
-- Slash never invokes protected DoEmote. A direct player/macro DoEmote call is
-- still observed by the hook and restores the faction voice once.
local originalDoEmote=DoEmote
DoEmote=function(token) now=now+0.2; originalDoEmote(token); now=now+0.2 end
now=150; before=#sounds; beforeDoEmote=#doEmoteCalls
SlashCmdList.ROARFOREVERFTA(); assert(#sounds==before+1 and #doEmoteCalls==beforeDoEmote)
now=152; DoEmote('FORTHEALLIANCE'); assert(#sounds==before+2 and #doEmoteCalls==beforeDoEmote+1)
assert(#addonSent==0 and registeredPrefix==nil)
-- Own roar is driven only by its chat event; arbitrary legacy echo names do nothing.
now=154; before=#sounds
DoEmote('ROAR')
event('CHAT_MSG_TEXT_EMOTE','You roar with bestial vigor. So fierce!','Tester','Player-self')
for _,channel in ipairs({'PARTY','RAID','INSTANCE_CHAT'}) do
    addon('RoarForever',payload,channel,'Different local display')
end
assert(#sounds==before+1)
-- An intentional repeat after the short cooldown still restarts the voice.
now=now+0.1
event('CHAT_MSG_TEXT_EMOTE','You roar with bestial vigor. So fierce!','Tester','Player-self')
assert(#sounds==before+2 and stopped[#stopped]==before+1)
-- Even if DoEmote would fail or be protected, the addon slash never calls it.
DoEmote=function() error('protected or unsupported native token') end
now=155; before=#sounds
SlashCmdList.ROARFOREVERFTA(); assert(#sounds==before+1)
DoEmote=originalDoEmote
now=156; DoEmote('FORTHEALLIANCE'); assert(#sounds==before+2)

-- Battleground hard-disable: no restored playback, previews, custom slash action,
-- announcements, raw test playback, or hook work while instance type is "pvp".
instanceType='pvp'; now=157
local bgSounds=#sounds; local bgSent=#sent; local bgDoEmote=#doEmoteCalls
event('PLAYER_ENTERING_WORLD')
event('CHAT_MSG_TEXT_EMOTE','Friend Surname roars with bestial vigor. So fierce!','Friend Surname','Player-friend')
assert(#sounds==bgSounds)
assert(not RF.Preview('roar') and #sounds==bgSounds)
SlashCmdList.ROARFOREVER('test roar'); assert(#sounds==bgSounds)
SlashCmdList.ROARFOREVER('id 539992'); assert(#sounds==bgSounds)
SlashCmdList.ROARFOREVERTRAIN(); assert(#sounds==bgSounds and #sent==bgSent and #doEmoteCalls==bgDoEmote)
SlashCmdList.ROARFOREVERFTA(); assert(#sounds==bgSounds and #sent==bgSent and #doEmoteCalls==bgDoEmote)
SlashCmdList.ROARFOREVERFTH(); assert(#sounds==bgSounds and #sent==bgSent and #doEmoteCalls==bgDoEmote)
assert(hash_SlashCmdList['/ROAR']==nil and hash_SlashCmdList['/TRAIN']==nil and hash_SlashCmdList['/FORTHEALLIANCE']==nil)
DoEmote('FORTHEALLIANCE'); assert(#sounds==bgSounds and #sent==bgSent and #doEmoteCalls==bgDoEmote+1)

-- Leaving the battleground automatically restores the prior enabled state.
instanceType='none'; now=158
event('PLAYER_ENTERING_WORLD')
event('CHAT_MSG_TEXT_EMOTE','Friend Surname roars with bestial vigor. So fierce!','Friend Surname','Player-friend')
assert(#sounds==bgSounds+1)
assert(hash_SlashCmdList['/ROAR']=='ROARFOREVERROAR' and hash_SlashCmdList['/TRAIN']=='ROARFOREVERTRAIN')

-- Hello and bye follow the normal non-roar rule.
now=157.1
local helloBefore=#sounds
event('CHAT_MSG_TEXT_EMOTE','You greet Alice with a hearty hello!','Tester','Player-self')
event('CHAT_MSG_TEXT_EMOTE','Friend greets everyone with a hearty hello!','Friend','Player-friend')
assert(#sounds==helloBefore)
grouped=false
now=157.2
event('CHAT_MSG_TEXT_EMOTE','Other waves goodbye to everyone.  Farewell!','Other','Player-other')
assert(#sounds==helloBefore+1)
grouped=true

-- /roar outside a form stays the native emote.
playerAuras.player=nil
now=157.3
local roarSent=#sent
local roarDo=#doEmoteCalls
SlashCmdList.ROARFOREVERROAR()
assert(#doEmoteCalls==roarDo+1 and doEmoteCalls[#doEmoteCalls]=='ROAR' and #sent==roarSent)

-- Bear, cat, and spirit wolf replace the roar sentence with one form line.
playerAuras.player={5487}
now=157.4
roarSent=#sent; roarDo=#doEmoteCalls; local roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(#doEmoteCalls==roarDo and #sent==roarSent+1 and sent[#sent].text=='roars like a bear.' and sent[#sent].kind=='C_EMOTE')
assert(#sounds==roarSounds+1 and sounds[#sounds]==544959)
now=157.5
event('CHAT_MSG_EMOTE','roars like a bear.','Tester','Player-self'); assert(#sounds==roarSounds+1)
event('CHAT_MSG_EMOTE','Friend roars like a bear.','Friend','Player-friend'); assert(#sounds==roarSounds+2)
units.mouseover={name='Stranger',realm='Away',guid='Player-stranger'}
event('CHAT_MSG_EMOTE','Stranger roars like a bear.','Stranger','Player-stranger'); assert(#sounds==roarSounds+3 and sounds[#sounds]==544959)

playerAuras.player={768}
now=157.6
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='roars like a cat.' and sounds[#sounds]==545949 and #sounds==roarSounds+1)

playerAuras.player={2645}
now=157.7
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='howls like a spirit wolf.' and sounds[#sounds]==564222 and #sounds==roarSounds+1)

playerAuras.player={1066}
now=159
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='gurgles like a murloc.' and sounds[#sounds]==556000 and #sounds==roarSounds+1)

playerAuras.player={24858}
now=159.2
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='hoots like a moonkin.' and sounds[#sounds]==549235 and #sounds==roarSounds+1)

-- Travel form, the cheetah, uses the lion/tiger aggro.
playerAuras.player={783}
now=159.4
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='roars like a cheetah.' and sounds[#sounds]==562387 and #sounds==roarSounds+1)

-- A disabled form roar falls back to the normal roar sentence.
RF.SettingsDB().emotes.bearroar=false
playerAuras.player={9634}
now=157.8
roarSent=#sent; roarDo=#doEmoteCalls
SlashCmdList.ROARFOREVERROAR()
assert(#doEmoteCalls==roarDo+1 and doEmoteCalls[#doEmoteCalls]=='ROAR' and #sent==roarSent)
RF.SettingsDB().emotes.bearroar=true

-- Announcements off keep the local form sound and send no line.
RF.SettingsDB().announceTrain=false
playerAuras.player={5487}
now=157.9
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(#sent==roarSent and #sounds==roarSounds+1 and sounds[#sounds]==544959)
RF.SettingsDB().announceTrain=true
playerAuras.player=nil

-- Night Elf bear keeps the shared bear file and the bear sentence.
guidRace['Player-self']='NightElf'
playerAuras.player={5487}
now=170
roarSent=#sent; roarDo=#doEmoteCalls; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(#doEmoteCalls==roarDo and sent[#sent].text=='roars like a bear.' and sounds[#sounds]==544959)

-- Skyborne bear and cat use their own attack voices. Skyborne travel uses
-- the galestrider tallstrider aggro.
guidRace['Player-self']='Skyborne'
now=172
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='roars like an ursera.' and sounds[#sounds]==8207931 and #sounds==roarSounds+1)
RF.SettingsDB().emotes.ursera=false
now=173
roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sounds[#sounds]==544959 and #sounds==roarSounds+1)
RF.SettingsDB().emotes.ursera=true
playerAuras.player={768}
now=174
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='roars like a prideclaw.' and sounds[#sounds]==8207961)
playerAuras.player={783}
now=176
roarSent=#sent; roarSounds=#sounds
SlashCmdList.ROARFOREVERROAR()
assert(sent[#sent].text=='cries like a galestrider.' and sounds[#sounds]==561390)
now=178
event('CHAT_MSG_EMOTE','roars like an ursera.','Tester','Player-self'); assert(#sounds==roarSounds+1)
event('CHAT_MSG_EMOTE','Friend roars like an ursera.','Friend','Player-friend')
assert(#sounds==roarSounds+2 and sounds[#sounds]==8207931)

-- A voiced emote in form is animal speech. Out of form it stays the native token.
playerAuras.player={5487}
now=180
roarSent=#sent; roarDo=#doEmoteCalls; roarSounds=#sounds
SlashCmdList.ROARFOREVERJOKE()
assert(#doEmoteCalls==roarDo and #sent==roarSent+1)
assert(sent[#sent].text=='tells a joke like an ursera, but nobody understands a word.')
assert(#sounds==roarSounds+1 and sounds[#sounds]==8207931)
now=181
event('CHAT_MSG_EMOTE', sent[#sent].text, 'Tester', 'Player-self'); assert(#sounds==roarSounds+1)
playerAuras.player=nil -- out of form, a listener hears the animal
event('CHAT_MSG_EMOTE', 'Friend '..sent[#sent].text, 'Friend', 'Player-friend')
assert(#sounds==roarSounds+2 and sounds[#sounds]==8207931)

guidRace['Player-self']='Gnome'
playerAuras.player=nil
now=182
roarSent=#sent; roarDo=#doEmoteCalls; roarSounds=#sounds
SlashCmdList.ROARFOREVERJOKE()
assert(#doEmoteCalls==roarDo+1 and doEmoteCalls[#doEmoteCalls]=='JOKE' and #sent==roarSent and #sounds==roarSounds)

-- A disabled form row, or a disabled joke row, leaves the joke with the game.
playerAuras.player={5487}
RF.SettingsDB().emotes.bearroar=false
now=183
roarDo=#doEmoteCalls; roarSent=#sent
SlashCmdList.ROARFOREVERJOKE()
assert(#doEmoteCalls==roarDo+1 and doEmoteCalls[#doEmoteCalls]=='JOKE' and #sent==roarSent)
RF.SettingsDB().emotes.bearroar=true
RF.SettingsDB().emotes.joke=false
now=184
roarDo=#doEmoteCalls; roarSent=#sent
SlashCmdList.ROARFOREVERJOKE()
assert(#doEmoteCalls==roarDo+1 and doEmoteCalls[#doEmoteCalls]=='JOKE' and #sent==roarSent)
RF.SettingsDB().emotes.joke=true

-- An unresolved race still plays the shared form file.
local savedInfo=GetPlayerInfoByGUID
GetPlayerInfoByGUID=function() return end
now=185
roarSounds=#sounds
event('CHAT_MSG_EMOTE','Nobody roars like a bear.','Nobody','Player-unknown')
assert(#sounds==roarSounds+1 and sounds[#sounds]==544959)
GetPlayerInfoByGUID=savedInfo
playerAuras.player=nil

-- Dungeons and battlegrounds leave the emote with the game. No form line, no restored sound.
for _, kind in ipairs({'party','pvp','arena'}) do
    instanceType=kind
    playerAuras.player={5487}
    now=now+0.2
    event('PLAYER_ENTERING_WORLD')
    roarSent=#sent; roarDo=#doEmoteCalls; roarSounds=#sounds
    SlashCmdList.ROARFOREVERROAR()
    SlashCmdList.ROARFOREVERJOKE()
    assert(#doEmoteCalls==roarDo and #sent==roarSent and #sounds==roarSounds)
    assert(hash_SlashCmdList['/ROAR']==nil and hash_SlashCmdList['/TRAIN']==nil and hash_SlashCmdList['/JOKE']==nil)
end
instanceType='none'
event('PLAYER_ENTERING_WORLD')
playerAuras.player=nil
assert(hash_SlashCmdList['/ROAR']=='ROARFOREVERROAR' and hash_SlashCmdList['/JOKE']=='ROARFOREVERJOKE')

for i=1,#soundChannels do assert(soundChannels[i]=='Dialog') end

-- All per-speaker state has a hard cap, then expires while idle.
local speakerState=upvalue(CanPlayForSender,'SpeakerState')
local states=upvalue(speakerState,'speakerStates')
local function stateCount() local n=0; for _ in pairs(states) do n=n+1 end; return n end
for i=1,2000 do
    now=160+i*0.001
    event('CHAT_MSG_TEXT_EMOTE','Visitor laughs.','Visitor '..i,'Player-visitor'..i)
    assert(stateCount()<=128)
end
assert(stateCount()==128)
now=400
for _,f in ipairs(frames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f,5) end end
assert(stateCount()==0)
-- Duplicate chat callbacks within the cooldown remain suppressed.
now=240; before=#sounds
for i=1,2 do event('CHAT_MSG_TEXT_EMOTE','Visitor laughs.','Visitor','Player-visitor') end
assert(#sounds==before+1)
''')
# Saved options load after the addon files: no eager defaults overwrite them.
lua,ns=boot(saved="RoarForeverDB={enabled=false,emotes={joke=false},announceTrain=false,existing='kept'}")
assert not ns.AddonEnabled() and not ns.EmoteEnabled('joke') and ns.EmoteEnabled('roar')
assert ns.SettingsDB().existing=='kept' and not ns.SettingsDB().announceTrain
lua.execute('''
RF.OpenOptions()
for key,row in pairs(RoarForeverOptions.rows) do
    row.checked=false; row.scripts.OnClick(row)
    assert(RF.SettingsDB().emotes[key]==false)
end
local before=#sounds
for _,f in ipairs(frames) do
    if f.kind=='Button' and f.scripts.OnEnter then f.scripts.OnClick(f) end
end
assert(#sounds==before+39 and #sent==0)
RoarForeverDB=true
assert(RF.AddonEnabled() and RF.EmoteEnabled('joke'))
''')

# Laugh family: giggle, chuckle, cackle, guffaw, rofl, and gloat play the
# speaker's laugh file for everyone, the speaker and their group included.
lua,ns=boot()
lua.execute('''
local laugh=540268 -- GnomeFemale laugh
assert(DetectEmote('You giggle.','CHAT_MSG_TEXT_EMOTE','Tester')=='giggle')
assert(DetectEmote('Other rolls on the floor laughing at you.','CHAT_MSG_TEXT_EMOTE','Other')=='rofl')
assert(DetectEmote('Other pokes his belly and giggles.','CHAT_MSG_TEXT_EMOTE','Other')==nil)
assert(DetectEmote('Other snickers softly.','CHAT_MSG_TEXT_EMOTE','Other')==nil)
local lines={
    giggle='giggles.', chuckle='lets out a hearty chuckle.',
    cackle='cackles maniacally at the situation.', guffaw='lets out a boisterous guffaw!',
    rofl='rolls on the floor laughing.', gloat="gloats over everyone's misfortune.",
}
grouped=true; units.party1={name='Friend',realm='Home',guid='Player-friend'}
units.mouseover={name='Stranger',realm='Away',guid='Player-stranger'}
for emote,line in pairs(lines) do
    assert(RF.EmoteEnabled(emote))
    local before=#sounds
    now=now+1; event('CHAT_MSG_TEXT_EMOTE','Tester '..line,'Tester','Player-self')
    now=now+1; event('CHAT_MSG_TEXT_EMOTE','Friend '..line,'Friend','Player-friend')
    now=now+1; event('CHAT_MSG_TEXT_EMOTE','Stranger '..line,'Stranger','Player-stranger')
    assert(#sounds==before+3, emote)
    for i=before+1,#sounds do assert(sounds[i]==laugh, emote) end
    RF.SettingsDB().emotes[emote]=false
    now=now+1; event('CHAT_MSG_TEXT_EMOTE','Stranger '..line,'Stranger','Player-stranger')
    assert(#sounds==before+3, emote)
    RF.SettingsDB().emotes[emote]=true
end
-- The client still voices a group laugh, so /laugh keeps the native rule.
local before=#sounds
now=now+1; event('CHAT_MSG_TEXT_EMOTE','Friend laughs.','Friend','Player-friend')
assert(#sounds==before)
-- Skyborne giggles play the Skyborne laugh (cackle) files.
guidRace['Player-stranger']='Skyborne'
now=now+1; event('CHAT_MSG_TEXT_EMOTE','Stranger giggles.','Stranger','Player-stranger')
local id=sounds[#sounds]
assert(#sounds==before+1 and (id==8036475 or id==8036477 or id==8036479 or id==8036481))
-- Out of form /giggle is the native token; in bear form it is animal speech.
local doBefore=#doEmoteCalls
SlashCmdList.ROARFOREVERGIGGLE()
assert(#doEmoteCalls==doBefore+1 and doEmoteCalls[#doEmoteCalls]=='GIGGLE')
playerAuras.player={5487}; now=now+1
local sentBefore=#sent
SlashCmdList.ROARFOREVERROFL()
assert(#sent==sentBefore+1 and sent[#sent].text=='rolls on the floor laughing like a bear, but nobody understands a word.')
playerAuras.player=nil
now=now+1; event('CHAT_MSG_EMOTE','Stranger '..sent[#sent].text,'Stranger','Player-stranger')
assert(sounds[#sounds]==8207931)
''')
for locale in ('esES',):
    lua,ns=boot(locale)
    assert lua.globals().DetectEmote('Alice se golpea la barriga y se ríe.','CHAT_MSG_TEXT_EMOTE','Alice') is None

# Targets: every custom line can name the current target, and other users read it.
lua,ns=boot()
lua.execute("""
assert(SLASH_ROARFOREVERROAR2=='/rawr')
local function last() return sent[#sent].text end
local function heard(line, emote)
    assert(DetectEmote(line,'CHAT_MSG_EMOTE','Some One')==emote, line)
    assert(DetectEmote('Some One '..line,'CHAT_MSG_EMOTE','Some One')==emote, line)
end
units.target={name="Kel'Thuzad Frost-Born",guid='Creature-1'}
local forms={[5487]='bearroar',[768]='catroar',[2645]='wolfroar',[1066]='aquaticroar',[24858]='moonkinroar',[783]='travelroar'}
for _,race in ipairs({'Gnome','Skyborne'}) do
    guidRace['Player-self']=race
    for spell,form in pairs(forms) do
        playerAuras.player={spell}
        for key,handler in pairs(SlashCmdList) do
            if key~='ROARFOREVER' and key~='ROARFOREVERTRAIN' then
                now=now+2; local n,d=#sent,#doEmoteCalls; handler('')
                assert(#sent==n+1 and #doEmoteCalls==d, key)
                assert(last():find(units.target.name,1,true), last())
                heard(last(), form)
            end
        end
    end
end
guidRace['Player-self']='Gnome'
playerAuras.player={5487}; now=now+2; units.target.name='Hogger'
SlashCmdList.ROARFOREVERROAR(''); assert(last()=='roars at Hogger like a bear.')
now=now+2; SlashCmdList.ROARFOREVERJOKE('')
assert(last()=='tells Hogger a joke like a bear, but nobody understands a word.')
playerAuras.player=nil; now=now+2
SlashCmdList.ROARFOREVERTRAIN(''); assert(last()=='blows a train whistle at Hogger. Choo choo!'); heard(last(),'train')
for faction,key in pairs({Horde='FTH',Alliance='FTA'}) do
    playerFaction=faction; now=now+2; SlashCmdList['ROARFOREVER'..key]('')
    assert(last()=='cheers for the '..faction..' at Hogger! For the '..faction..'!')
    heard(last(), 'forthe'..faction:lower())
end
-- No target, yourself, a secret name, or an unreadable name: the plain line.
playerAuras.player={5487}
secretValues['Hidden']=true
for _,target in ipairs({false, units.player, {name='Hidden',guid='Creature-2'}, {name='a|b',guid='Creature-3'}}) do
    units.target=target or nil; now=now+2
    SlashCmdList.ROARFOREVERROAR(''); assert(last()=='roars like a bear.')
end
-- Prose is not a target name.
assert(DetectEmote('roars at the moon like a bear.','CHAT_MSG_EMOTE','Other')==nil)
assert(DetectEmote('roars at  like a bear.','CHAT_MSG_EMOTE','Other')==nil)
-- Out of form, a typed name reaches the game.
playerAuras.player=nil
for _,key in ipairs({'ROAR','TRAIN','CHEER'}) do
    SlashCmdList['ROARFOREVER'..key]('Bob'); assert(lastEmoteMsg=='Bob' and doEmoteCalls[#doEmoteCalls]==key)
end
""")

# Animals of the same kind understand each other.
lua,ns=boot()
lua.execute("""
local families={}
function UnitCreatureFamily(u) if u=='target' then return families[1],families[2] end end
local function joke() now=now+2; SlashCmdList.ROARFOREVERJOKE(''); return sent[#sent].text end
local function check(understood, why)
    local line=joke()
    assert((line:find('understands every word',1,true)~=nil)==understood, why..': '..line)
    assert(DetectEmote(line,'CHAT_MSG_EMOTE','Other') and DetectEmote('Other '..line,'CHAT_MSG_EMOTE','Other'), line)
end
units.target={name='Bob Bearson',guid='Player-other'}
-- player form, target form, target race, understood
for _,c in ipairs({{5487,5487,'Gnome',true},{5487,9634,'Skyborne',true},{5487,768,'Gnome',false},{5487,nil,'Gnome',false},
    {768,783,'Gnome',true},{768,783,'Skyborne',false},{783,768,'Gnome',true},{2645,2645,'Orc',true},
    {1066,1066,'Gnome',true},{24858,24858,'Gnome',true},{24858,1066,'Gnome',false}}) do
    playerAuras.player={c[1]}; playerAuras.target={c[2]}; guidRace['Player-other']=c[3]
    check(c[4], c[1]..' to '..tostring(c[2])..' '..c[3])
end
playerAuras.player={5487}; playerAuras.target={9634}
assert(joke()=='tells Bob Bearson a joke like a bear, and Bob Bearson understands every word.')
-- Every voiced emote has an understood line that other users can read.
for key,handler in pairs(SlashCmdList) do
    if key~='ROARFOREVER' and key~='ROARFOREVERTRAIN' and key~='ROARFOREVERROAR' then
        now=now+2; handler('')
        assert(sent[#sent].text:find('and Bob Bearson understands every word.',1,true), key)
        assert(DetectEmote(sent[#sent].text,'CHAT_MSG_EMOTE','Other')=='bearroar', key)
    end
end
-- Two different names are prose, not an addon line.
assert(DetectEmote('tells Bob a joke like a bear, and Rob understands every word.','CHAT_MSG_EMOTE','Other')==nil)
-- Creatures: by localized name, or by family ID when the client gives one.
playerAuras.target=nil; units.target={name='Old Grizzle',guid='Creature-1'}
families={'Bear'}; check(true,'bear family')
families={'Медведь'}; check(true,'Russian bear')
families={'?',4}; check(true,'bear ID')
families={'Wolf'}; check(false,'wolf family')
secretValues['Bear']=true; families={'Bear'}; check(false,'secret family')
UnitCreatureFamily=function() error('restricted') end; check(false,'failing lookup')
families={'Tallstrider'}; UnitCreatureFamily=function() return families[1] end
guidRace['Player-self']='Skyborne'; playerAuras.player={783}; check(true,'strider')
-- The game keeps /follow. The other names speak in form too.
event('PLAYER_ENTERING_WORLD')
assert(hash_SlashCmdList['/FOLLOW']==nil and hash_SlashCmdList['/FOLLOWME']=='ROARFOREVERFOLLOW')
for command,key in pairs({RAWR='ROAR',WOOT='CHEER',SILLY='JOKE',WEEP='CRY',SOB='CRY',CONG='CONGRATULATE'}) do
    assert(hash_SlashCmdList['/'..command]=='ROARFOREVER'..key, command)
end
""")

# A listener in the same kind of form hears the speaker's own voice, and the
# server clock picks the same joke or flirt for every client.
def listen(server_time, form='5487', line='tells a joke like a bear, but nobody understands a word.', race='NightElf', setup='', guid='Player-other'):
    lua,ns=boot()
    lua.execute(f"""
    math.randomseed({listen.seed})
    function GetServerTime() return {server_time} end
    playerAuras.player={{{form}}}; guidRace['{guid}']='{race}'
    {setup}
    event('CHAT_MSG_EMOTE',[[{line}]],'Other','{guid}')
    assert(#sounds==1)
    """)
    listen.seed+=1
    return lua.globals().sounds[1]
listen.seed=1
lua,ns=boot()
lua.execute('voices=upvalue(upvalue(PlayTextFallback,"PlayEmoteByKey"),"voiceSounds")')
def voice(emote,key): return list(lua.globals().voices[emote][key].values())
elf=voice('joke','NightElfFemale')
BEAR,CAT=544959,545949
assert len({listen(1000+i) for i in range(10)})==1 and listen(1000) in elf
assert {listen(1000+10*i) for i in range(len(elf))}==set(elf)
assert listen(1000)!=listen(1010)
flirt='flirts with Bob like a bear, and Bob understands every word.'
assert len({listen(1000+i,line=flirt) for i in range(10)})==1 and listen(1000,line=flirt) in voice('flirt','NightElfFemale')
assert listen(1000,line='cheers at Hogger like a bear, but nobody understands a word.') in voice('cheer','NightElfFemale')
# Everyone else hears the animal, and a roar is always a roar.
assert listen(1000,form='')==BEAR and listen(1000,form='768')==BEAR
assert listen(1000,line='roars like a bear.')==BEAR
assert listen(1000,setup="RF.SettingsDB().emotes.joke=false")==BEAR
assert listen(1000,setup="GetPlayerInfoByGUID=function() end",guid='Player-unknown')==BEAR
assert listen(1000,line='moos like a bear, but nobody understands a word.')==BEAR  # no Night Elf moo
assert listen(1000,form='',line='tells a joke like a cat, but nobody understands a word.')==CAT
assert listen(1000,line='tells a joke like an ursera, but nobody understands a word.',race='Skyborne') in voice('joke','SkyborneFemale')
# An ordinary joke from a nearby player follows the clock too.
def nearby(t):
    lua,ns=boot(); listen.seed+=1
    lua.execute(f"math.randomseed({listen.seed}); function GetServerTime() return {t} end; event('CHAT_MSG_TEXT_EMOTE','Other tells a joke.','Other','Player-other'); assert(#sounds==1)")
    return lua.globals().sounds[1]
assert len({nearby(1000+i) for i in range(10)})==1

# Minimap button: the addon's own button when no LibDBIcon is loaded.
lua,ns=boot()
lua.execute('''
Minimap=CreateFrame('Frame')
cursor={500,470}
function GetCursorPosition() return cursor[1],cursor[2] end
function GetMinimapShape() return 'ROUND' end
event('PLAYER_LOGIN')
local button=RoarForeverMinimapButton
assert(button and button.parent==Minimap)
assert(RF.MinimapButtonShown() and button.shown~=false)
assert(button.point[1]=='CENTER' and button.point[2]==Minimap)
button.scripts.OnClick(button)
assert(RoarForeverOptions:IsShown())
assert(RoarForeverOptions.minimap.checked==true)
button.scripts.OnClick(button)
assert(not RoarForeverOptions:IsShown())
-- Dragging straight up stores 90 degrees and places the button above the map.
button.scripts.OnDragStart(button)
button.scripts.OnUpdate(button,0)
button.scripts.OnDragStop(button)
assert(button.scripts.OnUpdate==nil)
assert(math.abs(RoarForeverDB.minimap.minimapPos-90)<0.001)
assert(math.abs(button.point[4])<0.001 and math.abs(button.point[5]-75)<0.001)
-- The options checkbox and /rf minimap hide and show it, and the choice is saved.
RF.OpenOptions()
RoarForeverOptions.minimap.checked=false; RoarForeverOptions.minimap.scripts.OnClick(RoarForeverOptions.minimap)
assert(RoarForeverDB.minimap.hide==true and button.shown==false)
SlashCmdList.ROARFOREVER('minimap')
assert(RoarForeverDB.minimap.hide==false and button.shown==true)
-- The addon compartment opens the same window.
RF.OpenOptions(); assert(not RoarForeverOptions:IsShown())
RoarForever_OnAddonCompartmentClick(); assert(RoarForeverOptions:IsShown())
-- A second login event does not build a second button.
local frameCount=#frames; event('PLAYER_LOGIN'); assert(#frames==frameCount)
''')

# A saved hidden button stays hidden after login.
lua,ns=boot(saved="RoarForeverDB={minimap={hide=true,minimapPos=45}}")
lua.execute('''
Minimap=CreateFrame('Frame'); function GetMinimapShape() return 'SQUARE' end
event('PLAYER_LOGIN')
assert(RoarForeverMinimapButton.shown==false and not RF.MinimapButtonShown())
-- On a square map the 45 degree button sits in the corner.
local p=RoarForeverMinimapButton.point
assert(math.abs(p[4]-75)<0.001 and math.abs(p[5]-75)<0.001)
''')

# When another addon has loaded LibDBIcon, register through it instead.
lua,ns=boot()
lua.execute('''
Minimap=CreateFrame('Frame')
local objects={}; iconCalls={}
local ldb={
    NewDataObject=function(self,name,obj) objects[name]=obj; return obj end,
    GetDataObjectByName=function(self,name) return objects[name] end,
}
local dbicon={
    Register=function(self,name,obj,db) iconCalls[#iconCalls+1]={'Register',name,obj,db} end,
    Show=function(self,name) iconCalls[#iconCalls+1]={'Show',name} end,
    Hide=function(self,name) iconCalls[#iconCalls+1]={'Hide',name} end,
}
local libs={['LibDataBroker-1.1']=ldb,['LibDBIcon-1.0']=dbicon}
LibStub=setmetatable({}, {__call=function(_,name) return libs[name] end})
event('PLAYER_LOGIN')
assert(RoarForeverMinimapButton==nil)
assert(#iconCalls==1 and iconCalls[1][1]=='Register' and iconCalls[1][2]=='RoarForever')
assert(iconCalls[1][4]==RoarForeverDB.minimap)
local launcher=iconCalls[1][3]
assert(launcher.type=='launcher' and launcher.icon=='Interface\\\\AddOns\\\\RoarForever\\\\Media\\\\RoarForever')
launcher.OnClick(); assert(RoarForeverOptions:IsShown())
RF.SetMinimapButtonShown(false)
assert(iconCalls[2][1]=='Hide' and RoarForeverDB.minimap.hide==true)
''')
print(f'PASS: {count} translated templates; 7 locales; UI/settings/previews; native group exclusions; group roar and faction cries; protected faction-slash isolation; battleground hard-disable; legacy packet timing/echo immunity; speaker exclusivity; bounded/idle cache cleanup; secret identity guards; detection regressions; laugh family for everyone; targeted lines and aliases; animals of one kind; understood voices and shared jokes; minimap button, LibDBIcon and compartment.')
