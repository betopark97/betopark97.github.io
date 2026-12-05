-- Obsidian's markdown dialect, which q2's qmd reader does not offer as
-- reader extensions (Quarto 1 got it from pandoc's
-- `markdown+hard_line_breaks+autolink_bare_uris`):
--   * a single newline is a line break, not a space;
--   * a bare http(s) URL in prose is a link.
-- Consequence for authors is unchanged: never soft-wrap prose.

-- Trailing characters that end a sentence rather than the URL, as in
-- pandoc's autolink_bare_uris. A `)` is kept only if the URL opened one.
local function split_url(s)
  local url, tail = s, ""
  while #url > 0 do
    local c = url:sub(-1)
    local strip = c:match("[%.,;:!%?'\"%]]")
    if c == ")" then
      local _, opens = url:gsub("%(", "")
      local _, closes = url:gsub("%)", "")
      strip = closes > opens
    end
    if not strip then break end
    tail = c .. tail
    url = url:sub(1, -2)
  end
  return url, tail
end

local function autolink(el)
  local lead, rest = el.text:match("^([%(%[\"'<]*)(https?://%S+)$")
  if not rest then return nil end
  local url, tail = split_url(rest)
  if url:match("^https?://$") then return nil end
  local out = pandoc.List()
  if lead ~= "" then out:insert(pandoc.Str(lead)) end
  out:insert(pandoc.Link(pandoc.Str(url), url, "", pandoc.Attr("", { "uri" })))
  if tail ~= "" then out:insert(pandoc.Str(tail)) end
  return out
end

-- Two passes: q2's walk ignores pandoc's `return el, false`, so the URL
-- text of an existing link is autolinked too, and the second pass unwraps
-- any link that ended up inside another.
function Pandoc(doc)
  doc = doc:walk({
    SoftBreak = function() return pandoc.LineBreak() end,
    Str = autolink,
  })
  return doc:walk({
    Link = function(el)
      el.content = el.content:walk({ Link = function(inner) return inner.content end })
      return el
    end,
  })
end
