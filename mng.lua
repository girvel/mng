--- The main module
---
--- Contains universal functionality, s.a. essential functions, managing packages, files, services

local ffi = require("ffi")
local cli = require("mng.lib.cli")
local tablex = require("mng.lib.tablex")
local stringx = require("mng.lib.stringx")


local mng = {}

----------------------------------------------------------------------------------------------------
--- [SECTION] Internal tools
----------------------------------------------------------------------------------------------------

local request_yes = function(phrase, yes_is_default)
  io.write("\n"..phrase)
  if yes_is_default then
    io.write(" [Y/n] ")
  else
    io.write(" [y/N] ")
  end
  local response = io.read("*l"):lower()
  if yes_is_default then
    return response == "n" or response == "no"
  else
    return response == "y" or response == "yes"
  end
end

--- In path/to/file.txt or path/to/folder/ returns path/to
--- @param path string
--- @return string?
local dir_base = function(path)
  return path:match("^(.*)/[^/]+$")
end

--- In path/to/file.txt or path/to/folder/ returns file.txt and folder
--- @param path string
--- @return string
local dir_head = function(path)
  return path:match("([^/]+)/*$")
end

local run_at_finish = {}  -- TODO rename, expose as advanced

----------------------------------------------------------------------------------------------------
--- [SECTION] Essentials
----------------------------------------------------------------------------------------------------
--- Essential functions you need to know before starting
----------------------------------------------------------------------------------------------------

--- Should be called in the beginning of the configuration file
---
--- Ensures that the $USER is root, parses CLI args
--- @param ... string CLI args; pass `...` here
mng.start = function(...)
  if os.getenv("USER") ~= "root" then
    error("Expected $USER to be root; please run with sudo.")
  end

  local args = {...}
  cli.define("sudo luajit init.lua", "mng is a tool for centralized imperative Void Linux configuration")

  mng.cli_args = {
    module = cli.option(
      args, "-m --module",
      "Run only the given module"
    ),
    clean = cli.flag(
      args, "-c --clean",
      "Clean the garbage, s.a. redundant packages & services (asks permission)"
    ),
    light = cli.flag(
      args, "-l --light",
      "Allows not to run performance-heavy code marked with `if not mng.cli_args.light`"
    ),
    no_sync = cli.flag(args, "-S --no-sync", "Do not sync with remote repository"),
    verbose = cli.flag(args, "-v --verbose", nil),
    offline = cli.flag(args, "-o --offline", "Do not use network"),
  }

  if mng.cli_args.module and mng.cli_args.clean then
    print("[ERR] --module and --clean are incompatible")
    os.exit(1)
  end

  if cli.flag(args, "-h --help", "Display help") then
    cli.help()
    os.exit(0)
  end
  cli.check_remainder(args)
end

--- Should be called in the end of the configuration file
---
--- Runs finalizers, s.a. cleaning with --clean
mng.finish = function()
  for sub in pairs(run_at_finish) do
    sub()
  end
  os.exit(mng.exit_code)
end

----------------------------------------------------------------------------------------------------
--- [SECTION] Core functionality
----------------------------------------------------------------------------------------------------
--- Functions representing core features of mng: managing packages, services, files
----------------------------------------------------------------------------------------------------

local all_packages = {
  ["LuaJIT"] = true,
  ["base-system"] = true,
  ["grub-x86_64-efi"] = true,
  ["linux-headers"] = true,
  ["linux6.12"] = true,
}

local builtin_packages = {
  ["base-system"] = true,
  ["grub-x86_64-efi"] = true,
  ["linux-headers"] = true,
  ["linux6.12"] = true,
}

