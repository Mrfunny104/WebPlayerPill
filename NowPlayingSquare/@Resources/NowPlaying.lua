-- NowPlayingSquare v5: cover blur + colour via FFmpeg, progress border, idle fade
local W, H, STROKE, R, CS, CX, CY
local RES, FF
local running = false
local lastCover = ''       -- cover most recently requested
local doneCover = ''       -- cover most recently applied
local pending = nil        -- cover waiting for ffmpeg to finish
local accent = '58,226,206'
local shownActive = nil
local lastP = -1
local lastPos = -1
local debug = false
local ticks = 0
local seenKey = nil
local appliedKey = nil
local stable = 0
local job = nil
local graph = ''
-- idle fade
local IDLE_A = 51          -- overridden by IdleAlpha in Initialize
local FADE_STEPS = 15      -- must match the Repeat count of mFade (15 x 33 ms ~ 500 ms)
local curA = nil           -- alpha currently applied (0-255), nil until first Update
local fromA, toA = 255, 255
local step = 0
local fading = false
-- v5 idle art: the album art (blurred background, sharp cover, cover placeholder) fades to
-- fully invisible while idle, on top of the card's 20%. Done with ImageAlpha / fill alpha,
-- never by changing or clearing ImageName, so no meter is pointed at another file.
local artA = nil           -- art opacity 0-255 currently applied
local artFrom, artTo = 255, 255
local textBlank = nil      -- true while title/artist are forced blank (idle)
local CR = 13
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

local function dbg(msg)
  if not debug then return end
  local f = io.open(RES .. 'debug.txt', 'a')
  if f then f:write(os.date('%H:%M:%S ') .. msg .. '\n'); f:close() end
end

local function fmt(n) return string.format('%.2f', n) end

