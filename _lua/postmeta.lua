-- postmeta.lua
--
-- Adds a Gwern-style one-line metadata strip under the title block of any
-- page that has a `date`, e.g.
--
--     2026-09-01–2026-11-30  •  finished
--
-- Created date comes from `date:`; the end of the range from `date-modified:`
-- (omitted when absent or equal to `date`); the status from `status:`.
-- Quarto's own "Published / Modified" block is hidden in style.css.

local months = {
  January = 1, February = 2, March = 3, April = 4, May = 5, June = 6,
  July = 7, August = 8, September = 9, October = 10, November = 11,
  December = 12,
}

local thai_months = {
  ["มกราคม"] = 1, ["กุมภาพันธ์"] = 2, ["มีนาคม"] = 3, ["เมษายน"] = 4,
  ["พฤษภาคม"] = 5, ["มิถุนายน"] = 6, ["กรกฎาคม"] = 7, ["สิงหาคม"] = 8,
  ["กันยายน"] = 9, ["ตุลาคม"] = 10, ["พฤศจิกายน"] = 11, ["ธันวาคม"] = 12,
}

-- Normalise "2026-11-30", "November 30, 2026" or Thai "1 สิงหาคม 2560"
-- (Quarto formats dates in the page language, with Buddhist-era years on
-- lang: th pages) to ISO "2026-11-30".
local function iso(s)
  s = s:gsub("^%s+", "")
  s = s:gsub("%s+$", "")
  local y, m, d = s:match("^(%d%d%d%d)-(%d%d)-(%d%d)")
  if y then return y .. "-" .. m .. "-" .. d end
  local mon, day, year = s:match("^(%a+)%s+(%d+),%s*(%d%d%d%d)$")
  if mon and months[mon] then
    return string.format("%04d-%02d-%02d", tonumber(year), months[mon], tonumber(day))
  end
  local d2, mon2, y2 = s:match("^(%d+)%s+(%S+)%s+(%d%d%d%d)$")
  if d2 then
    local m2 = thai_months[mon2] or months[mon2]
    if m2 then
      local yy = tonumber(y2)
      if yy >= 2400 then yy = yy - 543 end
      return string.format("%04d-%02d-%02d", yy, m2, tonumber(d2))
    end
  end
  return nil
end

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function Pandoc(doc)
  if not FORMAT:match("html") then return nil end
  local meta = doc.meta
  if not meta.date then return nil end

  local created = iso(pandoc.utils.stringify(meta.date))
  if not created then return nil end

  local dates = created
  if meta["date-modified"] then
    local modified = iso(pandoc.utils.stringify(meta["date-modified"]))
    if modified and modified ~= created then
      dates = created .. "\u{2013}" .. modified
    end
  end

  local parts = { '<span class="post-meta-dates">' .. esc(dates) .. '</span>' }
  if meta.status then
    local status = pandoc.utils.stringify(meta.status)
    if status ~= "" then
      parts[#parts + 1] = '<span class="post-meta-status">' .. esc(status) .. '</span>'
    end
  end

  table.insert(doc.blocks, 1,
    pandoc.RawBlock("html", '<p class="post-meta">' .. table.concat(parts) .. '</p>'))
  return doc
end
