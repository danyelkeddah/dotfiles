-- Sessionizer: pick a project and go to its session, creating it on first use.
-- Projects are ~/dev/<org>/<project>, plus the directories in `extra`.

local home = os.getenv('HOME')
local extra = { home .. '/.dotfiles', home .. '/brain' }

-- Each project as { path, label }.
local function projects()
    local argv = { 'find', home .. '/dev', '-mindepth', '2', '-maxdepth', '2', '-type', 'd' }
    local found, list = rex.exec(argv), {}
    for path in found.stdout:gmatch('[^\n]+') do
        -- the label keeps the org, because two orgs can have a project of the same name
        list[#list + 1] = { path = path, label = path:sub(#home + 6) }
    end
    table.sort(list, function(a, b)
        return a.label < b.label
    end)
    for _, path in ipairs(extra) do
        if rex.exec({ 'test', '-d', path }).ok then
            list[#list + 1] = { path = path, label = path:match('[^/]+$') }
        end
    end
    return list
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
        local items, labels = {}, {}
        for _, project in ipairs(projects()) do
            items[#items + 1] = { id = project.path, title = project.label }
            labels[project.path] = project.label
        end
        local path = rex.ui.pick({ title = 'Open project', items = items })
        if not path then
            return
        end
        rex.client.queue('session.select', { session_id = session(labels[path], path) })
    end,
})
