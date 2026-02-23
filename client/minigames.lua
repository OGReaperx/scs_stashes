--- @param difficulty string 'easy' | 'normal' | 'hard'
--- @param minigame string 'ox' | 'bl_ui' | 'ps-ui' | 'lation_ui' | 'custom'
--- @return boolean success
function Minigame(difficulty, minigame)
    difficulty = difficulty or 'normal'
    local ui = minigame or 'ox'
    local diffKey = tostring(difficulty):lower()
    local keys = { 'w', 'a', 's', 'd' }

    if ui == 'ox' then
        local skillChecks = {
            easy = { 'easy', 'easy' },
            normal = { 'easy', 'medium', 'easy' },
            hard = { 'medium', 'hard', 'medium', 'hard' },
        }
        local steps = skillChecks[diffKey] or skillChecks.normal
        return lib.skillCheck(steps, keys)
    end

    -- bl_ui circle progress
    if ui == 'bl_ui' and GetResourceState('bl_ui') == 'started' then
        local bl_ui = exports.bl_ui
        local settings = {
            easy = { iterations = 2, difficulty = 35 },
            normal = { iterations = 3, difficulty = 75 },
            hard = { iterations = 4, difficulty = 95 },
        }
        local cfg = settings[diffKey] or settings.normal
        return bl_ui:CircleProgress(cfg.iterations, cfg.difficulty)
    end

    -- ps-ui circle
    if ui == 'ps-ui' and GetResourceState('ps-ui') == 'started' then
        return exports['ps-ui']:Circle(function(success)
            return success
        end)
    end

    if ui == 'lation_ui' and GetResourceState('lation_ui') == 'started' then
        local skillChecks = {
            easy = { 'easy', 'easy' },
            normal = { 'easy', 'medium', 'easy' },
            hard = { 'medium', 'hard', 'medium', 'hard' },
        }
        local steps = skillChecks[diffKey] or skillChecks.normal
        return exports.lation_ui:skillCheck('Stash', steps, keys, 'normal')
    end

    if ui == 'custom' then
        -- Add your custom minigame logic here
        return false
    end

    -- fallback ox
    local skillChecks = {
        easy = { 'easy', 'easy' },
        normal = { 'easy', 'medium', 'easy' },
        hard = { 'medium', 'hard', 'medium', 'hard' },
    }
    local steps = skillChecks[diffKey] or skillChecks.normal
    return lib.skillCheck(steps, keys)
end
