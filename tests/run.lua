-- Run from the repository root:
--   nvim --headless -u NONE -l tests/run.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
vim.opt.runtimepath:prepend(root)

local nota = require("nota")
local create = require("nota.create")
local search = require("nota.search")

local failures = 0

local function ok(name, cond)
	if cond then
		print("ok - " .. name)
	else
		print("FAIL - " .. name)
		failures = failures + 1
	end
end

local function eq(name, actual, expected)
	ok(name .. " (expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual) .. ")", actual == expected)
end

local function fresh_notes()
	local dir = vim.fn.tempname()
	vim.fn.delete(dir, "rf")
	return dir
end

local when = os.time({ year = 2020, month = 1, day = 1, hour = 12, min = 0, sec = 0 })

-- Separator is treated literally rather than as a Lua pattern.
do
	local notes = fresh_notes()
	nota.setup({ notes_path = notes, date_format = "%Y-%m-%d", separator = "-" })
	create.create("hello world", when)
	local files = vim.fn.globpath(notes, "**/*.md", false, true)
	eq("separator '-' creates one note", #files, 1)
	ok("separator '-' keeps subject letters", files[1] ~= nil and files[1]:match("hello%-world%.md$") ~= nil)
end

-- Any date_format works, and the Date field matches the requested date.
for _, case in ipairs({
	{ fmt = "%Y-%m-%d", file = "2020-01-01-note.md", date = "2020-01-01" },
	{ fmt = "%d-%m-%Y", file = "01-01-2020-note.md", date = "01-01-2020" },
	{ fmt = "%Y/%m/%d", file = "2020-01-01-note.md", date = "2020/01/01" },
}) do
	local notes = fresh_notes()
	nota.setup({ notes_path = notes, date_format = case.fmt, separator = "_" })
	create.create("note", when)
	local path = notes .. "/2020/01/01/" .. case.file
	eq("date_format " .. case.fmt .. " uses year/month/day dirs", vim.fn.filereadable(path), 1)
	eq("date_format " .. case.fmt .. " sets Date field", vim.fn.readfile(path)[2], "Date: " .. case.date)
end

-- Trailing slashes in notes_path are normalized before search builds paths.
do
	local notes = fresh_notes() .. "/"
	nota.setup({ notes_path = notes, date_format = "%Y-%m-%d", separator = "_" })
	eq("notes_path is normalized", nota.config.notes_path, notes:gsub("/+$", ""))
	create.create("first", when)
	create.create("second", when)

	local items
	local original_select = vim.ui.select
	vim.ui.select = function(list, _, cb)
		items = list
		cb(nil)
	end
	search.open()
	vim.ui.select = original_select

	ok("search lists relative paths", items ~= nil and items[1] ~= nil and items[1]:match("^2020/01/01/") ~= nil)
end

if failures > 0 then
	print(("%d test(s) failed"):format(failures))
	os.exit(1)
end
print("all tests passed")
os.exit(0)
