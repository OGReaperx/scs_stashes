local REPO = 'ScytheCodeStudios/scs_stashes'
local RESOURCE_NAME = GetCurrentResourceName()

--- @param ver string
--- @return number major, number minor, number patch
local function parseVersion(ver)
    if not ver or type(ver) ~= 'string' then return 0, 0, 0 end
    ver = ver:gsub('^v', '')
    local a, b, c = ver:match('^(%d+)%.(%d+)%.(%d+)')
    return tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
end

local function isNewer(current, remote)
    local cMaj, cMin, cPat = parseVersion(current)
    local rMaj, rMin, rPat = parseVersion(remote)
    if rMaj > cMaj then return true end
    if rMaj < cMaj then return false end
    if rMin > cMin then return true end
    if rMin < cMin then return false end
    return rPat > cPat
end

CreateThread(function()
    local cfg = Config.VersionCheck
    if not cfg or not cfg.Enabled then return end

    Wait(5000)

    local current = GetResourceMetadata(RESOURCE_NAME, 'version', 0)
    if not current then return end

    local url = ('https://api.github.com/repos/%s/releases/latest'):format(REPO)
    PerformHttpRequest(url, function(status, body, _headers)
        if status ~= 200 or not body then return end
        local data = json.decode(body)
        if not data or not data.tag_name then return end
        local latest = data.tag_name
        if isNewer(current, latest) then
            local releaseUrl = data.html_url or ('https://github.com/%s/releases/latest'):format(REPO)
            local shortMsg = ('Update available (installed: %s, latest: %s)'):format(current, latest)
            print(('[scs_stashes] %s'):format(shortMsg))
            print(('[scs_stashes] Release: %s'):format(releaseUrl))
            if data.body and data.body ~= '' then
                local firstLine = (data.body:gsub('\r', ''):match('^([^\n]+)') or data.body:sub(1, 120))
                if firstLine and firstLine ~= '' then
                    print(('[scs_stashes] Changelog: %s'):format(firstLine))
                end
            end
        end
    end, 'GET', '', { ['Accept'] = 'application/vnd.github.v3+json' })
end)
