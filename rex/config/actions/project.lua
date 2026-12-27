-- Sessionizer: pick a project and go to its session, creating it on first use.
-- Projects are ~/dev/<org>/<project>, plus the directories in `extra`.
--
-- Everything here goes through the focused terminal and its server, never
-- through this machine directly, so on a remote session it lists that
-- machine's projects and creates the session there.

local extra = { '~/.dotfiles', '~/brain' }

-- A directory as the focused terminal's machine sees it: its absolute path and subdirectory names.
local function list(path)
    local dir = rex.block.call('com.superlogical.terminal', 'list_dir', { path = path })
    if not dir or dir.status ~= 'ok' then
        return nil, {}
    end
    local names = {}
    for _, entry in ipairs(dir.entries) do
        if entry.name:sub(1, 1) ~= '.' then
            names[#names + 1] = entry.name
        end
    end
    table.sort(names)
    return dir.path, names
end

-- Each project as { id = path, title = label }, which is what the picker takes.
local function projects()
    local items = {}
    local dev, orgs = list('~/dev')
    for _, org in ipairs(orgs) do
        local _, names = list(dev .. '/' .. org)
        for _, name in ipairs(names) do
            -- the label keeps the org, because two orgs can have a project of the same name
            items[#items + 1] = { id = dev .. '/' .. org .. '/' .. name, title = org .. '/' .. name }
        end
    end
    for _, dir in ipairs(extra) do
        local path = list(dir)
        if path then
            items[#items + 1] = { id = path, title = path:match('[^/]+$') }
        end
    end
    return items
end

-- The ID of the session with this label, created with a shell in `cwd` if there is none.
local function session(label, cwd)
    for _, s in ipairs(rex.call('session.list', {}).sessions) do
        if s.label == label then
            return s.session_id
        end
    end
    local shell = { flavor = 'com.superlogical.terminal.shell', options = { cwd = cwd } }
    return rex.call('session.create', {
        label = label,
        initial_windows = { { layout = rex.layout.block(shell) } },
    }).session_id
end

rex.action({
    name = 'project',
    title = 'Open Project…',
    run = function()
        local items, labels = projects(), {}
        for _, item in ipairs(items) do
            labels[item.id] = item.title
        end
        local path = rex.ui.pick({ title = 'Open project', items = items })
        if not path then
            return
        end
        rex.client.queue('session.select', { session_id = session(labels[path], path) })
    end,
})
