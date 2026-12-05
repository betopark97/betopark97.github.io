-- Builds the blog post cards and the notes gallery from the resolved listing
-- items q2 publishes at meta.listings.<id> (`type: metadata` listings render
-- nothing themselves). Lua, not a doctemplate, because the blog's filter pills
-- need the category set and per-category counts, which a template cannot
-- compute. Links are pandoc.Link so q2 rewrites .md paths to .html.

local function span(cls, content)
  return pandoc.Span(content, pandoc.Attr("", { cls }))
end

local function card_block(link)
  -- Plain, not Para: the card must be the list's direct child, not a <p>'s.
  return pandoc.Plain({ link })
end

local function blog(items)
  local counts, cats = {}, pandoc.List()
  for _, it in ipairs(items) do
    for _, c in ipairs(it.categories) do
      if not counts[c] then cats:insert(c) end
      counts[c] = (counts[c] or 0) + 1
    end
  end
  table.sort(cats)

  local blocks = pandoc.List()
  if #cats > 0 then
    local function pill(cat, label, n, active)
      return '<button type="button" class="post-filter-pill' .. (active and ' is-active' or '') ..
        '" data-cat="' .. cat .. '">' .. label .. ' <span class="post-filter-count">' .. n .. '</span></button>'
    end
    local html = { '<div class="post-filter" role="group" aria-label="Filter posts by category">',
      pill("*", "All", #items, true) }
    for _, c in ipairs(cats) do table.insert(html, pill(c, c, counts[c], false)) end
    table.insert(html, '</div>')
    blocks:insert(pandoc.RawBlock("html", table.concat(html, "\n")))
  end

  local cards = pandoc.List()
  for _, it in ipairs(items) do
    local meta = pandoc.List()
    if it.date then meta:insert(span("post-card-date", { pandoc.Str(it.date) })) end
    if it["reading-time"] then meta:insert(span("post-card-read", { pandoc.Str(it["reading-time"]) })) end
    local body = pandoc.List({ span("post-card-meta", meta), span("post-card-title", it.title) })
    if it.description then body:insert(span("post-card-desc", it.description)) end
    if #it.categories > 0 then
      local chips = pandoc.List()
      for _, c in ipairs(it.categories) do chips:insert(span("post-card-cat", { pandoc.Str(c) })) end
      body:insert(span("post-card-cats", chips))
    end
    cards:insert(card_block(pandoc.Link(body, it.path, "",
      pandoc.Attr("", { "post-card" }, { ["data-cats"] = "|" .. table.concat(it.categories, "|") .. "|" }))))
  end
  blocks:insert(pandoc.Div(cards, pandoc.Attr("", { "post-list" })))
  return blocks
end

local function gallery(items)
  local cards = pandoc.List()
  for _, it in ipairs(items) do
    local title = pandoc.List()
    local icon = it.extra and it.extra.icon and pandoc.utils.stringify(it.extra.icon)
    if icon and icon ~= "" then
      -- A bare name is a Bootstrap icon; a prefixed one is an Iconify id.
      if not icon:find(":") then icon = "bi:" .. icon end
      title:insert(pandoc.Span({}, pandoc.Attr("", { "gallery-card-icon" }, { ["data-icon"] = icon, ["aria-hidden"] = "true" })))
      title:insert(pandoc.Space())
    end
    title:extend(it.title)
    local body = pandoc.List({ span("gallery-card-title", title) })
    if it.description then body:insert(span("gallery-card-desc", it.description)) end
    cards:insert(card_block(pandoc.Link(body, it.path, "", pandoc.Attr("", { "gallery-card" }))))
  end
  return pandoc.List({ pandoc.Div(cards, pandoc.Attr("", { "gallery-grid" })) })
end

local builders = { ["blog-posts"] = blog, ["notes-categories"] = gallery }

function Pandoc(doc)
  local listings = doc.meta.listings
  if not listings then return nil end
  return doc:walk({
    Div = function(el)
      local build = builders[el.identifier]
      local l = build and listings[el.identifier]
      if not l then return nil end
      el.content = build(l.items)
      el.classes:insert("quarto-listing")
      return el
    end,
  })
end