local clean_packages = function()
  print("[CLN] Packages")

  local manual_packages_raw = stringx.split(stringx.strip(mng.cmd_read("xbps-query -m")), "\n")
  local redundant_packages = {}
  local manual_packages = {}
  for _, pkg in ipairs(manual_packages_raw) do
    local name = pkg:match("^(.*)-[^-]+")
    manual_packages[name] = true
    if not all_packages[name] then
      table.insert(redundant_packages, name)
    end
  end

  local unmarked_packages = {}
  for pkg in pairs(all_packages) do
    if not manual_packages[pkg] and not builtin_packages[pkg] then
      table.insert(unmarked_packages, pkg)
    end
  end

  if #unmarked_packages > 0 then
    print("Found packages not marked as manual:")
    for _, pkg in ipairs(unmarked_packages) do
      print("- "..pkg)
    end

    mng.cmd("xbps-pkgdb -m manual "..stringx.join(unmarked_packages, " "))
  end

  if #redundant_packages > 0 then
    print("Found redundant packages:")
    for _, pkg in ipairs(redundant_packages) do
      print("- "..pkg)
    end

    mng.cmd("xbps-pkgdb -m auto "..stringx.join(redundant_packages, " "))
  end

  mng.cmd("xbps-remove -o")
end

--- Ensures that the listed packages are installed
--- @param packages string space-separated list of packages
--- @return boolean was_updated
mng.package = function(packages)
  if mng.cli_args.clean then
    run_at_finish[clean_packages] = true
  end

  local was_updated = false
  for _, pkg in ipairs(stringx.tokenize(packages)) do
    if mng.cli_args.clean then
      all_packages[pkg] = true
    end

    if not mng.package_is_installed(pkg) then
      was_updated = true
      mng.package_install(pkg)  -- TODO install in bulk?
    end
  end

  return was_updated
end

local service_state = {
  ["agetty-tty1"] = true,
  ["agetty-tty2"] = true,
  ["agetty-tty3"] = true,
  ["agetty-tty4"] = true,
  ["agetty-tty5"] = true,
  ["agetty-tty6"] = true,
  ["dhcpcd"] = true,
  ["wpa_supplicant"] = true,
}

local clean_services = function()
  print("[CLN] Services")

  local services_real = stringx.split(stringx.strip(mng.cmd_read("ls /var/service")), "%s+")
  local services_to_off = {}
  for _, service in ipairs(services_real) do
    if not service_state[service] then
      table.insert(services_to_off, service)
    end
  end

  local services_to_on = {}
  for service, v in pairs(service_state) do
    if v and not tablex.first_index(services_real, service) then
      table.insert(services_to_on, service)
    end
  end

  if #services_to_off > 0 then
    print("Found redundant services:")
    for _, service in ipairs(services_to_off) do
      print("- "..service)
    end

    if request_yes("Disable?") then
      mng.service_off(unpack(services_to_off))
    end
  end

  if #services_to_on > 0 then
    print("Found missing services:")
    for _, service in ipairs(services_to_on) do
      print("- "..service)
    end

    if request_yes("Enable?") then
      mng.service_on(unpack(services_to_on))
    end
  end
end

--- Ensures services are turned on
--- @param ... string service names
mng.service_on = function(...)
  if mng.cli_args.clean then
    run_at_finish[clean_services] = true
  end

  for i = 1, select("#", ...) do
    local name = select(i, ...)
    if mng.cli_args.clean then
      service_state[name] = true
    end
    mng.symlink("/var/service/"..name, "/etc/sv/"..name)
  end
end

--- Ensures services are turned off
--- @param ... string service names
mng.service_off = function(...)
  if mng.cli_args.clean then
    run_at_finish[clean_services] = true
  end

  for i = 1, select("#", ...) do
    local name = select(i, ...)
    if mng.cli_args.clean then
      service_state[name] = false
    end
    mng.file_remove("/var/service/"..name)
  end
end

--- Ensures directory exists
--- @param path string
--- @param permissions? string
--- @return boolean was_updated
mng.dir = function(path, permissions)
  local created = not mng.dir_exists(path)
  if created then
    mng.cmd("mkdir -p "..path)
  end
  local permissions_changed = (not not permissions) and mng.permissions_get(path) ~= permissions
  if permissions_changed then
    mng.permissions_set(path, permissions)
  end
  return created or permissions_changed
end

--- Ensures exact file content
--- @param path string
--- @param content string
--- @param permissions string?
--- @return boolean was_updated
mng.file = function(path, content, permissions)
  local base_dir = dir_base(path)
  local will_be_updated = base_dir and mng.dir(base_dir) or mng.file_get(path) ~= content
  if will_be_updated then
    mng.file_set(path, content)
  end

  if permissions then
    will_be_updated = will_be_updated or mng.permissions_get(path) ~= permissions
    if will_be_updated then
      mng.permissions_set(path, permissions)
    end
  end

  return will_be_updated