function Initialize()
  W = SELF:GetNumberOption('Width', 236)
  H = SELF:GetNumberOption('Height', 344)
  STROKE = SELF:GetNumberOption('Stroke', 3)
  R = SELF:GetNumberOption('CardRadius', 21)
  CS = SELF:GetNumberOption('CoverSize', 190)
  CX = SELF:GetNumberOption('CoverX', 23)
  CY = SELF:GetNumberOption('CoverY', 23)
  accent = SELF:GetOption('Accent', '58,226,206')
  debug = SELF:GetNumberOption('Debug', 0) == 1
  IDLE_A = math.max(0, math.min(255, SELF:GetNumberOption('IdleAlpha', 51)))
  CR = SELF:GetNumberOption('CoverRadius', 13)
  RES = SKIN:GetVariable('@')
  FF = SKIN:GetVariable('FFmpeg')
  local sigma = SELF:GetOption('BlurSigma', '16')
  local br = SELF:GetOption('Brighten', '0.75')
  -- Cover (sharp, scaled/cropped exactly like the skin's Image meter) is mirrored into a
  -- 3x3 tile grid (neighbours are flipped copies), cropped to the card with the cover at
  -- its real position, then blurred and darkened. Needs margins <= cover size.
  local w, h = math.floor(W + 0.5), math.floor(H + 0.5)
  local cs, x0, y0 = math.floor(CS + 0.5), math.floor(CX + 0.5), math.floor(CY + 0.5)
  graph = '[0:v]scale=' .. cs .. ':' .. cs .. ':force_original_aspect_ratio=increase,crop=' .. cs .. ':' .. cs .. ',split=5[c][ha][hb][cc][sh];'
    .. '[ha]hflip[h1];[hb]hflip[h2];'
    .. '[h1][c][h2]hstack=inputs=3,split=3[m1][m2][m3];'
    .. '[m1]vflip[t];[m3]vflip[b];'
    .. '[t][m2][b]vstack=inputs=3,crop=' .. w .. ':' .. h .. ':' .. (cs - x0) .. ':' .. (cs - y0)
    .. ',gblur=sigma=' .. sigma .. ',eq=saturation=1.2,lutrgb=r=val*' .. br .. ':g=val*' .. br .. ':b=val*' .. br .. '[o1];'
    .. '[cc]scale=6:6:flags=area,format=rgb24[o2];[sh]null[o3]'
  dbg('init ' .. w .. 'x' .. h)
end

function Reset()
  shownActive = nil
  lastP = -1
  appliedKey = nil
  seenKey = nil
end

-- ---------- colour ----------
local function rgb2hsv(r, g, b)
  r, g, b = r / 255, g / 255, b / 255
  local mx, mn = math.max(r, g, b), math.min(r, g, b)
  local d = mx - mn
  local h = 0
  if d > 0 then
    if mx == r then h = ((g - b) / d) % 6
    elseif mx == g then h = (b - r) / d + 2
    else h = (r - g) / d + 4 end
    h = h * 60
  end
  local s = (mx == 0) and 0 or d / mx
  return h, s, mx
end

local function hsv2rgb(h, s, v)
  local c = v * s
  local x = c * (1 - math.abs((h / 60) % 2 - 1))
  local m = v - c
  local r, g, b
  if h < 60 then r, g, b = c, x, 0
  elseif h < 120 then r, g, b = x, c, 0
  elseif h < 180 then r, g, b = 0, c, x
  elseif h < 240 then r, g, b = 0, x, c
  elseif h < 300 then r, g, b = x, 0, c
  else r, g, b = c, 0, x end
  return math.floor((r + m) * 255 + 0.5), math.floor((g + m) * 255 + 0.5), math.floor((b + m) * 255 + 0.5)
end

-- bytes: string of rgb24 pixels. Returns "r,g,b" or nil
function PickColour(bytes)
  local n = math.floor(#bytes / 3)
  if n < 1 then return nil end
  local bins = {}
  for i = 0, n - 1 do
    local r, g, b = bytes:byte(i * 3 + 1, i * 3 + 3)
    local h, s, v = rgb2hsv(r, g, b)
    if v >= 0.22 and s >= 0.12 and not (s < 0.2 and v > 0.9) then
      local k = math.floor(h / 30) % 12
      local e = bins[k]
      if not e then e = { w = 0, h = 0, s = 0, v = 0, c = 0, hx = 0, hy = 0 }; bins[k] = e end
      local w = s * s * v
      e.w = e.w + w
      e.c = e.c + 1
      e.s = e.s + s * w
      e.v = e.v + v * w
      e.hx = e.hx + math.cos(math.rad(h)) * w
      e.hy = e.hy + math.sin(math.rad(h)) * w
    end
  end
  local best, bw = nil, 0
  for _, e in pairs(bins) do
    if e.w > bw then best, bw = e, e.w end
  end
  if not best then return nil end
  local h = math.deg(atan2(best.hy, best.hx)) % 360
  local s = best.s / best.w
  local v = best.v / best.w
  -- boost dull colours so they read on a dark card
  s = math.min(1, math.max(s, 0.45) * 1.15)
  v = math.min(1, math.max(v * 1.15, 0.8))
  local r, g, b = hsv2rgb(h, s, v)
  return r .. ',' .. g .. ',' .. b
end

-- ---------- border / bar ----------
local function pt(x, y, fx, fy)
  if fx then x = W - x end
  if fy then y = H - y end
  return fmt(x) .. ',' .. fmt(y)
end

-- Stroke centreline = card outline inset by i = STROKE/2, so its corner radius is r = R - i
-- (same centre as the card's own corner arc). Path starts at the top (or bottom) centre,
-- runs along the edge, round the corner and down (or up) the side to the vertical midpoint.
local function quadrant(d, fx, fy)
  local i = STROKE / 2
  local r = R - i
  local T = W / 2 - R
  local A = math.pi * r / 2
  local parts = { pt(W / 2, i, fx, fy) }
  local sweep = ((fx and 1 or 0) + (fy and 1 or 0)) % 2
  local seg = math.min(d, T)
  if seg > 0.01 then parts[#parts + 1] = 'LineTo ' .. pt(W / 2 + seg, i, fx, fy) end
  if d > T then
    local a = math.min(d - T, A)
    if a > 0.01 then
      local th = a / r
      local cx, cy = W - R, R
      parts[#parts + 1] = 'ArcTo ' .. pt(cx + r * math.sin(th), cy - r * math.cos(th), fx, fy)
        .. ',' .. string.format('%.3f', r) .. ',' .. string.format('%.3f', r) .. ',0,' .. sweep .. ',0'
    end
  end
  if d > T + A then
    local v = math.min(d - T - A, H / 2 - R)
    parts[#parts + 1] = 'LineTo ' .. pt(W - i, R + v, fx, fy)
  end
  return table.concat(parts, ' | ')
end

function PathLength()
  local i = STROKE / 2
  return (W / 2 - R) + math.pi * (R - i) / 2 + (H / 2 - R)
end

function BuildBorder(p)
  local L = PathLength()
  local d = math.max(0, math.min(1, p)) * L
  return {
    TR = quadrant(d, false, false),
    TL = quadrant(d, true, false),
    BR = quadrant(d, false, true),
    BL = quadrant(d, true, true),
  }, L
end

local function applyBorder(p)
  if p <= 0.0005 then
    SKIN:Bang('!HideMeter', 'MeterBorder')
    return
  end
  local q = BuildBorder(p)
  local style = ' | Fill Color 0,0,0,0 | StrokeWidth ' .. STROKE .. ' | Stroke Color ' .. accent
    .. ',255 | StrokeStartCap Round | StrokeEndCap Round | StrokeLineJoin Round'
  SKIN:Bang('!SetOption', 'MeterBorder', 'PTR', q.TR)
  SKIN:Bang('!SetOption', 'MeterBorder', 'PTL', q.TL)
  SKIN:Bang('!SetOption', 'MeterBorder', 'PBR', q.BR)
  SKIN:Bang('!SetOption', 'MeterBorder', 'PBL', q.BL)
  SKIN:Bang('!SetOption', 'MeterBorder', 'Shape', 'Path PTR' .. style)
  SKIN:Bang('!SetOption', 'MeterBorder', 'Shape2', 'Path PTL' .. style)
  SKIN:Bang('!SetOption', 'MeterBorder', 'Shape3', 'Path PBR' .. style)
  SKIN:Bang('!SetOption', 'MeterBorder', 'Shape4', 'Path PBL' .. style)
  SKIN:Bang('!ShowMeter', 'MeterBorder')
  SKIN:Bang('!UpdateMeter', 'MeterBorder')
  dbg('p=' .. fmt(p) .. ' TR=' .. q.TR)
end

-- ---------- cover ----------
local function coverPath()
  local t = SKIN:GetVariable('TestCover') or ''
  if t and t ~= '' then return t end
  local m = SKIN:GetMeasure('mCover')
  return m and m:GetStringValue() or ''
end

-- v4 design (fixes the skip-while-converting crash of v3):
--  * Three output slots (A, B, C). A job NEVER writes to the slot a meter is showing: it
--    takes the first slot that is not on screen. v3 flipped A/B on every job start, so a
--    superseded job (skip while ffmpeg ran) made the next job rewrite the visible files.
--  * One ffmpeg job at a time. A newer track supersedes the queued job and the result of
--    a run that was overtaken is thrown away (never shown).
--  * Nothing is shown unless the output PNGs are complete (PNG signature + IEND trailer,
--    colour file exactly 108 bytes) and no newer track is waiting.
--  * The change key has the cover's size plus a sampled fingerprint of its bytes, so a
--    favicon that is later replaced by the real cover (same path, even same size) re-runs.
--  * The snapshot of the cover is only used if its size matches what was fingerprinted.
local DEBOUNCE = 2       -- updates (500 ms) of stability before running, ~1 s
local MAX_TRIES = 4      -- 1 run + 3 retries
local WATCHDOG = 40      -- updates (~20 s) before a run that never reported back is abandoned
local SLOTS = { 'A', 'B', 'C' }
local shown = nil        -- slot index currently displayed by MeterBG / MeterCover (nil = none)
local run = nil          -- the job whose ffmpeg is running right now
local runSeenBusy = false
local runPolls = 0
local runAge = 0

local function fsize(path)
  local f = io.open(path, 'rb')
  if not f then return -1 end
  local n = f:seek('end') or -1
  f:close()
  return n
end

-- size plus a cheap sample of the bytes (start, middle, end). Never reads the whole file.
local function fingerprint(path)
  local f = io.open(path, 'rb')
  if not f then return -1, '' end
  local n = f:seek('end') or -1
  local h = 0
  if n > 0 then
    local offs = { 0, math.floor(n / 3), math.floor(n * 2 / 3), math.max(0, n - 64) }
    for _, o in ipairs(offs) do
      f:seek('set', o)
      local d = f:read(64)
      if d then
        for i = 1, #d do h = (h * 31 + d:byte(i)) % 2147483629 end
      end
    end
  end
  f:close()
  return n, tostring(h)
end

local function readAll(path)
  local f = io.open(path, 'rb')
  if not f then return nil end
  local d = f:read('*a')
  f:close()
  return d
end

local function validPng(path)
  local n = fsize(path)
  if n < 67 then return false end
  local f = io.open(path, 'rb')
  if not f then return false end
  local head = f:read(8)
  f:seek('set', n - 8)
  local tail = f:read(8)
  f:close()
  return head == '\137PNG\r\n\26\n' and tail == 'IEND\174B`\130'
end

local function copyFile(src, dst, expect)
  local data = readAll(src)
  if not data or #data == 0 then return false end
  if expect and expect > 0 and #data ~= expect then return false end   -- file changed under us
  local o = io.open(dst, 'wb')
  if not o then return false end
  o:write(data); o:close()
  return fsize(dst) == #data
end

local function pickSlot()
  for i = 1, #SLOTS do
    if i ~= shown then return i end
  end
  return 1
end

local function startJob()
  -- snapshot the cover so ffmpeg never reads a file WebNowPlaying may still be writing
  local snap = RES .. 'cover_src.png'
  if not copyFile(job.cover, snap, job.size) then
    dbg('snapshot failed or cover still changing ' .. tostring(job.cover))
    job.delay = 1
    job.tries = job.tries + 1
    if job.tries >= MAX_TRIES then appliedKey = job.key; job = nil end
    return
  end
  local si = pickSlot()
  local ab = SLOTS[si]
  local blur = 'cover_blur_' .. ab .. '.png'
  local sharp = 'cover_sharp_' .. ab .. '.png'
  local col = 'color_' .. ab .. '.raw'
  local bat = '@echo off\r\n"' .. FF .. '" -y -hide_banner -loglevel error -i "' .. snap:gsub('%%', '%%%%') .. '"'
    .. ' -filter_complex "' .. graph .. '"'
    .. ' -map [o1] -frames:v 1 -update 1 "' .. RES .. blur .. '.tmp.png"'
    .. ' -map [o2] -frames:v 1 -f rawvideo -pix_fmt rgb24 "' .. RES .. col .. '.tmp"'
    .. ' -map [o3] -frames:v 1 -update 1 "' .. RES .. sharp .. '.tmp.png"\r\n'
  local bf = io.open(RES .. 'run.bat', 'wb')
  if bf then bf:write(bat); bf:close() end
  run = { key = job.key, slot = si, blur = blur, sharp = sharp, col = col, job = job,
          tblur = blur .. '.tmp.png', tsharp = sharp .. '.tmp.png', tcol = col .. '.tmp' }
  runAge = 0
  runSeenBusy = false
  runPolls = 0
  running = true
  job.started = true
  dbg('run ' .. job.key .. ' slot=' .. ab .. ' shown=' .. tostring(shown and SLOTS[shown] or 'none'))
  SKIN:Bang('!SetOption', 'mRun', 'Parameter', RES .. 'run.bat')
  SKIN:Bang('!CommandMeasure', 'mRun', 'Run')
end

-- v5: ffmpeg writes *.tmp files. Once ffmpeg has exited and the output is validated, the
-- temps are renamed onto the slot's real names. The slot is never the one on screen
-- (pickSlot), and nothing deletes a file beforehand, so no meter ever sees a missing or
-- half-written image. If a rename fails the result is treated as incomplete and retried.
-- Lua's os.rename cannot replace an existing file on Windows, so the validated temp is
-- copied over the slot file (the slot is not on screen).
local function copyInto(src, dst)
  local data = readAll(src)
  if not data or #data == 0 then return false end
  local o = io.open(dst, 'wb')
  if not o then return false end
  o:write(data); o:close()
  return fsize(dst) == #data
end

function publish(r)
  local okB = copyInto(RES .. r.tblur, RES .. r.blur)
  local okS = copyInto(RES .. r.tsharp, RES .. r.sharp)
  local okC = copyInto(RES .. r.tcol, RES .. r.col)
  if not (okB and okS and okC) then dbg('publish copy failed'); return false end
  return validPng(RES .. r.blur) and validPng(RES .. r.sharp) and fsize(RES .. r.col) == 108
end

function Finished()
  local r = run
  run = nil
  running = false
  if r then
    local colOk = fsize(RES .. r.tcol) == 108
    local ok = colOk and validPng(RES .. r.tblur) and validPng(RES .. r.tsharp)
    if ok then ok = publish(r) end
    if job == r.job then
      -- nothing newer is waiting: this result is current
      if ok then
        local data = readAll(RES .. r.col)
        accent = (data and PickColour(data)) or SELF:GetOption('Accent', '58,226,206')
        SKIN:Bang('!SetOption', 'MeterBG', 'ImageName', RES .. r.blur)
        SKIN:Bang('!ShowMeter', 'MeterBG')
        SKIN:Bang('!SetOption', 'MeterCover', 'ImageName', RES .. r.sharp)
        shown = r.slot
        appliedKey = r.key
        job = nil
        SKIN:Bang('!UpdateMeter', 'MeterBG')
        SKIN:Bang('!UpdateMeter', 'MeterCover')
        dbg('done accent=' .. accent .. ' slot=' .. SLOTS[r.slot])
      else
        r.job.tries = r.job.tries + 1
        dbg('ffmpeg output incomplete, try ' .. r.job.tries)
        r.job.started = false
        if r.job.tries >= MAX_TRIES then appliedKey = r.key; job = nil
        else r.job.delay = 2 end
      end
    else
      -- a newer track (or a revert to the shown one) arrived while ffmpeg ran: drop this result
      dbg('discarded superseded result for ' .. r.key .. ' (queued=' .. tostring(job and job.key or 'none') .. ')')
    end
  end
  lastP = -1
  SKIN:Bang('!Redraw')
end

-- v5: the skin no longer uses RunCommand's FinishAction (a bang into Lua that can arrive
-- while the skin is being refreshed/unloaded). Completion is polled here on every 500 ms
-- Update from mRun's state: -1 not run yet, 0 running, 1 ok, >1 error.
local function pollRun()
  if not running or not run then return end
  local st = SKIN:GetMeasure('mRun'):GetValue()
  runPolls = runPolls + 1
  if st == 0 then runSeenBusy = true; return end
  if st == -1 and not runSeenBusy and runPolls < 4 then return end   -- not started yet
  dbg('ffmpeg finished (mRun=' .. tostring(st) .. ')')
  Finished()
end

-- called every update: detect changes in title / artist / cover path / cover file contents
local function checkCover()
  local cover = coverPath()
  local title = SKIN:GetMeasure('mTitle'):GetStringValue()
  local artist = SKIN:GetMeasure('mArtist'):GetStringValue()
  local size, fp = -1, ''
  if cover ~= '' then size, fp = fingerprint(cover) end
  local key = title .. '\1' .. artist .. '\1' .. cover .. '\1' .. tostring(size) .. '\1' .. fp
  if running then
    runAge = runAge + 1
    if runAge >= WATCHDOG then
      dbg('watchdog: run never reported back, abandoning')
      run = nil; running = false
      if job then job.started = false end
    end
  end
  if key ~= seenKey then
    seenKey = key
    stable = 0
    if key ~= appliedKey and not (run and run.key == key) then
      job = { key = key, cover = cover, size = size, tries = 0, delay = 0, started = false }
    elseif run and run.key == key then
      job = run.job            -- reverted to the key that is already converting: keep it
    else
      job = nil
    end
    return
  end
  stable = stable + 1
  if job and not running and stable >= DEBOUNCE then
    if (job.delay or 0) > 0 then job.delay = job.delay - 1; return end
    startJob()
  end
end

-- ---------- idle fade ----------
local function applyAlpha(a)
  a = math.floor(a + 0.5)
  if a == curA then return end
  curA = a
  SKIN:Bang('!SetTransparency', tostring(a))
end

local function applyArt(a)
  a = math.floor(a + 0.5)
  if a == artA then return end
  artA = a
  SKIN:Bang('!SetOption', 'MeterBG', 'ImageAlpha', tostring(a))
  SKIN:Bang('!SetOption', 'MeterCover', 'ImageAlpha', tostring(a))
  local pa = math.floor(120 * a / 255 + 0.5)
  SKIN:Bang('!SetOption', 'MeterCoverPlaceholder', 'Shape',
    'Rectangle 0,0,' .. fmt(CS) .. ',' .. fmt(CS) .. ',' .. fmt(CR) .. ' | Fill Color 30,32,40,' .. pa .. ' | StrokeWidth 0')
  SKIN:Bang('!UpdateMeter', 'MeterBG')
  SKIN:Bang('!UpdateMeter', 'MeterCover')
  SKIN:Bang('!UpdateMeter', 'MeterCoverPlaceholder')
end

local function setTextBlank(b)
  if b == textBlank then return end
  textBlank = b
  local t = b and '' or '%1'
  SKIN:Bang('!SetOption', 'MeterTitle', 'Text', t)
  SKIN:Bang('!SetOption', 'MeterArtist', 'Text', t)
  SKIN:Bang('!UpdateMeter', 'MeterTitle')
  SKIN:Bang('!UpdateMeter', 'MeterArtist')
end

-- called by the ActionTimer measure mFade every 33 ms while a fade is running
function FadeStep()
  if not fading then return end
  step = step + 1
  local t = math.min(1, step / FADE_STEPS)
  local e = t * t * (3 - 2 * t)              -- smoothstep ease in/out
  applyAlpha(fromA + (toA - fromA) * e)
  applyArt(artFrom + (artTo - artFrom) * e)
  if t >= 1 then fading = false end
end

local function fadeTo(target)
  local artTarget = (target == 255) and 255 or 0
  if curA == nil then          -- first run: no animation, just start in the right state
    toA = target
    artTo = artTarget
    applyAlpha(target)
    applyArt(artTarget)
    return
  end
  if target == toA and (fading or curA == target) then return end
  toA = target
  fromA = curA
  artTo = artTarget
  artFrom = artA or 255
  step = 0
  fading = true
  SKIN:Bang('!CommandMeasure', 'mFade', 'Stop 1')
  SKIN:Bang('!CommandMeasure', 'mFade', 'Execute 1')
end

-- ---------- main ----------
local function setActive(a)
  if a == shownActive then return end
  local first = (shownActive == nil)
  shownActive = a
  if a then
    SKIN:Bang('!ShowMeterGroup', 'Playing')
    lastP = -1
    setTextBlank(false)
    fadeTo(255)
  else
    -- card fades to 20%; the art fades all the way out and the text is blanked
    setTextBlank(true)
    fadeTo(IDLE_A)
  end
  if first or a then SKIN:Bang('!Redraw') end
end

function Update()
  local test = SKIN:GetVariable('TestCover') or ''
  local title = SKIN:GetMeasure('mTitle'):GetStringValue()
  local status = SKIN:GetMeasure('mStatus'):GetValue()
  local state = SKIN:GetMeasure('mState'):GetValue()
  -- idle = no player, stopped, or no title. Paused (state 2) still counts as playing.
  local active = (test ~= '') or (status ~= 0 and state ~= 0 and title ~= '' and title ~= '0')
  setActive(active)
  pollRun()          -- also while idle, so a finished ffmpeg run is never left hanging
  if not active then return 0 end

  checkCover()

  local dur = SKIN:GetMeasure('mDuration'):GetValue()
  local pos = SKIN:GetMeasure('mPosition'):GetValue()
  local p = 0
  if dur and dur > 0 then p = pos / dur end
  local tp = SKIN:GetVariable('TestProgress') or ''
  if tp ~= '' then p = tonumber(tp) or p end
  p = math.max(0, math.min(1, p))
  if math.abs(p - lastP) >= 0.001 or lastP < 0 then
    lastP = p
    applyBorder(p)
    SKIN:Bang('!Redraw')
  end
  return p
end
