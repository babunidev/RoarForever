local _, RF = ...
local frame = CreateFrame("Frame")

local EMOTE_COOLDOWN = 0.07

-- Dungeons ("party"), battlegrounds ("pvp"), and arenas ("arena") restrict
-- addon-driven emotes. The addon stays quiet there. The game's own emotes
-- keep working because the slash commands are given back to the client.
local SUPPRESSED_INSTANCE = {
    party = true,
    pvp = true,
    arena = true,
}

local function IsAddonSuppressed()
    if not IsInInstance then
        return false
    end
    local ok, inInstance, instanceType = pcall(IsInInstance)
    return ok and inInstance and SUPPRESSED_INSTANCE[instanceType] == true
end

-- Bounded session state; no network-event history is retained.
local MAX_SPEAKERS = 128
local SPEAKER_TTL = 60
local speakerStates = {}
local speakerCount = 0

local function RemoveSpeaker(key)
    local state = speakerStates[key]
    if state and state.handle and StopSound then StopSound(state.handle) end
    if state then speakerStates[key] = nil; speakerCount = speakerCount - 1 end
end

local function PruneSpeakers()
    local now = GetTime()
    for key, state in pairs(speakerStates) do
        if now - state.seen >= SPEAKER_TTL then RemoveSpeaker(key) end
    end
end

local function SpeakerState(key)
    local state = speakerStates[key]
    if not state then
        PruneSpeakers()
        if speakerCount >= MAX_SPEAKERS then
            local oldestKey, oldestTime
            for candidate, entry in pairs(speakerStates) do
                if not oldestTime or entry.seen < oldestTime then
                    oldestKey, oldestTime = candidate, entry.seen
                end
            end
            RemoveSpeaker(oldestKey)
        end
        state = { lastEmotes = {} }
        speakerStates[key] = state
        speakerCount = speakerCount + 1
    end
    state.seen = GetTime()
    return state
end

-- Reclaim idle speakers even when no more emotes arrive. Each voice is allowed
-- at least a minute of inactivity before its handle is stopped and discarded.
local cleanupElapsed = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    cleanupElapsed = cleanupElapsed + elapsed
    if cleanupElapsed >= 5 then cleanupElapsed = 0; PruneSpeakers() end
end)