end

--- Ensure target's content matches source's
--- @return boolean was_updated
mng.file_sync = function(target, source)
  local expected = mng.file_get(source)
  if not expected then
    error(("source file %q is missing"):format(source))
  end

  local was_content_updated = mng.file_get(target) ~= expected
  if was_content_updated then
    mng.file_set(target, expected)
  end

  local source_permissions = mng.permissions_get(source)
  local were_permissions_updated = mng.permissions_get(target) ~= source_permissions
  if were_permissions_updated then
    mng.permissions_set(target, source_permissions)
  end

  return was_content_updated or were_permissions_updated
end

--- Ensures symlinks exists & points to the exact file
--- @param path string where the symlink should be
--- @param value string what the symlink should point to
--- @return boolean was_updated
mng.symlink = function(path, value)
  value = mng.cmd_read("realpath -s %s", value)
  local base_dir = dir_base(path)
  if base_dir then mng.dir(base_dir) end
  if mng.symlink_exists(path) then
    if mng.symlink_get(path) == value then
      return false
    end
    mng.file_remove(path)
  elseif mng.file_exists(path) then
    mng.file_remove(path)
  end
  mng.symlink_set(path, value)
  return true
end

--- Ensures there is a git repo at that path
--- @param destination string path of the destination folder
--- @param url string if does not start with protocol, defaults to https
--- @param update? boolean whether to keep git pull-ing 
--- @return boolean was_updated
mng.git_repo = function(destination, url, update)
  local was_updated = false

  local repo_path_full
  if url:match("^%S+://") then
    repo_path_full = url
  else
    repo_path_full = "https://"..url
  end

  if mng.dir_exists(destination) then
    if mng.cmd_read("cd %s; git remote get-url origin", destination) == repo_path_full then
      goto update
    end
    mng.rm_rf(destination)
  end
  mng.cmd("git clone "..repo_path_full.." "..destination.." --recurse-submodules")
  was_updated = true

  ::update::
  if update and not mng.cli_args.offline then
    -- TODO hide update behind something like --light (or new --update thing)?
    mng.dir_in(destination, function()
      local output

      output = mng.cmd_read("git pull")
      if not output:find("up to date") then
        was_updated = true
      end

      output = mng.cmd_read("git submodule update --init --recursive")
      if stringx.strip(output) ~= "" then
        was_updated = true
      end
    end)
  end

  return was_updated
end

--- Ensures the current user's shell
--- @param path string Full path to the shell
--- @return boolean was_updated
mng.shell = function(path)
  local was_updated = mng.shell_get() ~= path
  if was_updated then
    mng.shell_set(path)
  end
  return was_updated
end

local xbps_synced = false

--- Sets the main mirror for xbps
--- @param mirror string
--- @return boolean was_updated
mng.xbps_mirror = function(mirror)
  local was_updated = mng.file("/etc/xbps.d/00-repository-main.conf", "repository="..mirror)
  if was_updated then
    xbps_synced = true
    mng.cmd("xbps-install -S")
  end
  return was_updated
end

--- Enables xbps repos
--- @param package_list string space-separated list of xbps repos
--- @return boolean was_updated
mng.xbps_repo = function(package_list)
  local was_updated = mng.package(package_list)
  if was_updated then
    xbps_synced = true
    mng.cmd("xbps-install -Su")
  end
  return was_updated
end

--- Does the same thing as stow command but controlled
---
--- The stow sometimes creates symlinks wrong, like symlinking ~/.config instead of ~/.config/nvim;
--- `mng.manual_stow` accepts a list of things that need to be symlinked.
--- @param target string directory to create symlinks in
--- @param source string directory where would symlinks lead
--- @param symlinks string[] list of files in `source` that need symlinking
--- @return boolean was_updated
mng.manual_stow = function(target, source, symlinks)
  local was_updated = false
  for _, file in ipairs(symlinks) do
    if mng.symlink(target.."/"..file, source.."/"..file) then
      was_updated = true
    end
  end
  return was_updated
end

