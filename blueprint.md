# Blueprint - D&D Solo RPG

## Visão Geral
Este aplicativo é uma experiência de RPG solo de D&D, focada em imersão através de narração por IA e recursos de áudio/visuais. O sistema permite que um único jogador conduza uma campanha onde um agente de IA atua como Mestre (Dungeon Master). O projeto utiliza dois monitores para melhorar a jogabilidade: um focado na narrativa e ficha do personagem, e outro para o mapa interativo.

## Funcionalidades e Estado Atual
- **Mestre com IA**: Utiliza a API do Gemini Pro/Flash para gerar a narrativa de forma dinâmica com base nas ações do jogador.
- **Controle por Voz**: O jogador pode falar suas ações (STT - Speech-to-Text), e o Mestre responde com voz (TTS - Text-to-Speech).
- **Gestão de Dois Monitores**: Janela principal controla a narrativa; janela secundária foca no mapa. Ambas são sincronizadas usando a API `BroadcastChannel`.
- **Ficha e Dados**: Link direto para a ficha no D&D Beyond com rolador de dados integrado na própria tela (físico/simulado).
- **Persistência de Dados**: Firebase utilizado para salvar o histórico da sessão e o estado do jogo.
- **Bando de Dados Relacional**: Supabase gerenciando o Legado de heróis e estados mundiais em PostgreSQL.
- **Boot Dinâmico**: Geração em tempo real de imagem de standby por IA com Imagen/Unsplash.
- **Orquestrador de Multiagentes (.antigravity/)**: Executa em segundo plano para monitorar código, executar testes QA e promover arquivos de `.staging` para `.js`.
- **Pipeline Visual Integrado (Fase 4)**: Captura as transições de sala a partir das consequências do chat de IA, emite um evento de cena em arquivo e recebe as paletas de cores, climas e estilo visual definidos pelo Diretor de Arte para atualizar o mapa em tempo real.

## Arquitetura
- **Front-end**: HTML5, CSS3 (Modern Baseline: variáveis, grid, flexbox, modo noturno) e Vanilla JavaScript (ES Modules).
- **Web Components**: Para modularização de partes da interface (ex: painel de chat, rolador de dados).
- **Integração de Mapas**: Leaflet.js para renderização de mapas customizados.
- **Orquestração Local**: `watcher.js` (Node.js) operando na porta 3003 como um servidor HTTP API Bridge e gerenciador de eventos.

---

## Plano Atual: Correção de CORS no Retrato e Resiliência de Consequências Narrativas [CONCLUÍDO]

### Objetivos Concluídos:
1. **Tratamento de CORS & Tainted Canvas no Chrono-Portrait**:
   - Criada a função utilitária `imageUrlToBase64` no `CharacterManager` que converte URLs externas (e.g. Unsplash, imagens geradas por IA em chat) em base64 local antes de enviar para a API Imagen/Gemini.
   - Utilização de parâmetros cache-buster (`cors=true&t=Date.now()`) no `fetch` e carregamento de elemento `Image` (com `crossOrigin = "anonymous"`) para evitar conflitos de cache do navegador que causam falhas silenciosas de CORS.
   - Atualizado o método `applyAvatarToCard` em `main.js` para usar o conversor robusto.
2. **Resiliência do Parser de Consequências (Mecânica Assistida)**:
   - Desenvolvida a heurística de IA local `_inferConsequencesFromNarrative` no `APIManager` para detectar danos, curas e marcas de cicatriz descritas no texto puro do Mestre, mesmo quando ele esquecer de enviar o bloco formatado em JSON `---CONSEQUENCIAS---`.
   - Adicionada sinalização visual com o aviso `✨ Mecânica Assistida` no chat do jogador quando as mecânicas forem recuperadas da narrativa literária automaticamente.
3. **Painel de Simulação / Testes de Combate**:
   - Integrado um widget de simulação gótico/medieval no painel lateral esquerdo de `index.html`.
   - Adicionados botões de atalho rápido para simular golpes comuns (Golpe no Peito de 6 dano, Corte no Olho/Rosto de 4 dano, Flechada nas Costas de 5 dano, Poção de Cura de +8 HP).
   - Disponibilizada caixa de texto de teste personalizado para simular qualquer narrativa arbitrária inserida pelo jogador.
   - Os gatilhos executam a simulação disparando o parser de texto e aplicando o dano ou curas e adicionando as cicatrizes reativas no avatar via IA.

---

## Histórico de Sprints Concluídos