-- Blizzard FileDataIDs for player-character voice emotes.
-- Classic names come from the wowdev community listfile. Joke variants, and
-- every Skyborne ID, are the files in that emote's sound kit on Forever
-- build 1.60.1.70009. Skyborne files are not named in the listfile yet.
-- /retreat uses the flee voice. /yes is the nod emote; its files are the Yes lines.
-- Each value is an array so additional voice variants can be added without
-- changing the playback code.
local voiceSounds = {
    roar = {
        DwarfFemale = { 539992 },
        DwarfMale = { 540087 },
        GnomeFemale = { 540457 },
        GnomeMale = { 540497 },
        HumanFemale = { 540615 },
        HumanMale = { 540697 },
        NightElfFemale = { 541072 },
        NightElfMale = { 541132 },
        OrcFemale = { 541347 },
        OrcMale = { 541398 },
        TaurenFemale = { 543016 },
        TaurenMale = { 543062 },
        TrollFemale = { 543226 },
        TrollMale = { 543311 },
        UndeadFemale = { 542680 },
        UndeadMale = { 542740 },
        -- Skyborne roar kit from EmotesTextSound on Forever build 1.60.1.70009.
        -- High Order and Windshaper share this voice set.
        SkyborneFemale = { 8036579, 8036581, 8036583 },
        SkyborneMale = { 8062196, 8062198, 8062200 },
    },
    cheer = {
        DwarfFemale = { 540014 },
        DwarfMale = { 540024 },
        GnomeFemale = { 540434 },
        GnomeMale = { 540493 },
        HumanFemale = { 540628 },
        HumanMale = { 540694 },
        NightElfFemale = { 541043 },
        NightElfMale = { 541138 },
        OrcFemale = { 541328 },
        OrcMale = { 541435 },
        TaurenFemale = { 542976 },
        TaurenMale = { 543078 },
        TrollFemale = { 543253 },
        TrollMale = { 543331 },
        UndeadFemale = { 542697 },
        UndeadMale = { 542783 },
        SkyborneFemale = { 7744884, 7961127 },
        SkyborneMale = { 7744477, 7744478 },
    },
    laugh = {
        DwarfFemale = { 539798 },
        DwarfMale = { 539883 },
        GnomeFemale = { 540268 },
        GnomeMale = { 540267 },
        HumanFemale = { 540540 },
        HumanMale = { 540739 },
        NightElfFemale = { 540877 },
        NightElfMale = { 540945 },
        OrcFemale = { 541153 },
        OrcMale = { 541230 },
        TaurenFemale = { 542806 },
        TaurenMale = { 542898 },
        TrollFemale = { 543091 },
        TrollMale = { 543094 },
        UndeadFemale = { 542518 },
        UndeadMale = { 542595 },
        SkyborneFemale = { 8036475, 8036477, 8036479, 8036481 },
        SkyborneMale = { 8062277, 8062279, 8062282 },
    },
    joke = {
        -- /silly and /joke use the race/sex Pissed sound kit.
        -- CHAT_MSG_TEXT_EMOTE does not say which line the sender's client picked,
        -- so playback chooses one at random from that race and sex's verified kit.
        DwarfFemale = { 539989, 540017, 539993, 539999, 539970, 539968 },
        DwarfMale = { 540055, 540067, 540032, 540030, 540050, 540049, 540084 },
        GnomeFemale = { 540424, 540423, 540426, 540443 },
        GnomeMale = { 540517, 540468, 540467, 540464, 540495, 540492 },
        HumanFemale = { 540641, 540633, 540617, 540634, 540622, 540643, 540639 },
        HumanMale = { 540663, 540716, 540699, 540679, 540680, 540710 },
        NightElfFemale = { 541035, 541038, 541067, 541028, 541077 },
        NightElfMale = { 541122, 541125, 541084, 541133, 541134, 541082, 541098, 541120 },
        OrcFemale = { 541349, 541357, 541371, 541351, 541327, 541356 },
        OrcMale = { 541433, 541432, 541403, 541397, 541422, 541409 },
        TaurenFemale = { 542968, 542994, 542996, 542989 },
        TaurenMale = { 543055, 543082, 543058, 543065, 543026 },
        TrollFemale = { 543241, 543247, 543228, 543245, 543257 },
        TrollMale = { 543315, 543285, 543323, 543337, 543329, 543327 },
        UndeadFemale = { 542727, 542705, 542700, 542693, 542713, 542690, 542732, 542688 },
        UndeadMale = { 542753, 542788, 542773, 542766, 542757 },
        SkyborneFemale = { 7744915, 7744916, 7744917 },
        SkyborneMale = { 7744509, 7930423, 7930426 },
    },
    moo = {
        -- /moo has dedicated player voice files only for Tauren.
        TaurenFemale = { 542820 },
        TaurenMale = { 542894 },
    },
    flee = {
        DwarfFemale = { 540000, 540009 },
        DwarfMale = { 540037, 540079, 540081 },
        GnomeFemale = { 540453, 540441, 540458 },
        GnomeMale = { 540479, 540480, 540465 },
        HumanFemale = { 540616, 540646 },
        HumanMale = { 540692, 540678 },
        NightElfFemale = { 541048, 541063 },
        NightElfMale = { 541106, 541114 },
        OrcFemale = { 541366, 541360 },
        OrcMale = { 541392, 541419 },
        TaurenFemale = { 543011, 542984 },
        TaurenMale = { 543041, 543056 },
        TrollFemale = { 543246, 543260 },
        TrollMale = { 543335, 543320 },
        UndeadFemale = { 542689, 542707 },
        UndeadMale = { 542767, 542785 },
        SkyborneFemale = { 7744885, 7744886, 7744887 },
        SkyborneMale = { 7744481, 7744480, 7744479 },
    },
    welcome = {
        DwarfFemale = { 540016, 539987, 539967 },
        DwarfMale = { 540026, 540038, 540078 },
        GnomeFemale = { 540417, 540448, 540411 },
        GnomeMale = { 540462, 540488, 540499 },
        HumanFemale = { 540651, 540656, 540620 },
        HumanMale = { 540677, 540666, 540669 },
        NightElfFemale = { 541050, 541076, 541064 },
        NightElfMale = { 541102, 541095, 541108 },
        OrcFemale = { 541353, 541359, 541324 },
        OrcMale = { 541405, 541436, 541385 },
        TaurenFemale = { 543018, 542999, 543017 },
        TaurenMale = { 543081, 543079, 543066 },
        TrollFemale = { 543238, 543275, 543276 },
        TrollMale = { 543333, 543294, 543308 },
        UndeadFemale = { 542701, 542709, 542696 },
        UndeadMale = { 542770, 542758 },
        SkyborneFemale = { 7744924, 7744926 },
        SkyborneMale = { 7930417, 7930420 },
    },
    yes = {
        DwarfFemale = { 540002, 540011, 539982 },
        DwarfMale = { 540047, 540062, 540022, 540044 },
        GnomeFemale = { 540418, 540422, 540446 },
        GnomeMale = { 540471, 540477, 540483 },
        HumanFemale = { 540624, 540605, 540632 },
        HumanMale = { 540702, 540709, 540667 },
        NightElfFemale = { 541071, 541058, 541046 },
        NightElfMale = { 541099, 541130, 541137 },
        OrcFemale = { 541331, 541365, 541319, 541338 },
        OrcMale = { 541424, 541399, 541379, 541377 },
        TaurenFemale = { 543022, 542983, 543021 },
        TaurenMale = { 543046, 543030, 543036 },
        TrollFemale = { 543267, 543268, 543249 },
        TrollMale = { 543313, 543306, 543328, 543312 },
        UndeadFemale = { 542729, 542703, 542718 },
        UndeadMale = { 542750, 542741, 542789 },
        SkyborneFemale = { 7744909, 7744910, 7744911 },
        SkyborneMale = { 7744503, 7744504, 7744505 },
    },
    no = {
        DwarfFemale = { 540003, 540012, 539996 },
        DwarfMale = { 540054, 540056, 540040, 540074 },
        GnomeFemale = { 540440, 540429, 540433 },
        GnomeMale = { 540496, 540514, 540506 },
        HumanFemale = { 540614, 540658, 540607 },
        HumanMale = { 540673, 540683, 540700, 540698 },
        NightElfFemale = { 541068, 541039, 541074 },
        NightElfMale = { 541128, 541094, 541083 },
        OrcFemale = { 541340, 541326, 541343 },
        OrcMale = { 541428, 541390, 541416 },
        TaurenFemale = { 542980, 543005, 542979 },
        TaurenMale = { 543042, 543080, 543059 },
        TrollFemale = { 543252, 543240, 543239 },
        TrollMale = { 543324, 543296, 543286, 543295 },
        UndeadFemale = { 542681, 542675, 542723 },
        UndeadMale = { 542749, 542743, 542780 },
        SkyborneFemale = { 7744906, 7744907, 7744908 },
        SkyborneMale = { 7744500, 7744501, 7744502 },
    },
    healme = {
        DwarfFemale = { 540006, 540018, 539974 },
        DwarfMale = { 540069, 540089, 540080 },
        GnomeFemale = { 540439, 540431 },
        GnomeMale = { 540478, 540504 },
        HumanFemale = { 540642, 540647 },
        HumanMale = { 540668, 540706 },
        NightElfFemale = { 541078, 541034 },
        NightElfMale = { 541131, 541111 },
        OrcFemale = { 541345, 541336 },
        OrcMale = { 541427, 541434 },
        TaurenFemale = { 542992, 543020 },
        TaurenMale = { 543075, 543028 },
        TrollFemale = { 543231, 543262, 543265 },
        TrollMale = { 543314, 543338, 543304 },
        UndeadFemale = { 542692, 542728 },
        UndeadMale = { 542765, 542748 },
        SkyborneFemale = { 7744897, 7744898 },
        SkyborneMale = { 7744492, 7744491 },
    },
    rasp = {
        DwarfFemale = { 539995 },
        DwarfMale = { 540083 },
        -- The gnome female kit uses the same raspberry file as dwarf male.
        GnomeFemale = { 540083 },
        GnomeMale = { 540494 },
        HumanFemale = { 540626 },
        HumanMale = { 540695 },
        NightElfFemale = { 541024 },
        NightElfMale = { 541124 },
        OrcFemale = { 541321 },
        OrcMale = { 541414 },
        TaurenFemale = { 542977 },
        TaurenMale = { 543044 },
        TrollFemale = { 543251 },
        TrollMale = { 543317 },
        UndeadFemale = { 542698 },
        UndeadMale = { 542746 },
        SkyborneFemale = { 7744914 },
        SkyborneMale = { 7744508 },
    },
    flirt = {
        DwarfFemale = { 539964, 540010, 539998, 539969, 540001 },
        DwarfMale = { 540052, 540029, 540051, 540045, 540025, 540086 },
        GnomeFemale = { 540444, 540427, 540454, 540409, 540406 },
        GnomeMale = { 540484, 540470, 540508, 540503 },
        HumanFemale = { 540612, 540625, 540648 },
        HumanMale = { 540708, 540715, 540691, 540689, 540684, 540690 },
        NightElfFemale = { 541056, 541044, 541059, 541060 },
        NightElfMale = { 541091, 541129, 541118, 541105, 541110 },
        OrcFemale = { 541363, 541368, 541346, 541350, 541344, 541341 },
        OrcMale = { 541426, 541413, 541394, 541420, 541421, 541431 },
        TaurenFemale = { 543010, 543004, 543019, 542975, 543007 },
        TaurenMale = { 543031, 543077, 543052, 543064, 543033, 543037 },
        TrollFemale = { 543272, 543278, 543269, 543232, 543274 },
        TrollMale = { 543340, 543334, 543301, 543283 },
        UndeadFemale = { 542682, 542720, 542711, 542734, 542704, 542706 },
        UndeadMale = { 542759, 542754, 542742, 542760, 542786, 542777 },
        SkyborneFemale = { 7744888, 7744889, 7744890 },
        SkyborneMale = { 7744483, 7744484, 7744482 },
    },
    oom = {
        DwarfFemale = { 539983, 539980 },
        DwarfMale = { 540027, 540066 },
        GnomeFemale = { 540442, 540455 },
        GnomeMale = { 540498, 540518 },
        HumanFemale = { 540645, 540644 },
        HumanMale = { 540675, 540704 },
        NightElfFemale = { 541036, 541040 },
        NightElfMale = { 541117, 541104 },
        OrcFemale = { 541372, 541373 },
        OrcMale = { 541429, 541386 },
        TaurenFemale = { 543006, 543001 },
        TaurenMale = { 543049, 543053 },
        TrollFemale = { 543242, 543234 },
        TrollMale = { 543302, 543287 },
        UndeadFemale = { 542687, 542686 },
        UndeadMale = { 542772, 542778 },
        SkyborneFemale = { 7744968, 7744969, 7744970 },
        SkyborneMale = { 7744556, 7744557, 7744558 },
    },
    sigh = {
        DwarfFemale = { 539794 },
        DwarfMale = { 539873 },
        GnomeFemale = { 540266 },
        GnomeMale = { 540277 },
        HumanFemale = { 540524 },
        HumanMale = { 540729 },
        NightElfFemale = { 540865 },
        NightElfMale = { 540952 },
        OrcFemale = { 541151 },
        OrcMale = { 541236 },
        TaurenFemale = { 542813 },
        TaurenMale = { 542900 },
        TrollFemale = { 543089 },
        TrollMale = { 543088 },
        UndeadFemale = { 542524 },
        UndeadMale = { 542610 },
        SkyborneFemale = { 8036503, 8036505, 8036507, 8036509 },
        SkyborneMale = { 8062308, 8062305 },
    },
    charge = {
        DwarfFemale = { 540007, 539986 },
        DwarfMale = { 540085, 540088 },
        GnomeFemale = { 540425, 540452 },
        GnomeMale = { 540491, 540509, 540515 },
        HumanFemale = { 540623, 540618 },
        HumanMale = { 540696, 540717 },
        NightElfFemale = { 541023, 541026, 541025 },
        NightElfMale = { 541081, 541092 },
        OrcFemale = { 541367, 541342, 541354 },
        OrcMale = { 541389, 541391, 541400 },
        TaurenFemale = { 543008, 543002 },
        TaurenMale = { 543040, 543071, 543057 },
        TrollFemale = { 543254, 543266 },
        TrollMale = { 543284, 543293 },
        UndeadFemale = { 542712, 542725 },
        UndeadMale = { 542762, 542738 },
        SkyborneFemale = { 7744882, 7744883 },
        SkyborneMale = { 7744476, 7744475 },
    },
    cry = {
        DwarfFemale = { 539792 },
        DwarfMale = { 539875 },
        GnomeFemale = { 540273 },
        GnomeMale = { 540264 },
        HumanFemale = { 540533 },
        HumanMale = { 540736 },
        NightElfFemale = { 540873 },
        NightElfMale = { 540957 },
        OrcFemale = { 541149 },
        OrcMale = { 541240 },
        TaurenFemale = { 542815 },
        TaurenMale = { 542887 },
        TrollFemale = { 543084 },
        TrollMale = { 543090 },
        UndeadFemale = { 542519 },
        UndeadMale = { 542601 },
        SkyborneFemale = { 8036417, 8036419 },
        SkyborneMale = { 8062218, 8062220, 8062222 },
    },
    congrats = {
        DwarfFemale = { 539981, 539994, 539965, 540008 },
        DwarfMale = { 540065, 540058, 540039, 540042, 540063 },
        GnomeFemale = { 540432, 540449, 540420, 540415 },
        GnomeMale = { 540476, 540501, 540512 },
        HumanFemale = { 540654, 540640, 540655 },
        HumanMale = { 540703, 540676, 540712 },
        NightElfFemale = { 541045, 541031, 541033 },
        NightElfMale = { 541085, 541103, 541136 },
        OrcFemale = { 541317, 541358, 541332 },
        OrcMale = { 541396, 541401, 541423 },
        TaurenFemale = { 542997, 542981, 542995 },
        TaurenMale = { 543038, 543070, 543027 },
        TrollFemale = { 543273, 543233, 543243 },
        TrollMale = { 543307, 543291, 543336 },
        UndeadFemale = { 542684, 542694, 542724, 542726 },
        UndeadMale = { 542747, 542775, 542735 },
        SkyborneFemale = { 7997839, 7997842 },
        SkyborneMale = { 7997833, 7997836 },
    },
    followme = {
        DwarfFemale = { 540004, 539997 },
        DwarfMale = { 540057, 540053, 540043 },
        GnomeFemale = { 540419 },
        GnomeMale = { 540474, 540486 },
        HumanFemale = { 540631, 540653 },
        HumanMale = { 540711, 540705 },
        NightElfFemale = { 541066, 541057 },
        NightElfMale = { 541086, 541107 },
        OrcFemale = { 541337, 541362 },
        OrcMale = { 541410, 541387 },
        TaurenFemale = { 542972, 542986 },
        TaurenMale = { 543048, 543050 },
        TrollFemale = { 543258, 543264 },
        TrollMale = { 543288, 543339 },
        UndeadFemale = { 542695, 542714 },
        UndeadMale = { 542744, 542771 },
        SkyborneFemale = { 7744891, 7744892, 7744893 },
        SkyborneMale = { 7744487, 7744486, 7744485 },
    },
    train = {
        DwarfFemale = { 539802 },
        DwarfMale = { 539881 },
        GnomeFemale = { 540271 },
        GnomeMale = { 540275 },
        HumanFemale = { 540535 },
        HumanMale = { 540734 },
        NightElfFemale = { 540870 },
        NightElfMale = { 540947 },
        OrcFemale = { 541157 },
        OrcMale = { 541239 },
        TaurenFemale = { 542818 },
        TaurenMale = { 542896 },
        TrollFemale = { 543085 },
        TrollMale = { 543093 },
        UndeadFemale = { 542526 },
        UndeadMale = { 542600 },
        SkyborneFemale = { 7744921 },
        SkyborneMale = { 7744513 },
    },
    -- Faction-cry voices exist in the Forever CASC but are not wired through
    -- EmotesText / EmotesTextSound on build 1.60. FileDataIDs verified via
    -- wago.tools CASC for 1.60.1.70338. No Skyborne faction-cry lines found yet.
    forthehorde = {
        OrcFemale = { 1387393 },
        OrcMale = { 1387394 },
        TaurenFemale = { 1387399 },
        TaurenMale = { 1502107 },
        TrollFemale = { 1502159 },
        TrollMale = { 1512807 },
        UndeadFemale = { 1387400 },
        UndeadMale = { 1387401 },
    },
    forthealliance = {
        HumanFemale = { 1502108 },
        HumanMale = { 1502109 },
        DwarfFemale = { 1512964 },
        DwarfMale = { 1512853 },
        GnomeFemale = { 1387389 },
        GnomeMale = { 1512970 },
        NightElfFemale = { 1387392 },
        -- Listed under pcdhnightelfmale in the community listfile, but this is
        -- the non-DH Night Elf male "For the Alliance!" line and is present in Forever.
        NightElfMale = { 1512798 },
    },
}