local update_desktop_db_dirs = {}
local update_desktop_db = function()
  for dir in pairs(update_desktop_db_dirs) do
    mng.cmd("update-desktop-database "..dir)
  end
end

--- Installs a desktop file
--- @param path string
--- @return boolean was_updated
mng.desktop_file = function(path)
  local target_dir
  if mng.user then
    target_dir = "/home/"..mng.user.."/.local/share/applications/"
  else
    target_dir = "/usr/share/applications/"
  end

  local shortname = dir_head(path)
  local was_updated = mng.symlink(target_dir..shortname, path)
  if was_updated then
    run_at_finish[update_desktop_db] = true
    update_desktop_db_dirs[target_dir] = true
  end
  return was_updated
end

local update_icon_cache = function()
  if mng.cmd_read("command -v gtk-update-icon-cache") ~= "" then
    mng.cmd("gtk-update-icon-cache -f -t /usr/share/icons/hicolor")
  end
end

--- Installs an icon
--- @param path string
--- @return boolean was_updated
mng.icon = function(path)
  local shortname = dir_head(path)
  local resolution
  if stringx.ends_with(path, ".svg") then
    resolution = "scalable"
  else
    local info = mng.cmd_read("file -b %s", mng.cmd_quote(path))
    local w, h = info:match("(%d+)%s*x%s*(%d+)")
    if not w or not h then
      error("Could not determine resolution for icon "..path)
    end
    resolution = w.."x"..h
  end

  local target_dir
  if mng.user then
    target_dir = "/home/"..mng.user.."/.local/share/icons/hicolor/"..resolution.."/apps/"
  else
    target_dir = "/usr/share/icons/hicolor/"..resolution.."/apps/"
  end

  local was_updated = false
  if mng.dir(target_dir) then was_updated = true end

  if mng.symlink(target_dir..shortname, path) then
    run_at_finish[update_icon_cache] = true
    was_updated = true
  end

  return was_updated
end

--- @param path string
--- @return boolean
mng.binary = function(path)
  local head = dir_head(path)
  if mng.user then
    return mng.symlink("~/.local/bin/"..head, path)
  else
    return mng.symlink("/usr/local/bin/"..head, path)
  end
end

--- @param path string
--- @return boolean
mng.luajit_library = function(path)
  local head = dir_head(path)
  assert(not mng.user, "luajit libraries are installed globally, not for user")
  return mng.symlink("/usr/share/luajit/"..head, path)
end

----------------------------------------------------------------------------------------------------
-- [SECTION] Utility
----------------------------------------------------------------------------------------------------

--- Runs code as a given user
--- @param new_user string? if nil, runs as root
--- @param f fun()
mng.as_user = function(new_user, f)
  local prev = mng.user
  mng.user = new_user
  f()
  mng.user = prev
end

local last_module_to_run
local all_modules = {}
local check_some_module_ran = function()
  if last_module_to_run then return end

  mng.exit_code = 1
  print("[ERR] Unknown module "..mng.cli_args.module)
  if #all_modules == 0 then
    print("No modules defined.")
  else
    print("Available modules:")
    for _, mod in ipairs(all_modules) do
      print("- "..mod)
    end
  end
end

ffi.cdef [[
  int chdir(const char *path);
  char *get_current_dir_name(void);
]]

--- Runs the function f with given working directory
--- @param path string
--- @param f fun()
mng.dir_in = function(path, f)
  local path_expanded = mng.cmd_read("echo "..path)
  local prev_dir = ffi.C.get_current_dir_name()
  ffi.C.chdir(path_expanded)
  f()
  ffi.C.chdir(prev_dir)
end

--- Runs a module: a folder with init.lua
--- @param folder_path string
--- @param cannot_fail? boolean
mng.module = function(folder_path, cannot_fail)
  table.insert(all_modules, folder_path)
  if not mng.dir_exists(folder_path) then
    error("No module directory at "..folder_path)
  end

  if not mng.file_exists(folder_path.."/init.lua") then
    error("Module is expected to have its logic defined in init.lua file")
  end

  if mng.cli_args.module and mng.cli_args.module ~= folder_path then
    run_at_finish[check_some_module_ran] = true
    if mng.cli_args.verbose then
      print("[INF] Skipping module "..folder_path)
    end
    return
  end
  last_module_to_run = folder_path

  if mng.cli_args.verbose then
    print("[MOD] "..folder_path)
  end

  local ok, err do
    local prev_dir = ffi.C.get_current_dir_name()
    ffi.C.chdir(folder_path)
    ok, err = xpcall(dofile, debug.traceback, "init.lua")
    ffi.C.chdir(prev_dir)
  end

  if not ok then
    print(("[ERR] Error while executing module %s: \n%s"):format(
      folder_path,
      err or "(no message provided)"
    ))
    if not cannot_fail then
      os.exit(1)
    end
  end
