-- =========================================================================
-- DIRETRIZ DE EXECUÇÃO IMEDIATA - SPRINT 1
-- INFINITE RPG HUB - INFRAESTRUTURA DE BANCO DE DADOS (SUPABASE)
-- =========================================================================

-- 1. TABELA: world_state
-- Responsável por manter a persistência do mundo intocada, independentemente de qual herói esteja vivo.
CREATE TABLE world_state (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    campaign_type VARCHAR NOT NULL,
    current_location VARCHAR,
    factions_reputation JSONB DEFAULT '{}'::jsonb,
    npc_log JSONB DEFAULT '{}'::jsonb,
    global_events_flags JSONB DEFAULT '{}'::jsonb,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- 2. TABELA: player_state
-- Mantém os dados mecânicos e as referências visuais do herói que está ATIVAMENTE em jogo.
CREATE TABLE player_state (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    world_id UUID NOT NULL REFERENCES world_state(id) ON DELETE CASCADE,
    name VARCHAR NOT NULL,
    character_class VARCHAR,
    character_race VARCHAR,
    dnd_beyond_url TEXT,
    base_generation_seed BIGINT,
    appearance_prompt TEXT,
    active_injuries JSONB DEFAULT '[]'::jsonb,
    permanent_scars JSONB DEFAULT '[]'::jsonb,
    current_environment_fx VARCHAR,
    is_active BOOLEAN DEFAULT true
);

-- 3. TABELA: characters_archive
-- Onde repousará o "Legado" do jogo. Armazena heróis antigos (mortos ou aposentados).
CREATE TABLE characters_archive (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    player_id UUID NOT NULL REFERENCES player_state(id) ON DELETE CASCADE,
    fate_status VARCHAR NOT NULL,
    final_lvl INT,
    notable_deeds TEXT,
    hierarchy_token VARCHAR
);

-- =========================================================================
-- SEGURANÇA E PERFORMANCE (DIRETRIZES TÉCNICAS)
-- =========================================================================

-- Ativar Row Level Security (RLS) para garantir a segurança dos dados.
ALTER TABLE world_state ENABLE ROW LEVEL SECURITY;
ALTER TABLE player_state ENABLE ROW LEVEL SECURITY;
ALTER TABLE characters_archive ENABLE ROW LEVEL SECURITY;

-- Criação de Políticas Básicas (Permitindo acesso anônimo para o Front-end/Gemini ler e escrever temporariamente)
-- Nota: Ajuste essas políticas futuramente caso adicione autenticação por usuário.
CREATE POLICY "Permitir acesso total world_state" ON world_state FOR ALL USING (true);
CREATE POLICY "Permitir acesso total player_state" ON player_state FOR ALL USING (true);
CREATE POLICY "Permitir acesso total characters_archive" ON characters_archive FOR ALL USING (true);

-- Criação de Índices para performance instantânea (60 FPS fluidos)
CREATE INDEX idx_player_state_world_id ON player_state(world_id);
CREATE INDEX idx_characters_archive_player_id ON characters_archive(player_id);

-- Gatilho (Trigger) opcional para atualizar o updated_at no world_state
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_world_state_modtime
BEFORE UPDATE ON world_state
FOR EACH ROW EXECUTE PROCEDURE update_modified_column();
