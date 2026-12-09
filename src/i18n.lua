-- Internationalization (i18n) System
-- Handles translations for all game text

local I18n = {}
I18n.__index = I18n

local TRANSLATIONS = {
    ['pt-BR'] = {
        -- Main Menu
        main_title = 'HYPER LIGHT DRIFTER',
        main_subtitle = 'LÖVE Edition',
        menu_start = 'Iniciar Jogo',
        menu_settings = 'Configurações',
        menu_quit = 'Sair',
        menu_resume = 'Continuar',
        menu_main_menu = 'Menu Principal',
        menu_quit_game = 'Sair do Jogo',

        -- Settings
        settings_title = 'Configurações',
        settings_controls = 'Controles',
        settings_audio = 'Áudio',
        settings_video = 'Vídeo',
        settings_gameplay = 'Jogabilidade',
        settings_back = 'Voltar',

        -- Controls
        controls_keyboard = 'Teclado',
        controls_gamepad = 'Gamepad',
        controls_up = 'Cima',
        controls_down = 'Baixo',
        controls_left = 'Esquerda',
        controls_right = 'Direita',
        controls_dash = 'Dash',
        controls_attack = 'Atacar',
        controls_interact = 'Interagir',
        controls_menu = 'Menu',
        controls_pause = 'Pausar',
        controls_press_key = 'Pressione uma tecla/botão (ESC para cancelar)',

        -- Audio
        audio_master = 'Volume Geral',
        audio_music = 'Volume Música',
        audio_sfx = 'Volume SFX',

        -- Video
        video_fullscreen = 'Tela Cheia',
        video_vsync = 'VSync',
        video_scale = 'Escala',

        -- Gameplay
        gameplay_hitboxes = 'Mostrar Hitboxes',
        gameplay_fps = 'Mostrar FPS',
        gameplay_language = 'Idioma',
        gameplay_yes = 'Sim',
        gameplay_no = 'Não',

        -- HUD
        hud_health = 'VIDA',
        hud_energy = 'ENERGIA',
        hud_weapon = 'ARMA',

        -- General
        general_yes = 'Sim',
        general_no = 'Não',
        general_on = 'Ligado',
        general_off = 'Desligado',
        general_version = 'v0.1.0',
        general_navigate = 'Cima/Baixo: Navegar  |  Esq/Dir: Ajustar  |  Enter: Selecionar  |  ESC: Voltar',

        -- Debug
        debug_projectiles = 'Projéteis',
        debug_particles = 'Partículas',
        debug_entities = 'Entidades',
        debug_camera = 'Cam',
        debug_state = 'Estado',
        debug_position = 'Pos',
        debug_velocity = 'Vel',

        -- Language display names
        language_pt_BR = 'Português (BR)',
        language_en_US = 'English (US)',
    },
    ['en-US'] = {
        -- Main Menu
        main_title = 'HYPER LIGHT DRIFTER',
        main_subtitle = 'LÖVE Edition',
        menu_start = 'Start Game',
        menu_settings = 'Settings',
        menu_quit = 'Quit',
        menu_resume = 'Resume',
        menu_main_menu = 'Main Menu',
        menu_quit_game = 'Quit Game',

        -- Settings
        settings_title = 'Settings',
        settings_controls = 'Controls',
        settings_audio = 'Audio',
        settings_video = 'Video',
        settings_gameplay = 'Gameplay',
        settings_back = 'Back',

        -- Controls
        controls_keyboard = 'Keyboard',
        controls_gamepad = 'Gamepad',
        controls_up = 'Up',
        controls_down = 'Down',
        controls_left = 'Left',
        controls_right = 'Right',
        controls_dash = 'Dash',
        controls_attack = 'Attack',
        controls_interact = 'Interact',
        controls_menu = 'Menu',
        controls_pause = 'Pause',
        controls_press_key = 'Press any key/button (ESC to cancel)',

        -- Audio
        audio_master = 'Master Volume',
        audio_music = 'Music Volume',
        audio_sfx = 'SFX Volume',

        -- Video
        video_fullscreen = 'Fullscreen',
        video_vsync = 'VSync',
        video_scale = 'Scale',

        -- Gameplay
        gameplay_hitboxes = 'Show Hitboxes',
        gameplay_fps = 'Show FPS',
        gameplay_language = 'Language',
        gameplay_yes = 'Yes',
        gameplay_no = 'No',

        -- HUD
        hud_health = 'HEALTH',
        hud_energy = 'ENERGY',
        hud_weapon = 'WEAPON',

        -- General
        general_yes = 'Yes',
        general_no = 'No',
        general_on = 'On',
        general_off = 'Off',
        general_version = 'v0.1.0',
        general_navigate = 'Up/Down: Navigate  |  Left/Right: Adjust  |  Enter: Select  |  ESC: Back',

        -- Debug
        debug_projectiles = 'Projectiles',
        debug_particles = 'Particles',
        debug_entities = 'Entities',
        debug_camera = 'Cam',
        debug_state = 'State',
        debug_position = 'Pos',
        debug_velocity = 'Vel',

        -- Language display names
        language_pt_BR = 'Português (BR)',
        language_en_US = 'English (US)',
    }
}

function I18n:new()
    local self = setmetatable({}, I18n)
    self.language = 'pt-BR'
    self.fallbackLanguage = 'en-US'
    return self
end

function I18n:setLanguage(lang)
    if TRANSLATIONS[lang] then
        self.language = lang
    end
end

function I18n:getLanguage()
    return self.language
end

function I18n:t(key)
    local langTable = TRANSLATIONS[self.language]
    local fallbackTable = TRANSLATIONS[self.fallbackLanguage]

    if langTable and langTable[key] then
        return langTable[key]
    elseif fallbackTable and fallbackTable[key] then
        return fallbackTable[key]
    end
    return key -- Return key if not found
end

function I18n:getAvailableLanguages()
    local langs = {}
    for k, _ in pairs(TRANSLATIONS) do
        table.insert(langs, k)
    end
    return langs
end

-- Global instance
return I18n:new()