voiceSounds.retreat = voiceSounds.flee
voiceSounds.congratulate = voiceSounds.congrats

-- Giggle, chuckle, cackle, guffaw, rofl, and gloat have no recordings of
-- their own for these races. On retail every race plays its laugh for all
-- six (EmotesTextSound). Forever 1.60.1.71139 gives them that laugh kit only
-- for Skyborne, so the other races were silent. They reuse the laugh files.
local LAUGH_FAMILY = { "giggle", "chuckle", "cackle", "guffaw", "rofl", "gloat" }
for _, emoteName in ipairs(LAUGH_FAMILY) do
    voiceSounds[emoteName] = voiceSounds.laugh
end

-- Every race uses the same four whistle effects.
local whistleSounds = { 2445845, 2445847, 2445848, 2445849 }
voiceSounds.whistle = {}
for _, race in ipairs({ "Dwarf", "Gnome", "Human", "NightElf", "Orc", "Tauren", "Troll", "Undead", "Skyborne" }) do
    voiceSounds.whistle[race .. "Female"] = whistleSounds
    voiceSounds.whistle[race .. "Male"] = whistleSounds
end

-- Hello and bye kits from EmotesTextSound on Forever build 1.60.1.70888.
-- Sex 0 in that table is male and sex 1 is female, confirmed against the
-- Skyborne roar kits already mapped above.
voiceSounds.hello = {
    DwarfFemale = { 539988, 540021, 540020 },
    DwarfMale = { 540077, 540082, 540072, 540073 },
    GnomeFemale = { 540421, 540428, 540436 },
    GnomeMale = { 540490, 540505, 540469, 540485 },
    HumanFemale = { 540629, 540608, 540657 },
    HumanMale = { 540674, 540664, 540681, 540665 },
    NightElfFemale = { 541030, 541032, 541041, 541070 },
    NightElfMale = { 541089, 541097, 541090 },
    OrcFemale = { 541370, 541375, 541329 },
    OrcMale = { 541408, 541425, 541418 },
    TaurenFemale = { 542982, 542978, 542998 },
    TaurenMale = { 543074, 543035, 543029 },
    TrollFemale = { 543263, 543235, 543227 },
    TrollMale = { 543332, 543282, 543309 },
    UndeadFemale = { 542699, 542678, 542722 },
    UndeadMale = { 542761, 542764, 542752 },
    SkyborneFemale = { 7744899, 7744900, 7744901, 7744902 },
    SkyborneMale = { 7744496, 7744495, 7744494, 7744493 },
}
voiceSounds.bye = {
    DwarfFemale = { 539975, 539966, 539984 },
    DwarfMale = { 540033, 540090, 540071 },
    GnomeFemale = { 540460, 540416, 540414, 540407 },
    GnomeMale = { 540510, 540482, 540516, 540511 },
    HumanFemale = { 540606, 540611, 540636 },
    HumanMale = { 540685, 540721, 540720 },
    NightElfFemale = { 541073, 541062, 541052 },
    NightElfMale = { 541127, 541100, 541113 },
    OrcFemale = { 541325, 541374, 541333 },
    OrcMale = { 541376, 541393, 541406 },
    TaurenFemale = { 543009, 543015, 542970 },
    TaurenMale = { 543068, 543061, 543034 },
    TrollFemale = { 543229, 543279, 543270 },
    TrollMale = { 543305, 543289, 543322 },
    UndeadFemale = { 542710, 542730, 542685 },
    UndeadMale = { 542768, 542769, 542736 },
    SkyborneFemale = { 7744894, 7744895, 7744896 },
    SkyborneMale = { 7744490, 7744489, 7744488 },
}

-- One creature sound for every race, so previews and /rf test can play it.
-- Bear aggro 544959, cat aggro 545949, and wolf aggro 564222 are in the
-- Forever 1.60.1.70888 sound kits. There is no separate spirit-wolf howl.
-- Aquatic form is the sea lion. Its restored sound is the classic murloc
-- aggro this client actually references (556000). The newer murloc aggro
-- files are not in its sound kits.
-- Travel form is the cheetah. There is no separate lion aggro; the lion
-- model uses the tiger aggro (562387), which is in the Forever sound kits.
-- Moonkin uses the Darkshore owlkin aggro (549235), the cry those
-- moonkins play when they attack. The small owl hoot is a different creature.
-- Skyborne bear, cat, and travel use the form models
-- druidbearskyborne_c60, druidcatskyborne_c60, and druidtravelskyborne_c60
-- (CreatureSoundData 10728, 10729, and 10727 on Forever 1.60.1.71037).
-- The travel-form model itself uses an eagle cry. The galestrider mounts
-- on Zephras (craneskybornemount_c60, CreatureSoundData 10699) use the
-- tallstrider aggro, so Skyborne travel plays that strider cry. The ursera and prideclaw models
-- have no aggro of their own: the ursera aggro slot is still the shared bear,
-- and the prideclaw aggro slot is empty. Their own voices are the attack
-- files on those models.
local formRoarFile = {
    bearroar = 544959,
    catroar = 545949,
    wolfroar = 564222,
    aquaticroar = 556000,
    moonkinroar = 549235,
    travelroar = 562387,
}
local formRoarRaceFile = {
    bearroar = { Skyborne = 8207931 },
    catroar = { Skyborne = 8207961 },
    travelroar = { Skyborne = 561390 },
}
local FORM_RACES = { "Dwarf", "Gnome", "Human", "NightElf", "Orc", "Tauren", "Troll", "Undead", "Skyborne" }
for formName, fileDataID in pairs(formRoarFile) do
    voiceSounds[formName] = {}
    local overrides = formRoarRaceFile[formName]
    for _, race in ipairs(FORM_RACES) do
        local id = (overrides and overrides[race]) or fileDataID
        voiceSounds[formName][race .. "Female"] = { id }
        voiceSounds[formName][race .. "Male"] = { id }
    end
end

local function RaceFromVoiceKey(voiceKey)
    if type(voiceKey) ~= "string" then
        return nil
    end
    return (voiceKey:match("^(.-)Male$") or voiceKey:match("^(.-)Female$"))
end

local function FormFileFor(emoteName, voiceKey)
    local sounds = voiceSounds[emoteName]
    sounds = sounds and voiceKey and sounds[voiceKey]
    if sounds and sounds[1] then
        return sounds[1]
    end
    return formRoarFile[emoteName]
end

local function IsSecretValue(value)
    return issecretvalue and issecretvalue(value) or false
end