### Sprint 1: Infraestrutura de Banco de Dados (Supabase) [CONCLUÍDO]
- [x] Modelagem do banco relacional.
- [x] Criação da tabela `world_state` (persistência agnóstica de herói).
- [x] Criação da tabela `player_state` (dados mecânicos e visuais do herói ativo).
- [x] Criação da tabela `characters_archive` (Legado de heróis mortos/aposentados).
- [x] Configuração de Row Level Security (RLS) e Índices de Performance.

### Sprint 2: Engine de Regras e D&D 5e API [CONCLUÍDO]
- [x] Conexão com a API pública do D&D 5e (`https://www.dnd5eapi.co/api/`).
- [x] Interceptação automática de tags de monstros oficiais `[MONSTER: slug]`.
- [x] Mecanismo de Fallback Inteligente (Timeout de 1.5s) com geração procedural de monstros via Gemini API.
- [x] Processamento robusto de status mecânicos (HP, CA, Ataques) em tempo real.

### Sprint 3: Parser de Mapa e Tabuleiro 2D [CONCLUÍDO]
- [x] Criação do módulo `MapParser` para interceptação silenciosa e limpeza do bloco `[MAP_DATA]`.
- [x] Desenvolvimento do Tabuleiro Tático 2D (8x8) em CSS Grid no `mapa.html`.
- [x] Renderização dinâmica do grid com identificação de terrenos (Paredes, Obstáculos e Saídas).
- [x] Sincronização em tempo real das posições das entidades via `BroadcastChannel`.

### Sprint 3.5: Polimento e Identidade Visual [CONCLUÍDO]
- [x] Trava e reset automático de vozes de NPCs/Monstros de volta ao narrador oficial (`onyx`) após fechamento das aspas de diálogos.
- [x] Renderização de Ilustrações Oficiais e de fallback nos Cards de Combate.
- [x] Substituição das letras estáticas ("H" e "G") no mapa por Avatares Circulares Estilizados.
- [x] Inclusão de bordas brilhantes coloridas com glow nos tokens dependendo de sua facção (Verde = Player, Vermelho = Inimigo, Roxo = NPC).
- [x] Otimização e validação de concorrência silenciosa para não travar os fluxos de áudio e dados em rede.
- [x] Geração de imagens de standby de inicialização dinâmica por IA via Gemini e Unsplash.

### Sprint 4: Customização, Importação de PDFs e Dado Vivo [CONCLUÍDO]
- [x] Moldura dourada estilo brasão de metal e área de upload em `index.html`.
- [x] Análise física de avatar via Gemini Vision e injeção nas instruções do sistema do Mestre.
- [x] Integração da biblioteca `pdf.js` para preencher magicamente a ficha com brilho dourado `glow-pulse`.
- [x] Clique nos atributos para rolar o teste com modificador e narrar o desfecho dinamicamente.

### Sprint 5: Chrono-Portrait & Automação Visual [CONCLUÍDO]
- [x] Criação de estrutura de estado com visão de Frente/Costas (`currentView`) e histórico persistente de cicatrizes.
- [x] Geração automática de cicatrizes via IA (Gemini Image-to-Image) mantendo estilo, estrutura facial e iluminação.
- [x] Diário de leitura imersivo "Crônicas do Corpo" com registros textuais e temporais dos combates.
- [x] Automação total via Mestre de IA: remoção de controles manuais e integração direta via parser de consequências (`nova_cicatriz`, `lado_corpo`, `posicao_cicatriz`).
- [x] Transição fluida acelerada por GPU (`translate3d`, `opacity`, `transform: scale`) para a alternância entre Frente e Costas.
- [x] Consolidação na barra lateral direita da interface principal em `index.html` e remoção do console pop-up `vtt_console.html`.

### Sprint 6: Lightbox e Visualização Ampliada do Retrato [CONCLUÍDO]
- [x] Integração de um botão dourado de Zoom ("Ampliar Retrato") habilitado somente se houver avatar carregado.
- [x] Desenvolvimento de uma interface modal de visualização ampliada (Lightbox) estilo cinema RPG, com desfoque de fundo (`backdrop-filter: blur(12px)`) e bordas douradas.
- [x] Controles de visualização de Frente / Costas integrados no próprio visualizador ampliado para alternar imagens do herói sem precisar fechar o zoom.
- [x] Exibição integrada e elegante da lista de cicatrizes ativas registradas especificamente para o lado selecionado (Frente ou Costas) sob o título "Crônicas do Corpo".
- [x] Interatividade avançada: fechamento via clique fora do modal, tecla `Escape` e efeitos de transição suaves por CSS.
- [x] Layout livre de rolagem externa: redimensionado para `1040px` de largura e `82vh` de altura, confinando scrollbar exclusivamente na lista lateral.
- [x] Câmera de Foco Interativa: ao clicar em qualquer cicatriz da lista, a imagem do avatar aplica zoom e translada (`transform-origin`) automaticamente para focar no ferimento (`Rosto`, `Peito`, `Ombro`, `Braços`, etc.).
- [x] Auto-Rotação de Foco: se o jogador clicar em uma cicatriz nas costas estando na visão frontal (ou vice-versa), o visualizador gira automaticamente o herói para o lado correto antes de focar a câmera no ferimento.
- [x] Reset de Câmera: clicar em qualquer local da imagem reverte suavemente o zoom para a visão de corpo inteiro.