end

local cmd_fmt = function(fmt, ...)
  if select("#", ...) > 0 then fmt = fmt:format(...) end
  if mng.user ~= nil then
    fmt = string.format("su %s -c %s", mng.user, mng.cmd_quote(fmt))
  end
  return fmt
end

--- Runs a command
---
--- Formats like a string.format; runs using shell; output goes to stdout; considers the current user
--- @param command string
--- @param ... string
mng.cmd = function(command, ...)
  command = cmd_fmt(command, ...)
  if mng.cli_args.verbose then
    print("[CMD] "..command)
  end
  local _, _, code = os.execute(command)

  if code ~= 0 then
    error("Command \""..command.."\" exited with code "..code)
  end
end

--- Runs a command silently, returns stdout
---
--- Formats like a string.format; runs using shell; considers the current user
--- @param command string
--- @return string
mng.cmd_read = function(command, ...)
  command = cmd_fmt(command, ...)
  if mng.cli_args.verbose then
    print("[CMD] "..command)
  end
  local f = assert(io.popen(command, "r"))
  local result = f:read("*a")
  local _, _, code = f:close()
  if code ~= 0 then
    error("Command \""..command.."\" exited with code "..code)
  end
  if result:sub(-1, -1) == "\n" then
    result = result:sub(1, -2)
  end
  if mng.cli_args.verbose then
    print(("[RES] %q"):format(result))
    print("[RET] "..code)
  end
  return result
end

--- Runs a command silently, returns stdout and exit code
---
--- Formats like a string.format; runs using shell; considers the current user
--- @param command string
--- @return string
--- @return integer?
mng.cmd_read_may_fail = function(command, ...)
  command = cmd_fmt(command, ...)
  if mng.cli_args.verbose then
    print("[CMD] "..command)
  end
  local f = assert(io.popen(command, "r"))
  local result = f:read("*a")
  local _, _, code = f:close()
  if result:sub(-1, -1) == "\n" then
    result = result:sub(1, -2)
  end
  if mng.cli_args.verbose then
    print(("[RES] %q"):format(result))
    print("[RET] "..code)
  end
  return result, code
end

--- Wraps the string into single quotes for shell usage, escapes inner single quotes
--- @param expr string
--- @return string
mng.cmd_quote = function(expr)
  return ("'%s'"):format(expr:gsub("'", "'\\''"))
end

--- Gets hostname from /etc/hostname
---
--- Conventionally hostname is used when you manage multiple machines and need to have separate
--- configurations for them; you set different hostnames during initial installation and then use
--- `mng.hostname_get` to differentiate machines.
--- @return string hostname
mng.hostname_get = function()
  return stringx.strip(assert(mng.file_get("/etc/hostname")))
end

----------------------------------------------------------------------------------------------------
-- [SECTION] Implementation
----------------------------------------------------------------------------------------------------
-- Contains implementation functions for core functionality; may be needed if you are writing
-- something more complex.
--
-- Basically, any core function destructures into implementation ones. For example, `mng.package`
-- is just `mng.package_is_installed` and `mng.package_install` joined by an if.
----------------------------------------------------------------------------------------------------

--- @param pkg string A single package name
--- @return boolean
mng.package_is_installed = function(pkg)
  -- automatic-install isn't switched off by xbps-install by default
  return mng.cmd_read("xbps-query %s -p state", pkg) == "installed"
end

--- @param pkg string
mng.package_install = function(pkg)
  if mng.cli_args.offline then
    print("Skipping "..pkg)
    return
  end

  if not xbps_synced and not mng.cli_args.no_sync then
    xbps_synced = true
    mng.cmd("xbps-install -S")
  end
  mng.cmd("xbps-install -y "..pkg)