local function PlainString(value)
    if IsSecretValue(value) or type(value) ~= "string" then
        return nil
    end
    return value
end

local function SafeGUID(value)
    value = PlainString(value)
    if not value or value == "" then
        return nil
    end
    return value
end

local function SafeUnitGUID(unit)
    if not UnitGUID then
        return nil
    end
    return SafeGUID(UnitGUID(unit))
end

local function SafeUnitName(unit)
    local name, realm

    if UnitFullName then
        name, realm = UnitFullName(unit)
        if IsSecretValue(name) or IsSecretValue(realm) then
            return nil, nil
        end
    end

    if name == nil and UnitName then
        name, realm = UnitName(unit)
        if IsSecretValue(name) or IsSecretValue(realm) then
            return nil, nil
        end
    end

    name = PlainString(name)
    if not name then
        return nil, nil
    end

    if realm ~= nil then
        realm = PlainString(realm)
        if not realm then
            return nil, nil
        end
    end

    return name, realm
end

local function NormalizeName(name)
    name = PlainString(name)
    if not name or name == "" then
        return nil
    end

    local dashPos = string.find(name, "-", 1, true)
    if dashPos then
        return string.sub(name, 1, dashPos - 1)
    end

    return name
end

local function NormalizeRace(raceFile)
    if raceFile == "Scourge" then
        return "Undead"
    end

    return raceFile
end

local function BuildVoiceKey(raceFile, sex)
    if IsSecretValue(raceFile) or IsSecretValue(sex) then
        return nil
    end

    raceFile = PlainString(raceFile)
    if not raceFile or type(sex) ~= "number" then
        return nil
    end

    raceFile = NormalizeRace(raceFile)

    if sex == 2 then
        return raceFile .. "Male"
    elseif sex == 3 then
        return raceFile .. "Female"
    end

    return nil
end

local function GetVoiceKeyForUnit(unit)
    if not UnitExists(unit) then
        return nil
    end

    local _, raceFile = UnitRace(unit)
    local sex = UnitSex(unit)
    return BuildVoiceKey(raceFile, sex)
end

local function GetVoiceKeyForGUID(guid)
    guid = SafeGUID(guid)
    if not guid or not GetPlayerInfoByGUID then
        return nil
    end

    local ok, _, _, _, raceFile, sex = pcall(GetPlayerInfoByGUID, guid)
    if not ok then
        return nil
    end

    return BuildVoiceKey(raceFile, sex)
end

local previewSoundHandle
local debugPlaybackEnabled = false

local function SpeakerKey(sender, guid)
    return SafeGUID(guid) or PlainString(sender) or "unknown"
end

local function LocalSpeakerKey()
    local guid = SafeUnitGUID("player")
    local name = SafeUnitName("player")
    return SpeakerKey(name, guid)
end

local function StopSpeakerSound(speakerKey)
    if not speakerKey then
        return
    end
    local state = speakerStates[speakerKey]
    local handle = state and state.handle
    if handle and StopSound then
        StopSound(handle)
    end
    if state then state.handle = nil end
end

local function PlaySoundFileForSpeaker(speakerKey, fileDataID, source)
    if IsAddonSuppressed() then
        return false
    end
    StopSpeakerSound(speakerKey)
    local willPlay, handle = PlaySoundFile(fileDataID, "Dialog")
    if willPlay then
        SpeakerState(speakerKey).handle = handle
    end
    if debugPlaybackEnabled then
        print(string.format(
            "RoarForever PLAY source=%s speaker=%s file=%s handle=%s played=%s",
            tostring(source or "?"),
            tostring(speakerKey),
            tostring(fileDataID),
            tostring(handle),
            tostring(willPlay and true or false)
        ))
    end
    return willPlay and true or false, handle
end

-- Jokes and flirts heard from chat follow the server clock, so everyone who
-- plays the same speaker's line hears the same recording. A step is long
-- enough to absorb chat delay and small clock differences between clients.
-- Each step moves to the next recording; the GUID gives speakers their own start.
local SHARED_PICK_SECONDS = 10
local sharedPick = { joke = true, flirt = true }