### Sprint 7: Regras de Permanência, Regeneração Unificada e Itens Dinâmicos [CONCLUÍDO]
- [x] **Regras de Cicatrizes e Permanência (D&D 5e)**: Classificação de cicatrizes e ferimentos em três níveis de gravidade: *Mutilação* (membros perdidos, olhos arrancados - permanente), *Cicatriz Grave* (fraturas, queimaduras severas - persistente) e *Ferimento Leve* (cortes superficiais, arranhões - curável por poção).
- [x] **Badges Condicionais de Gravidade**: Badges estilizados e ícones adicionados no visualizador e nas Crônicas do Corpo identificando a severidade de cada cicatriz.
- [x] **Pipeline de Regeneração Unificado**: Em vez de aplicar alterações destrutivas cumulativas sobre a imagem anterior (causando degradação visual rápida), o sistema sempre reconstrói o avatar a partir das imagens limpas originais (`avatarFrontClean` / `avatarBackClean`), combinando todas as cicatrizes remanescentes e equipamentos ativos.
- [x] **Mapeamento Dinâmico de Equipamento por IA**: Integration automática dos itens equipados nos slots *Mão Principal*, *Armadura* e *Item Especial* (do compêndio ou upload manual) na descrição visual enviada à API do Imagen.
- [x] **Cura Integrada de Ferimentos Leves (`healMinorScars`)**: Consumo de poções de cura ou recebimento de cura mecânica remove automaticamente todos os ferimentos classificados como "Leve" do estado do herói e aciona a regeneração visual sem as marcas curadas.
- [x] **Resolução do Clique de Zoom e Abas Internas**: Corrigido bug onde os event listeners de clique nas cicatrizes (tanto no painel lateral das Crônicas do Corpo quanto na lista interna do modal Zoom), abas Frente/Costas e clique para resetar a câmera haviam sido perdidos, reabilitando a interatividade completa de foco e rotação de câmera.

### Sprint 8: Reformulação Visual (UI/UX) - Estética de RPG Imersiva [CONCLUÍDO]
- [x] **Tema Obsidian Dark com Textura**: Criação de um visual gótico e misterioso aplicando um padrão SVG inline de ruído fractal sobreposto a gradientes radiais profundos no plano de fundo.
- [x] **Barras de Rolagem Customizadas**: Substituição das barras de rolagem nativas do navegador por barras finas, elegantes e com brilho dourado em todos os painéis e contêineres de chat.
- [x] **Ficha do Personagem Organizada por Abas**: Restruturação da barra lateral direita em 3 abas principais (`Status`, `Itens` e `Compêndio`), eliminando a necessidade de rolagem vertical exaustiva e suavizando com efeitos fade-in.
- [x] **Dados Rúnicos Tridimensionais**: Modelagem dos botões de rolagem de dados em formatos poligonais autênticos (d4, d6, d8, d10, d12, d20) usando CSS `clip-path`, com efeitos de brilho/glow ao passar o mouse e animação física de rotação (shake/spin) ao rolar.
- [x] **Mensagens de Chat Estilizadas**: Layout de balões de mensagens com cantos ornamentados a ouro para narrativas do Mestre de IA, e sombras mágicas roxas para as falas do Jogador.

### Sprint 9: Isolamento de Ambiente e Preparação de Git [CONCLUÍDO]
- [x] **Isolamento de Credenciais**: Criação do arquivo `.env.example` para mapeamento de variáveis do Supabase (`SUPABASE_URL`, `SUPABASE_KEY`).
- [x] **Configuração de Git Ignore**: Criação do arquivo `.gitignore` isolando explicitamente as pastas de dependências, chaves privadas e logs locais.
- [x] **Inicialização do Repositório**: Inicialização do repositório Git e criação do primeiro commit seguro.