end

--- @return string
mng.shell_get = function()
  local this_user = mng.user or os.getenv("USER") or "root"
  return stringx.split(mng.cmd_read("getent passwd %s", this_user), ":")[7]
end

--- @param path string
mng.shell_set = function(path)
  local prev_user = mng.user
  mng.user = nil
  mng.cmd("chsh -s %s %s", path, prev_user)
  mng.user = prev_user
end

--- @param path string
--- @return boolean
mng.dir_exists = function(path)
  path = mng.cmd_read("echo %s", path)
  if path:sub(-1) ~= "/" then
    path = path.."/"
  end
  return mng.file_exists(path)
end

--- @param path string
--- @return boolean
mng.file_exists = function(path)
  path = mng.cmd_read("echo %s", path)
  local f = io.open(path, "r")
  if not f then return false end
  f:close()
  return true
end

--- @param path string
--- @param content string
mng.file_set = function(path, content)
  path = mng.cmd_read("echo %s", path)
  mng.cmd("touch %s", path)
  local f = assert(io.open(path, "w"))
  f:write(content)
  f:close()
end

--- @param path string
--- @return string?
mng.file_get = function(path)
  local path_expanded = mng.cmd_read("echo %s", path)
  local f = io.open(path_expanded, "r")
  if not f then return end
  local result = f:read("*a")
  f:close()
  return result
end

--- @param ... string
mng.rm_rf = function(...)
  for i = 1, select("#", ...) do
    local path = select(i, ...)
    mng.cmd("rm -rf %s", mng.cmd_quote(path))
  end
end

--- @param path string
mng.file_remove = function(path)
  mng.cmd("rm -f %s", mng.cmd_quote(path))
end

--- @param path string
--- @param permissions string?
mng.permissions_set = function(path, permissions)
  mng.cmd("chmod %s %s", permissions, path)
end

--- @param path string
--- @return string
mng.permissions_get = function(path)
  return mng.cmd_read("stat -c '%a' "..path)
end

--- @param path string
--- @return boolean
mng.symlink_exists = function(path)
  return mng.cmd_read("if [ -L %s ]; then echo 1; else echo 0; fi", path) == "1"
end

--- @param path string
--- @return string
mng.symlink_get = function(path)
  return mng.cmd_read("readlink -f %s", path)
end

--- @param path string
--- @param value string
mng.symlink_set = function(path, value)
  mng.cmd("ln -sfnT %s %s", value, path)
end

mng.curl_proxy = nil
mng.curl_file = function(filepath, url)
  local cmd = ("curl %s -o %s"):format(
    mng.cmd_quote(url),
    mng.cmd_quote(filepath)
  )
  if mng.curl_proxy then
    cmd = cmd.." --preproxy="..mng.cmd_quote(mng.curl_proxy)
  end
  mng.cmd(cmd)
end

--- @return boolean was_updated
--- @deprecated Not a finished function, does not work
mng.theme_installed = function(name, url)
  -- TODO use tar or unzip
  -- TODO fix additional folder conflict
  -- TODO Dark-Olympic is hardcoded

  local themes_dir = mng.user
    and ("/home/"..mng.user.."/.local/share/themes")
    or "/usr/share/themes"

  if mng.dir_exists(themes_dir.."/"..name) then return false end
  mng.dir(themes_dir)

  local tmp_archive = "/tmp/theme.tar.gz"
  local tmp_folder = "/tmp/theme"
  mng.rm_rf(tmp_archive, tmp_folder)
  mng.dir(tmp_folder)

  mng.curl_file(tmp_archive, url)
  mng.cmd("tar -xf %s -C %s", tmp_archive, tmp_folder)
  mng.cmd("mv %s/**/Dark-Olympic %s/", tmp_folder, themes_dir)
  mng.rm_rf(tmp_archive, tmp_folder)
  return true
end

--- @class cli_args
--- @field clean boolean
--- @field light boolean
--- @field module string?
--- @field verbose boolean
--- @field no_sync boolean
--- @field offline boolean
--- @type cli_args
mng.cli_args = nil

--- @type string?
mng.user = nil

mng.exit_code = 0

return mng