local function PickSound(emoteName, sounds, guid)
    local serverTime = guid and sharedPick[emoteName] and GetServerTime and GetServerTime()
    if not serverTime or IsSecretValue(serverTime) then
        return sounds[math.random(#sounds)]
    end
    local offset = 0
    for index = 1, #guid do
        offset = (offset * 31 + guid:byte(index)) % 65521
    end
    return sounds[(math.floor(serverTime / SHARED_PICK_SECONDS) + offset) % #sounds + 1]
end

-- guid is passed only for sounds triggered by received chat.
local function PlayEmoteByKey(emoteName, voiceKey, speakerKey, source, guid)
    local emoteMap = voiceSounds[emoteName]
    local sounds = emoteMap and emoteMap[voiceKey]
    if not sounds or #sounds == 0 then
        return false
    end

    local fileDataID = PickSound(emoteName, sounds, guid)
    local willPlay = PlaySoundFileForSpeaker(speakerKey or "unknown", fileDataID, source)
    return willPlay, fileDataID
end

-- Normalize chat formatting without lowercasing UTF-8 names or translated text.
local function NormalizeText(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        :gsub("|H.-|h(.-)|h", "%1"):gsub(" ", " "):gsub(" ", " ")
        :gsub("’", "'"):gsub("%s+", " "):match("^%s*(.-)%s*$"))
end

local function TemplatePattern(template)
    -- Russian declined names and French de/d' prefixes are rendered by WoW.
    template = template:gsub("|3%-%d%((.-)%)", "%1"):gsub("|2%s*", "")
    template = NormalizeText(template)
    template = template:gsub("%%[12]%$s", "%%s")
    local parts, pos = {"^"}, 1
    while true do
        local first, last = template:find("%s", pos, true)
        local literal = template:sub(pos, first and first - 1 or #template)
        parts[#parts + 1] = literal:gsub("([%%%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
        if not first then break end
        parts[#parts + 1] = ".+"
        pos = last + 1
    end
    return table.concat(parts) .. "$"
end

local patterns = {}
for _, entry in ipairs(RF.locale.templates) do
    patterns[#patterns + 1] = {entry[1], TemplatePattern(entry[2])}
end

local TRAIN_LINE = "blows a train whistle. Choo choo!"
local TRAIN_TARGET_LINE = "blows a train whistle at %s. Choo choo!"

-- English on every client, like /train, so other Roar Forever users can tell
-- the shapeshift from the emote line alone. Skyborne lines name the Zephras
-- Isle animal. Spell 783 cannot tell a galestrider from a cheetah barbershop
-- choice, and this client does not expose the shapeshifted display ID, so a
-- Skyborne in travel form uses the galestrider line.
local formCreature = {
    bearroar = { default = "a bear", Skyborne = "an ursera" },
    catroar = { default = "a cat", Skyborne = "a prideclaw" },
    wolfroar = { default = "a spirit wolf" },
    aquaticroar = { default = "a murloc" },
    moonkinroar = { default = "a moonkin" },
    travelroar = { default = "a cheetah", Skyborne = "a galestrider" },
}
local formRoarVerb = {
    bearroar = { default = "roars like" },
    catroar = { default = "roars like" },
    wolfroar = { default = "howls like" },
    aquaticroar = { default = "gurgles like" },
    moonkinroar = { default = "hoots like" },
    travelroar = { default = "roars like", Skyborne = "cries like" },
}
local animalActions = {
    cheer = "cheers",
    laugh = "laughs",
    giggle = "giggles",
    chuckle = "chuckles",
    cackle = "cackles",
    guffaw = "guffaws",
    rofl = "rolls on the floor laughing",
    gloat = "gloats",
    joke = "tells a joke",
    moo = "moos",
    flee = "flees",
    welcome = "welcomes you",
    hello = "says hello",
    bye = "says goodbye",
    yes = "agrees",
    no = "disagrees",
    healme = "calls for healing",
    rasp = "blows a raspberry",
    flirt = "flirts",
    oom = "gasps for mana",
    sigh = "sighs",
    charge = "charges",
    cry = "cries",
    congrats = "offers congratulations",
    followme = "asks you to follow",
    whistle = "whistles",
    forthehorde = "cheers for the Horde",
    forthealliance = "cheers for the Alliance",
}
-- The same actions aimed at the current target.
local animalTargetActions = {
    cheer = "cheers at %s",
    laugh = "laughs at %s",
    giggle = "giggles at %s",
    chuckle = "chuckles at %s",
    cackle = "cackles at %s",
    guffaw = "guffaws at %s",
    rofl = "rolls on the floor laughing at %s",
    gloat = "gloats at %s",
    joke = "tells %s a joke",
    moo = "moos at %s",
    flee = "flees from %s",
    welcome = "welcomes %s",
    hello = "says hello to %s",
    bye = "says goodbye to %s",
    yes = "agrees with %s",
    no = "disagrees with %s",
    healme = "calls to %s for healing",
    rasp = "blows a raspberry at %s",
    flirt = "flirts with %s",
    oom = "gasps at %s for mana",
    sigh = "sighs at %s",
    charge = "charges at %s",
    cry = "cries on %s's shoulder",
    congrats = "congratulates %s",
    followme = "asks %s to follow",
    whistle = "whistles at %s",
    forthehorde = "cheers at %s for the Horde",
    forthealliance = "cheers at %s for the Alliance",
}

-- With a target, "roars like a bear." becomes "roars at Name like a bear."
local function FormSpeechLine(formName, race, target)
    local verbs = formRoarVerb[formName]
    local creatures = formCreature[formName]
    if not verbs or not creatures then
        return nil
    end
    local verb = (race and verbs[race]) or verbs.default
    local creature = (race and creatures[race]) or creatures.default
    if target then
        verb = verb:gsub(" like$", "") .. " at " .. target .. " like"
    end
    return verb .. " " .. creature .. "."
end

-- understood is for a target of the same kind, and needs a target.
local function AnimalLine(emoteName, formName, voiceKey, target, understood)
    local action = animalActions[emoteName]
    if target and animalTargetActions[emoteName] then
        action = animalTargetActions[emoteName]:format(target)
    end
    local creatures = formCreature[formName]
    if not action or not creatures then
        return nil
    end
    local race = RaceFromVoiceKey(voiceKey)
    local creature = (race and creatures[race]) or creatures.default
    if target and understood then
        return action .. " like " .. creature .. ", and " .. target .. " understands every word."
    end
    return action .. " like " .. creature .. ", but nobody understands a word."
end

local formRoarLines = {}
for formName in pairs(formRoarFile) do
    formRoarLines[formName] = FormSpeechLine(formName)
end
local formSpellToRoar = {
    [5487] = "bearroar",
    [9634] = "bearroar",
    [768] = "catroar",
    [2645] = "wolfroar",
    [1066] = "aquaticroar",
    [24858] = "moonkinroar",
    [783] = "travelroar",
}

-- Faction cries share slash/announce/detection logic. Sound tables stay separate.
local factionEmotes = {
    forthehorde = {
        faction = "Horde",
        token = "FORTHEHORDE",
        altTokens = { HORDE = true },
        line = "cheers for the Horde! For the Horde!",
        targetLine = "cheers for the Horde at %s! For the Horde!",
        slash = "/forthehorde",
    },
    forthealliance = {
        faction = "Alliance",
        token = "FORTHEALLIANCE",
        altTokens = { ALLIANCE = true },
        line = "cheers for the Alliance! For the Alliance!",
        targetLine = "cheers for the Alliance at %s! For the Alliance!",
        slash = "/forthealliance",
    },
}

local factionEmoteByToken = {}
for emoteName, info in pairs(factionEmotes) do
    factionEmoteByToken[info.token] = emoteName
    for alt in pairs(info.altTokens) do
        factionEmoteByToken[alt] = emoteName
    end
end

-- Names the custom lines accept as a target. Senders and receivers share this
-- check, so a line is only aimed when other Roar Forever users can read it.
-- Game names never start with a lowercase letter, which keeps ordinary prose
-- such as "roars at the moon like a bear." from playing a sound.
local MAX_TARGET_NAME = 64
local function IsTargetName(name)
    return name ~= "" and #name <= MAX_TARGET_NAME and not name:find("^[%l%s]") and not name:find("[|%%%c]")
end

-- The name of the current target, or nil without one, when it is the player,
-- or when Forever keeps its name secret.
local function GetTargetName()
    if not UnitExists("target") then
        return nil
    end
    local name = SafeUnitName("target")
    if not name or not IsTargetName(name) then
        return nil
    end
    local guid = SafeUnitGUID("target")
    if guid then
        if guid == SafeUnitGUID("player") then
            return nil
        end
    elseif name == SafeUnitName("player") then
        return nil
    end
    return name
end

-- Exact English lines. A racial line forces that race's creature file even
-- when the sender's race cannot be resolved.
local customLines = {}
-- Targeted lines, split around the target's name. An understood line has the
-- name twice, with middle between the two.
local targetLines = {}
-- spoken is the voiced emote behind an animal line.
local function AddCustomLine(line, emote, race, spoken)
    if line then
        customLines[line] = { emote = emote, race = race, spoken = spoken }
    end
end

local function AddTargetLine(template, emote, race, spoken)
    local first, last = template:find("%s", 1, true)
    local prefix, middle, suffix = template:sub(1, first - 1), nil, template:sub(last + 1)
    first, last = suffix:find("%s", 1, true)
    if first then
        middle, suffix = suffix:sub(1, first - 1), suffix:sub(last + 1)
    end
    targetLines[#targetLines + 1] = {
        prefix = prefix,
        middle = middle,
        suffix = suffix,
        emote = emote,
        race = race,
        spoken = spoken,
    }
end

AddCustomLine(TRAIN_LINE, "train", nil)
AddTargetLine(TRAIN_TARGET_LINE, "train", nil)
for formName, line in pairs(formRoarLines) do
    AddCustomLine(line, formName, nil)
    AddTargetLine(FormSpeechLine(formName, nil, "%s"), formName, nil)
    local creatures = formCreature[formName]
    for race in pairs(creatures) do
        if race ~= "default" then
            AddCustomLine(FormSpeechLine(formName, race), formName, race)
            AddTargetLine(FormSpeechLine(formName, race, "%s"), formName, race)
        end
    end
end
for emoteName in pairs(animalActions) do
    for formName in pairs(formCreature) do
        AddCustomLine(AnimalLine(emoteName, formName, nil), formName, nil, emoteName)
        AddTargetLine(AnimalLine(emoteName, formName, nil, "%s"), formName, nil, emoteName)
        AddTargetLine(AnimalLine(emoteName, formName, nil, "%s", true), formName, nil, emoteName)
        for race in pairs(formCreature[formName]) do
            if race ~= "default" then
                AddCustomLine(AnimalLine(emoteName, formName, race .. "Male"), formName, race, emoteName)
                AddTargetLine(AnimalLine(emoteName, formName, race .. "Male", "%s"), formName, race, emoteName)
                AddTargetLine(AnimalLine(emoteName, formName, race .. "Male", "%s", true), formName, race, emoteName)
            end
        end
    end
end
for emoteName, info in pairs(factionEmotes) do
    AddCustomLine(info.line, emoteName, nil)
    AddTargetLine(info.targetLine, emoteName, nil)
end

local function MatchCustomLine(text)
    local exact = customLines[text]
    if exact then
        return exact
    end
    for _, entry in ipairs(targetLines) do
        local prefix, suffix = entry.prefix, entry.suffix
        if #text > #prefix + #suffix and text:sub(1, #prefix) == prefix and text:sub(-#suffix) == suffix then
            local name = text:sub(#prefix + 1, -#suffix - 1)
            if entry.middle then
                local whole = name
                name = whole:sub(1, math.max(0, math.floor((#whole - #entry.middle) / 2)))
                if whole ~= name .. entry.middle .. name then
                    name = ""
                end
            end
            if IsTargetName(name) then
                return entry
            end
        end
    end
    return nil
end

-- The event text may or may not start with the sender's name.
local function FindCustomLine(text, sender)
    local found = MatchCustomLine(text)
    if found then
        return found
    end
    sender = PlainString(sender)
    for _, name in ipairs({ sender or "", NormalizeName(sender) or "" }) do
        if name ~= "" and text:sub(1, #name + 1) == name .. " " then
            found = MatchCustomLine(text:sub(#name + 2))
            if found then
                return found
            end
        end
    end
    return nil
end

local function DetectEmote(text, event, sender)
    text = PlainString(text)
    if not text then return nil end
    text = NormalizeText(text)
    if event == "CHAT_MSG_EMOTE" then
        -- Custom emotes are arbitrary prose. Accept only exact addon messages,
        -- where the one free part is a target's name.
        local info = FindCustomLine(text, sender)
        if info then
            return info.emote, info.race, info.spoken
        end
        return nil
    end
    -- A template whose emote is false is a silent line: it stops the search.
    for _, entry in ipairs(patterns) do
        if text:match(entry[2]) then
            return entry[1] or nil
        end
    end
end

local function UnitMatchesSender(unit, wanted, guid)
    if not UnitExists(unit) then
        return false
    end

    if guid then
        local unitGUID = SafeUnitGUID(unit)
        return unitGUID ~= nil and unitGUID == guid
    end

    if not wanted then
        return false
    end

    local name, realm = SafeUnitName(unit)
    if not name then
        return false
    end

    if string.find(wanted, "-", 1, true) then
        if not realm or realm == "" then
            realm = GetNormalizedRealmName and GetNormalizedRealmName()
            if IsSecretValue(realm) then
                realm = nil
            end
        end
        return realm ~= nil and name .. "-" .. realm == wanted
    end

    return name == wanted
end

local function FindGroupedUnitBySender(sender, guid)
    local wanted = PlainString(sender)
    guid = SafeGUID(guid)
    if not wanted and not guid then
        return nil
    end

    if not IsInGroup or not IsInGroup() then
        return nil
    end

    if IsInRaid and IsInRaid() then
        for i = 1, 40 do
            local unit = "raid" .. i
            if UnitMatchesSender(unit, wanted, guid) then
                return unit
            end
        end
    else
        for i = 1, 4 do
            local unit = "party" .. i
            if UnitMatchesSender(unit, wanted, guid) then
                return unit
            end
        end
    end

    return nil
end

local function FindUnitBySender(sender, guid)
    local wanted = PlainString(sender)
    guid = SafeGUID(guid)
    if not wanted and not guid then
        return nil
    end

    if UnitMatchesSender("player", wanted, guid) then
        return "player"
    end

    local groupedUnit = FindGroupedUnitBySender(wanted, guid)
    if groupedUnit then
        return groupedUnit
    end

    for _, unit in ipairs({ "target", "mouseover", "focus" }) do
        if UnitMatchesSender(unit, wanted, guid) then
            return unit
        end
    end

    return nil
end

local function SettingsDB()
    if type(RoarForeverDB) ~= "table" then RoarForeverDB = {} end
    if type(RoarForeverDB.emotes) ~= "table" then RoarForeverDB.emotes = {} end
    return RoarForeverDB
end

local function AddonEnabled()
    return SettingsDB().enabled ~= false
end

local function AddonOperational()
    return AddonEnabled() and not IsAddonSuppressed()
end

local function SetAddonEnabled(enabled)
    SettingsDB().enabled = enabled and true or false
end

local function EmoteEnabled(emote)
    return SettingsDB().emotes[emote] ~= false
end

local skyborneSoundToggle = {
    bearroar = "ursera",
    catroar = "prideclaw",
    travelroar = "galestrider",
}

local function FormFileForPlayback(emoteName, voiceKey)
    local toggle = skyborneSoundToggle[emoteName]
    if toggle and RaceFromVoiceKey(voiceKey) == "Skyborne" and not EmoteEnabled(toggle) then
        return formRoarFile[emoteName]
    end
    return FormFileFor(emoteName, voiceKey)
end

RF.SettingsDB = SettingsDB
RF.AddonEnabled = AddonEnabled
RF.SetAddonEnabled = SetAddonEnabled
RF.EmoteEnabled = EmoteEnabled

local previewPools = {}
function RF.Preview(emote, voiceKey)
    if IsAddonSuppressed() then
        return false
    end
    if formRoarFile[emote] then
        local fileDataID = FormFileFor(emote, voiceKey or GetVoiceKeyForUnit("player"))
        if not fileDataID then
            return false
        end
        if previewSoundHandle and StopSound then
            StopSound(previewSoundHandle)
            previewSoundHandle = nil
        end
        local ok, handle = PlaySoundFile(fileDataID, "Dialog")
        if ok then
            previewSoundHandle = handle
        end
        return ok and true or false, handle
    end
    local pool = previewPools[emote]
    if not pool then
        pool = {}
        local seen = {}
        for _, sounds in pairs(voiceSounds[emote] or {}) do
            for _, id in ipairs(sounds) do
                if not seen[id] then pool[#pool + 1] = id; seen[id] = true end
            end
        end
        previewPools[emote] = pool
    end
    if #pool == 0 then return false end
    if previewSoundHandle and StopSound then
        StopSound(previewSoundHandle)
        previewSoundHandle = nil
    end
    local ok, handle = PlaySoundFile(pool[math.random(#pool)], "Dialog")
    if ok then
        previewSoundHandle = handle
    end
    return ok and true or false, handle
end

local function IsGroupedSender(sender, guid)
    return FindGroupedUnitBySender(sender, guid) ~= nil
end

local function IsLocalPlayer(sender, guid)
    local wanted = PlainString(sender)
    guid = SafeGUID(guid)
    if not wanted and not guid then
        return false
    end
    return UnitMatchesSender("player", wanted, guid)
end

local function CanPlayForSender(sender, guid, emoteName)
    local state = SpeakerState(SpeakerKey(sender, guid))
    local now = GetTime()
    local last = state.lastEmotes[emoteName]
    if last and now - last < EMOTE_COOLDOWN then return false end
    state.lastEmotes[emoteName] = now
    return true
end

local function GetSenderVoiceKey(sender, guid)
    local voiceKey = GetVoiceKeyForGUID(guid)
    if voiceKey then
        return voiceKey
    end

    local unit = FindGroupedUnitBySender(sender, guid) or FindUnitBySender(sender, guid)
    if unit then
        return GetVoiceKeyForUnit(unit)
    end

    return nil
end

-- The client voices most emotes for you and your group, so those are only
-- restored for other nearby players. Roar and the laugh family have no
-- client sound for the classic races at all, so they play for everyone.
local restoreForEveryone = { roar = true }
for _, emoteName in ipairs(LAUGH_FAMILY) do
    restoreForEveryone[emoteName] = true
end

-- Chat receipt is the sole automatic playback trigger. Old peer COMM packets
-- are deliberately neither registered nor consumed, regardless of arrival order.
local function ShouldRestoreFromText(emoteName, sender, guid)
    local isSelf = IsLocalPlayer(sender, guid)
    local isSelfOrGroup = isSelf or IsGroupedSender(sender, guid)
    local isFactionCry = factionEmotes[emoteName] ~= nil
    local isFormRoar = formRoarLines[emoteName] ~= nil

    if isFactionCry or isFormRoar then
        if isSelf then
            return false
        end
    elseif not restoreForEveryone[emoteName] and isSelfOrGroup then
        return false
    end

    return true
end

-- Returns spellId, finished. finished is true when the aura index is past the end.
local function ReadHelpfulSpellId(unit, index)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, index, "HELPFUL")
        if not ok or type(aura) ~= "table" then
            return nil, true
        end
        local spellId = aura.spellId
        if IsSecretValue(spellId) then
            return nil, false
        end
        return spellId, false
    end

    local reader = UnitAura or UnitBuff
    if not reader then
        return nil, true
    end
    local ok, name, _, _, _, _, _, _, _, _, spellId = pcall(reader, unit, index, "HELPFUL")
    if not ok then
        return nil, true
    end
    if IsSecretValue(name) or IsSecretValue(spellId) then
        return nil, false
    end
    if not name and not spellId then
        return nil, true
    end
    return spellId, false
end

local function GetFormRoar(unit)
    for index = 1, 40 do
        local spellId, finished = ReadHelpfulSpellId(unit, index)
        if finished then
            return nil
        end
        local form = spellId and formSpellToRoar[spellId]
        if form then
            return form
        end
    end
    return nil
end

-- Which animals understand each other. A cheetah is a cat, and a Skyborne
-- traveller is a galestrider, which is a strider.
local formKind = {
    bearroar = "bear",
    catroar = "cat",
    wolfroar = "wolf",
    aquaticroar = "murloc",
    moonkinroar = "moonkin",
    travelroar = "cat",
}
-- CreatureFamily from Forever 1.60.1.71309, by ID and by name in enUS, deDE,
-- frFR, esES, esMX, and ruRU. No family exists for murlocs or moonkin.
local familyKind = {
    [1] = "wolf", ["Wolf"] = "wolf", ["Loup"] = "wolf", ["Lobo"] = "wolf", ["Волк"] = "wolf",
    [2] = "cat", ["Cat"] = "cat", ["Katze"] = "cat", ["Félin"] = "cat", ["Felino"] = "cat", ["Кошка"] = "cat",
    [4] = "bear", ["Bear"] = "bear", ["Bär"] = "bear", ["Ours"] = "bear", ["Oso"] = "bear", ["Медведь"] = "bear",
    [12] = "strider", ["Tallstrider"] = "strider", ["Weitschreiter"] = "strider", ["Haut-trotteur"] = "strider",
    ["Zancudo"] = "strider", ["Zancaalta"] = "strider", ["Долгоног"] = "strider",
}

local function FormKind(formName, voiceKey)
    if formName == "travelroar" then
        local race = RaceFromVoiceKey(voiceKey)
        if not race then
            return nil
        end
        if race == "Skyborne" then
            return "strider"
        end
    end
    return formKind[formName]
end

-- A received animal emote is heard in the speaker's own voice by players in
-- the same kind of form. Returns the voice key, or nil for the animal sound.
local function UnderstoodVoice(spokenEmote, formName, voiceKey, raceHint)
    if not spokenEmote or not voiceKey or not EmoteEnabled(spokenEmote) then
        return nil
    end
    if raceHint and RaceFromVoiceKey(voiceKey) ~= raceHint then
        return nil
    end
    local sounds = voiceSounds[spokenEmote] and voiceSounds[spokenEmote][voiceKey]
    if not sounds or #sounds == 0 then
        return nil
    end
    local ok, ownForm = pcall(GetFormRoar, "player")
    if not ok or not ownForm then
        return nil
    end
    local ownKind = FormKind(ownForm, GetVoiceKeyForUnit("player"))
    if not ownKind or ownKind ~= FormKind(formName, voiceKey) then
        return nil
    end
    return voiceKey
end

local function PlayTextEmote(emoteName, sender, guid, raceHint, spokenEmote)
    if not AddonOperational() or not EmoteEnabled(emoteName) then
        return
    end
    if not ShouldRestoreFromText(emoteName, sender, guid) then
        return
    end
    if not CanPlayForSender(sender, guid, emoteName) then
        return
    end
    if formRoarFile[emoteName] then
        local voiceKey = GetSenderVoiceKey(sender, guid)
        local understoodVoice = UnderstoodVoice(spokenEmote, emoteName, voiceKey, raceHint)
        if understoodVoice then
            PlayEmoteByKey(spokenEmote, understoodVoice, SpeakerKey(sender, guid), "TEXT", SafeGUID(guid))
            return
        end
        if raceHint and RaceFromVoiceKey(voiceKey) ~= raceHint then
            voiceKey = raceHint .. "Male"
        end
        local formFile = FormFileForPlayback(emoteName, voiceKey)
        if formFile then
            PlaySoundFileForSpeaker(SpeakerKey(sender, guid), formFile, "TEXT")
        end
        return
    end
    local voiceKey = GetSenderVoiceKey(sender, guid)
    if voiceKey then
        PlayEmoteByKey(emoteName, voiceKey, SpeakerKey(sender, guid), "TEXT", SafeGUID(guid))
    end
end

local function HandleChatEmote(event, text, sender, guid)
    text = PlainString(text)
    sender = PlainString(sender)
    guid = SafeGUID(guid)

    if not text or (not sender and not guid) then
        return
    end
    if not AddonOperational() then
        return
    end

    local emoteName, raceHint, spokenEmote = DetectEmote(text, event, sender)
    if not emoteName or not EmoteEnabled(emoteName) then
        return
    end

    PlayTextEmote(emoteName, sender, guid, raceHint, spokenEmote)
end

local function StopAllRestoredSounds()
    if previewSoundHandle and StopSound then
        StopSound(previewSoundHandle)
        previewSoundHandle = nil
    end
    for key, state in pairs(speakerStates) do
        if state.handle and StopSound then
            StopSound(state.handle)
        end
        state.handle = nil
    end
end

local OWNED_SLASH_KEYS = { "ROARFOREVERROAR", "ROARFOREVERTRAIN", "ROARFOREVERFTH", "ROARFOREVERFTA" }
local rememberedSlash
local slashesReleased = false

local function EachOwnedSlash()
    local list = {}
    for _, key in ipairs(OWNED_SLASH_KEYS) do
        local index = 1
        while true do
            local command = _G["SLASH_" .. key .. index]
            if not command then
                break
            end
            list[#list + 1] = { key = key, command = string.upper(command) }
            index = index + 1
        end
    end
    return list
end

local function RememberOwnedSlashes()
    if rememberedSlash then
        return
    end
    if not hash_SlashCmdList then
        hash_SlashCmdList = {}
    end
    local sampleType
    for _, value in pairs(hash_SlashCmdList) do
        sampleType = type(value)
        break
    end
    rememberedSlash = {}
    for _, entry in ipairs(EachOwnedSlash()) do
        local current = hash_SlashCmdList[entry.command]
        if current ~= nil then
            rememberedSlash[entry.command] = current
        elseif sampleType == "function" then
            rememberedSlash[entry.command] = SlashCmdList[entry.key]
        else
            rememberedSlash[entry.command] = entry.key
        end
    end
end

local function SetOwnedSlashesReleased(released)
    RememberOwnedSlashes()
    slashesReleased = released and true or false
    for command, value in pairs(rememberedSlash) do
        if slashesReleased then
            hash_SlashCmdList[command] = nil
        else
            hash_SlashCmdList[command] = value
        end
    end
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        SetOwnedSlashesReleased(IsAddonSuppressed())
        if IsAddonSuppressed() then
            StopAllRestoredSounds()
        end
        return
    end

    if event ~= "CHAT_MSG_TEXT_EMOTE" and event ~= "CHAT_MSG_EMOTE" then
        return
    end

    local text, sender = ...
    local guid = select(12, ...)
    HandleChatEmote(event, text, sender, guid)
end)

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("CHAT_MSG_TEXT_EMOTE")
frame:RegisterEvent("CHAT_MSG_EMOTE")

SLASH_ROARFOREVER1 = "/roarforever"
SLASH_ROARFOREVER2 = "/rf"

SlashCmdList.ROARFOREVER = function(msg)
    local raw = (msg or ""):match("^%s*(.-)%s*$") or ""
    local lower = string.lower(raw)

    if lower == "" or lower == "config" or lower == "ui" then
        RF.OpenOptions()
        return
    end

    if lower == "off" or lower == "disable" then
        SetAddonEnabled(false)
        print("Roar Forever is off. /rf on turns it back on.")
        return
    end

    if lower == "on" or lower == "enable" then
        SetAddonEnabled(true)
        print("Roar Forever is on.")
        return
    end

    if lower == "minimap" then
        local shown = not RF.MinimapButtonShown()
        RF.SetMinimapButtonShown(shown)
        print("Roar Forever: minimap button " .. (shown and "shown" or "hidden") .. ".")
        return
    end

    if IsAddonSuppressed() then
        if lower == "status" then
            print("Roar Forever leaves emotes to the game in dungeons and battlegrounds.")
        elseif lower ~= "off" and lower ~= "disable" and lower ~= "on" and lower ~= "enable"
            and lower ~= "" and lower ~= "config" and lower ~= "ui" then
            print("Roar Forever leaves emotes to the game in dungeons and battlegrounds.")
        end
        if lower ~= "off" and lower ~= "disable" and lower ~= "on" and lower ~= "enable"
            and lower ~= "" and lower ~= "config" and lower ~= "ui" then
            return
        end
    end

    if lower == "debugplay" then
        debugPlaybackEnabled = not debugPlaybackEnabled
        print("Roar Forever: debugplay " .. (debugPlaybackEnabled and "on" or "off"))
        return
    end

    local testEmote = lower:match("^test%s*(%a*)$")
    if testEmote then
        if testEmote == "" then
            testEmote = "roar"
        end

        if not voiceSounds[testEmote] then
            print("Roar Forever: unknown test emote '" .. testEmote .. "'.")
            print("Roar Forever: test options are roar, cheer, laugh, giggle, chuckle, cackle, guffaw, rofl, gloat, joke, moo, flee, retreat, welcome, hello, bye, yes, no, healme, rasp, flirt, oom, sigh, charge, cry, congrats, congratulate, followme, train, whistle, forthehorde, forthealliance, bearroar, catroar, wolfroar, aquaticroar, moonkinroar, travelroar.")
            return
        end

        local voiceKey = GetVoiceKeyForUnit("player")
        if not voiceKey then
            print("Roar Forever: could not determine your race/sex.")
            return
        end

        local sounds = voiceSounds[testEmote][voiceKey]
        if not sounds or #sounds == 0 then
            print("Roar Forever: no " .. testEmote .. " sound mapped for " .. voiceKey .. ".")
            return
        end

        local ok, fileDataID = PlayEmoteByKey(testEmote, voiceKey, LocalSpeakerKey())
        print("Roar Forever: " .. testEmote .. " / " .. voiceKey .. " -> " .. fileDataID .. (ok and " (played)" or " (playback failed)"))
        return
    end

    if lower == "status" then
        local voiceKey = GetVoiceKeyForUnit("player") or "unknown"
        local mapped = {}

        for emoteName, emoteMap in pairs(voiceSounds) do
            if emoteMap[voiceKey] then
                table.insert(mapped, emoteName)
            end
        end

        table.sort(mapped)
            local state = AddonEnabled() and "on" or "off"
        if IsAddonSuppressed() then
            state = state .. " (emotes left to the game)"
        end
        print("Roar Forever is " .. state .. ". Detected " .. voiceKey .. "; mapped emotes: " .. (#mapped > 0 and table.concat(mapped, ", ") or "none"))
        return
    end

    local rawID = lower:match("^id%s+(%d+)$")
    if rawID then
        local fileDataID = tonumber(rawID)
        local ok, handle = PlaySoundFile(fileDataID, "Dialog")
        print("Roar Forever: FileDataID " .. fileDataID .. " ->", ok, handle)
        return
    end

    print("Roar Forever: /rf on | /rf off | /rf minimap | /rf test [emote] | /rf status | /rf id <FileDataID> | /rf debugplay")
end

-- Forever never announces /train, and does not wire faction cries at all.
-- Take over those slash commands, play what the client can, then send a custom
-- /e line. That visible line is the multiplayer signal for other users.
local lastCustomAnnounce = {}

local function SendEmoteLine(text)
    -- Match the pre-0.5.5 train path: C_ChatInfo first. Preferring global
    -- SendChatMessage caused "Interface action failed because of an AddOn".
    if C_ChatInfo and C_ChatInfo.SendChatMessage then
        C_ChatInfo.SendChatMessage(text, "EMOTE")
    elseif SendChatMessage then
        SendChatMessage(text, "EMOTE")
    end
end

local function CustomAnnounceEnabled()
    return SettingsDB().announceTrain ~= false
end

local function AnnounceCustomLine(emoteName, line, cooldownKey)
    if not AddonOperational() or not EmoteEnabled(emoteName) or not CustomAnnounceEnabled() then
        return
    end

    local key = cooldownKey or emoteName
    local now = GetTime()
    local last = lastCustomAnnounce[key] or 0
    if now - last < 1 then
        return
    end

    lastCustomAnnounce[key] = now
    SendEmoteLine(line)
end

local function AnnounceCustomLineFromInput(emoteName, line)
    -- Send immediately on the slash/keybind call stack. Deferring with
    -- C_Timer.After breaks the hardware-event context and Forever then blocks
    -- the emote chat with "Interface action failed because of an AddOn".
    AnnounceCustomLine(emoteName, line)
end

local function TrainLine()
    local target = GetTargetName()
    return target and TRAIN_TARGET_LINE:format(target) or TRAIN_LINE
end

local function IsTrainToken(emote)
    return type(emote) == "string" and string.upper(emote) == "TRAIN"
end

local function IsPlayerFaction(faction)
    return UnitFactionGroup and UnitFactionGroup("player") == faction
end

local function PlayLocalFactionCry(emoteName)
    local voiceKey = GetVoiceKeyForUnit("player")
    if not voiceKey then
        return false
    end
    local sounds = voiceSounds[emoteName] and voiceSounds[emoteName][voiceKey]
    if not sounds or #sounds == 0 then
        return false
    end
    local sender = SafeUnitName("player") or "player"
    local guid = SafeUnitGUID("player")
    if not CanPlayForSender(sender, guid, emoteName) then
        return false
    end
    return PlayEmoteByKey(emoteName, voiceKey, SpeakerKey(sender, guid), "LOCAL_FACTION")
end

local function HandleFactionCry(emoteName, fromDoEmote)
    local info = factionEmotes[emoteName]
    if not info then
        return
    end

    if not IsPlayerFaction(info.faction) then
        if not fromDoEmote then
            print("Roar Forever: " .. info.slash .. " is only for " .. info.faction .. " characters.")
        end
        return
    end

    -- Forever does not wire native faction-cry emote tokens, and addon-driven
    -- DoEmote/PerformEmote can be protected in restricted contexts such as
    -- battlegrounds. The addon slash commands therefore own only the restored
    -- voice and custom announcement. The DoEmote hook below remains observation
    -- only for direct player/macro calls; this handler never invokes DoEmote.
    if AddonOperational() and EmoteEnabled(emoteName) then
        PlayLocalFactionCry(emoteName)
    end
    local target = GetTargetName()
    AnnounceCustomLineFromInput(emoteName, target and info.targetLine:format(target) or info.line)
end

local function ReadTargetKind()
    local form = GetFormRoar("target")
    if form then
        return FormKind(form, GetVoiceKeyForUnit("target"))
    end
    if not UnitCreatureFamily then
        return nil
    end
    local family, familyID = UnitCreatureFamily("target")
    if not IsSecretValue(familyID) and type(familyID) == "number" then
        return familyKind[familyID]
    end
    family = PlainString(family)
    return family and familyKind[family]
end

-- True when the target is the same kind of animal as the player's form. Any
-- secret or failing lookup counts as no, and the ordinary line is sent.
local function TargetUnderstands(formName, voiceKey)
    local ok, kind = pcall(ReadTargetKind)
    return ok and kind ~= nil and kind == FormKind(formName, voiceKey)
end

local function PlayLocalFormRoar(emoteName)
    local fileDataID = FormFileForPlayback(emoteName, GetVoiceKeyForUnit("player"))
    if not fileDataID then
        return false
    end
    local sender = SafeUnitName("player") or "player"
    local guid = SafeUnitGUID("player")
    if not CanPlayForSender(sender, guid, emoteName) then
        return false
    end
    return PlaySoundFileForSpeaker(SpeakerKey(sender, guid), fileDataID, "LOCAL_FORM")
end

-- While a known form is active, a voiced slash speaks as that animal instead
-- of calling DoEmote. A disabled form row or emote row leaves the emote alone.
local function SpeakInForm(emoteName)
    local form = GetFormRoar("player")
    if not form or not AddonOperational() or not EmoteEnabled(form) or not EmoteEnabled(emoteName) then
        return false
    end
    local voiceKey = GetVoiceKeyForUnit("player")
    local target = GetTargetName()
    local line = AnimalLine(emoteName, form, voiceKey, target, target and TargetUnderstands(form, voiceKey))
    if not line then
        return false
    end
    PlayLocalFormRoar(form)
    AnnounceCustomLine(form, line, form .. ":" .. emoteName)
    return true
end

-- Slash commands are checked before built-in emote tokens, so this replaces
-- /roar. In bear, cat, spirit wolf, aquatic, moonkin, or travel form the normal
-- roar sentence is not sent. The form line is the only signal other users get.
-- Text typed after an emote is passed on, as the game's own commands do.
SLASH_ROARFOREVERROAR1 = "/roar"
SLASH_ROARFOREVERROAR2 = "/rawr"
SlashCmdList.ROARFOREVERROAR = function(msg)
    if IsAddonSuppressed() then
        SetOwnedSlashesReleased(true)
        return
    end

    local form = GetFormRoar("player")
    if not form or not AddonOperational() or not EmoteEnabled(form) then
        if DoEmote then
            DoEmote("ROAR", msg)
        end
        return
    end

    PlayLocalFormRoar(form)
    AnnounceCustomLineFromInput(form, FormSpeechLine(form, RaceFromVoiceKey(GetVoiceKeyForUnit("player")), GetTargetName()))
end

-- Slash commands are checked before built-in emote tokens, so this replaces
-- the silent game /train and still plays the choo-choo through DoEmote.
SLASH_ROARFOREVERTRAIN1 = "/train"
SlashCmdList.ROARFOREVERTRAIN = function(msg)
    if IsAddonSuppressed() then
        SetOwnedSlashesReleased(true)
        return
    end
    if DoEmote then
        DoEmote("TRAIN", msg)
    end

    AnnounceCustomLineFromInput("train", TrainLine())
end

SLASH_ROARFOREVERFTH1 = "/forthehorde"
if not SlashCmdList.FTH then
    SLASH_ROARFOREVERFTH2 = "/fth"
end
SlashCmdList.ROARFOREVERFTH = function()
    if IsAddonSuppressed() then
        SetOwnedSlashesReleased(true)
        return
    end
    if SpeakInForm("forthehorde") then
        return
    end
    HandleFactionCry("forthehorde", false)
end

SLASH_ROARFOREVERFTA1 = "/forthealliance"
if not SlashCmdList.FTA then
    SLASH_ROARFOREVERFTA2 = "/fta"
end
SlashCmdList.ROARFOREVERFTA = function()
    if IsAddonSuppressed() then
        SetOwnedSlashesReleased(true)
        return
    end
    if SpeakInForm("forthealliance") then
        return
    end
    HandleFactionCry("forthealliance", false)
end

-- Out of form these call the native token. In a dungeon, battleground, or
-- arena they are given back to the game with the other owned slashes.
-- /follow is not here: it is the game's command for following a player.
local animalSlashes = {
    { emote = "cheer", token = "CHEER", commands = { "/cheer", "/woot" } },
    { emote = "laugh", token = "LAUGH", commands = { "/laugh", "/lol" } },
    { emote = "giggle", token = "GIGGLE", commands = { "/giggle" } },
    { emote = "chuckle", token = "CHUCKLE", commands = { "/chuckle" } },
    { emote = "cackle", token = "CACKLE", commands = { "/cackle" } },
    { emote = "guffaw", token = "GUFFAW", commands = { "/guffaw" } },
    { emote = "rofl", token = "ROFL", commands = { "/rofl" } },
    { emote = "gloat", token = "GLOAT", commands = { "/gloat" } },
    { emote = "joke", token = "JOKE", commands = { "/joke", "/silly" } },
    { emote = "moo", token = "MOO", commands = { "/moo" } },
    { emote = "flee", token = "FLEE", commands = { "/flee" } },
    { emote = "flee", token = "RETREAT", commands = { "/retreat" } },
    { emote = "welcome", token = "WELCOME", commands = { "/welcome" } },
    { emote = "hello", token = "HELLO", commands = { "/hello", "/hi" } },
    { emote = "bye", token = "BYE", commands = { "/bye", "/goodbye", "/farewell" } },
    { emote = "yes", token = "NOD", commands = { "/yes", "/nod" } },
    { emote = "no", token = "NO", commands = { "/no" } },
    { emote = "healme", token = "HEALME", commands = { "/healme" } },
    { emote = "rasp", token = "RASP", commands = { "/rasp" } },
    { emote = "rasp", token = "RUDE", commands = { "/rude" } },
    { emote = "flirt", token = "FLIRT", commands = { "/flirt" } },
    { emote = "oom", token = "OOM", commands = { "/oom" } },
    { emote = "sigh", token = "SIGH", commands = { "/sigh" } },
    { emote = "charge", token = "CHARGE", commands = { "/charge" } },
    { emote = "cry", token = "CRY", commands = { "/cry", "/weep", "/sob" } },
    { emote = "congrats", token = "CONGRATULATE", commands = { "/congrats", "/congratulate", "/grats", "/cong" } },
    { emote = "followme", token = "FOLLOW", commands = { "/followme" } },
    { emote = "whistle", token = "WHISTLE", commands = { "/whistle" } },
}
for _, entry in ipairs(animalSlashes) do
    local emoteName = entry.emote
    local token = entry.token
    local key = "ROARFOREVER" .. token
    OWNED_SLASH_KEYS[#OWNED_SLASH_KEYS + 1] = key
    for commandIndex, command in ipairs(entry.commands) do
        _G["SLASH_" .. key .. commandIndex] = command
    end
    SlashCmdList[key] = function(msg)
        if IsAddonSuppressed() then
            SetOwnedSlashesReleased(true)
            return
        end
        if SpeakInForm(emoteName) then
            return
        end
        if DoEmote then
            DoEmote(token, msg)
        end
    end
end

if hooksecurefunc and DoEmote then
    hooksecurefunc("DoEmote", function(emote)
        if IsAddonSuppressed() then
            return
        end
        if IsTrainToken(emote) then
            AnnounceCustomLineFromInput("train", TrainLine())
            return
        end
        if type(emote) ~= "string" then return end
        local emoteName = factionEmoteByToken[string.upper(emote)]
        if emoteName then HandleFactionCry(emoteName, true) end
    end)
end

SetOwnedSlashesReleased(IsAddonSuppressed())
