local mip = ThreeKlient.mip
if mip.resetCapture then mip.resetCapture() end
local marker = "#K%"
local headerSize = 14
local fragmentLimit = 16
local fragmentTimeout = 1
local pending, pendingTimer

local function clearPending()
  pending = nil
  if pendingTimer then
    killTimer(pendingTimer)
    pendingTimer = nil
  end
end

mip.resetCapture = clearPending

local function inspectHeader(text)
  local prefix = marker .. mip.sessionCode
  if text:sub(1, math.min(#text, #prefix)) ~= prefix:sub(1, #text) then
    return
  end
  local countField = text:sub(9, 11)
  local length = tonumber(countField)
  local code = text:sub(12, 14)
  if not countField:match("^%d*$") or not code:match("^[A-Z]*$")
      or (#countField == 3 and length < 3) then
    return
  end
  if #text < headerSize then return nil, nil, true end
  return code, 11 + length
end

local function isRoomMetadata(code, payload)
  if code ~= "HAA" and code ~= "HAB" then return false end
  local kind, actions = payload:match("^([^~]+)~[^~]+~[^~]*~([^~]+)$")
  local knownKind = (code == "HAA" and (kind == "npc" or kind == "item" or kind == "player"))
    or (code == "HAB" and kind == "noun")
  return knownKind and actions:match("#N%s*$")
end

local function visibleFrameEnd(text, first, last, code, nextHeader)
  local boundary = nextHeader and nextHeader - 1 or #text
  if boundary >= last then return last end

  if code == "HAA" or code == "HAB" then
    -- Mudlet can strip ANSI bytes before the trigger sees the line.
    if isRoomMetadata(code, text:sub(first + headerSize, boundary)) then return boundary end
  elseif code == "CAA" and boundary == last - 1 then
    -- A complete Slime Event message has been seen one byte short on screen.
    local payload = text:sub(first + headerSize, boundary)
    if payload:match("^slime chat~Slime Chat~[^~]+~%[Slime Event%]%s.+[.!?]%s*$") then
      return boundary
    end
  end
  return last
end

local function holdFragment(text, parts)
  if not pending then
    pendingTimer = tempTimer(fragmentTimeout, function()
      pendingTimer = nil
      pending = nil
    end)
  end
  pending = {text = text, parts = parts}
end

local function fragment(row, first, last)
  return {row = row, first = first, last = last}
end

-- Spellbound observed party chat with newlines outside the declared byte count.
-- Restore those boundaries only in the message body, after the MIP fields.
local function partyPayload(payload, earlier)
  if not earlier or payload:sub(1, 12) ~= "ptell~Party~" then return payload end
  local bodyStart = payload:find("~", 13, true)
  if not bodyStart then return payload end
  local parts, offset, first = {}, -headerSize, 1
  for _, part in ipairs(earlier) do
    offset = offset + part.last - part.first + 1
    if offset >= bodyStart then
      parts[#parts + 1] = payload:sub(first, offset)
      first = offset + 1
    end
  end
  parts[#parts + 1] = payload:sub(first)
  return table.concat(parts, "\n")
end

-- Select by literal occurrence so offsets remain correct with multibyte text.
local function erase(part, text)
  if part.last < part.first then return true end
  local needle = text:sub(part.first, part.last)
  local occurrence, searchFrom = 1, 1
  while true do
    local first, last = text:find(needle, searchFrom, true)
    if not first or first > part.first then return false end
    if first == part.first then break end
    occurrence = occurrence + 1
    searchFrom = last + 1
  end
  if selectString(needle, occurrence) < 0 then return false end
  replace("")
  return true
end

local function hideFrames(row, currentParts, earlier)
  if earlier then
    for _, part in ipairs(earlier) do
      local old = part.row
      if moveCursor(0, old.number) and getCurrentLine() == old.text then
        erase(part, old.text)
      end
    end
    if not moveCursor(0, row.number) or getCurrentLine() ~= row.text then
      deselect()
      return
    end
    deselect()
  end

  if #currentParts == 0 then return end
  local covered = 0
  for _, part in ipairs(currentParts) do
    covered = covered + part.last - part.first + 1
  end
  if covered == #row.text then
    deleteLine()
    row.text = ""
  else
    for i = #currentParts, 1, -1 do
      local part = currentParts[i]
      if erase(part, row.text) then
        row.text = row.text:sub(1, part.first - 1) .. row.text:sub(part.last + 1)
      end
    end
    deselect()
  end
end

function mip.readMIP()
  if not mip.sessionCode then return end
  local text = getCurrentLine()
  if not pending and not text:find(marker, 1, true) and not text:match("#K?$") then return end

  local row = {number = getLineNumber(), text = text}
  local frames, currentParts = {}, {}
  local earlier, tail

  local function accept(code, payload, first, last, priorParts, endsAtFrameBoundary)
    if code == "CAA" then payload = partyPayload(payload, priorParts) end
    local apply, data = mip.prepareFrame(code, payload)
    if apply then
      frames[#frames + 1] = {apply = apply, data = data}
    elseif priorParts and not endsAtFrameBoundary and not isRoomMetadata(code, payload) then
      -- An ignored frame has no decoded fields to help verify a continuation.
      return false
    end
    currentParts[#currentParts + 1] = fragment(row, first, last)
    if priorParts then earlier = priorParts end
    return true
  end

  local prefix = marker .. mip.sessionCode
  local searchFrom = 1
  if pending and text:match("^>%s*$") then clearPending() end
  if pending then
    local combined = pending.text .. text
    local code, last, partial = inspectHeader(combined)
    local resync = combined:find(prefix, 2, true)
    if last then last = visibleFrameEnd(combined, 1, last, code, resync) end
    local interrupted = resync and (not last or resync <= last)
    local incomplete = partial or (last and last > #combined)
    if not interrupted and incomplete and #pending.parts < fragmentLimit - 1 then
      pending.parts[#pending.parts + 1] = fragment(row, 1, #text)
      holdFragment(combined, pending.parts)
      return
    elseif not interrupted and not incomplete and code then
      local consumed = last - #pending.text
      local payload = combined:sub(headerSize + 1, last)
      local suffix = text:sub(consumed + 1)
      -- A continuation that ends inside ordinary text is ambiguous for free-text frames.
      local endsAtFrameBoundary = suffix == "" or suffix:sub(1, 3) == marker
      local atBoundary = endsAtFrameBoundary or suffix:match("^%s")
      local clock = code == "AAC" or code == "AAF"
      if (clock and payload:match("^%d+:%d%d$")) or (not clock and (code == "FFF" or atBoundary)) then
        if accept(code, payload, 1, consumed, pending.parts, endsAtFrameBoundary) then
          searchFrom = consumed + 1
        end
      end
    end
    clearPending()
  end

  while searchFrom <= #text do
    local first = text:find(marker, searchFrom, true)
    if not first then
      local suffixStart = text:find("#K?$", searchFrom)
      if suffixStart then tail = text:sub(suffixStart) end
      break
    end
    local code, size, partial = inspectHeader(text:sub(first))
    searchFrom = first + #marker
    local last = size and first + size - 1
    local resync
    if code == "HAA" or code == "HAB" or code == "CAA" or partial or (last and last > #text) then
      resync = text:find(prefix, searchFrom, true)
    end
    if last then last = visibleFrameEnd(text, first, last, code, resync) end
    if partial or (last and last > #text) then
      if not resync then
        tail = text:sub(first)
        break
      end
    elseif code then
      accept(code, text:sub(first + headerSize, last), first, last)
      searchFrom = last + 1
    end
  end

  hideFrames(row, currentParts, earlier)
  if tail and row.text:sub(-#tail) == tail then
    holdFragment(tail, {fragment(row, #row.text - #tail + 1, #row.text)})
  end
  for _, frame in ipairs(frames) do frame.apply(frame.data) end
end
