-- Rex reads this file and nothing else, so everything is required from here.
-- Modules are found next to it: require('actions.project') is actions/project.lua.
--
--   actions/    one file per action; requiring it defines the action
--   keymap.lua  every key binding

require('actions.project')

require('keymap')
