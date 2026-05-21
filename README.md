# VisualFX Plugin v0.1.0 - Documentação Técnica

## Status Atual do Projeto
O plugin `visualfx` está em desenvolvimento para o shell Noctalia, com o objetivo de fornecer customização visual profunda tanto para a interface do shell quanto para o gerenciador de janelas Hyprland.

### Funcionalidades Implementadas:
1. **Bar Widget:** Um widget funcional que aparece na barra de tarefas do Noctalia, seguindo as especificações oficiais.
2. **Sistema de Configurações:** Interface inicial para controle de brilho, velocidade de animação e modo arco-íris.
3. **Integração Básica:** O plugin é reconhecido e carregado pelo Noctalia Registry.
4. **Vitral Engine:** `Panel.qml` sincroniza a UI modular com `bridge.py`, que gera shader ativo e escreve somente o arquivo isolado `~/.config/hypr/conf/visualfx.lua`.

### Estrutura de Arquivos:
- `manifest.json`: Define os pontos de entrada (`barWidget`, `settings`, `panel`).
- `BarWidget.qml`: Componente visual da barra de tarefas.
- `Settings.qml`: Wrapper para a interface modular principal.
- `Panel.qml`: Painel estendido para controles avançados.
- `bridge.py`: Motor ativo de sincronização segura com Hyprland.
- `bridge.sh`: Compatibilidade legada sem edição direta dos arquivos nativos do Hyprland.

### Próximos Objetivos:
- [x] Bar Widget clicável para abrir o painel de controle.
- [ ] Implementar injeção de estilo real no Noctalia (Border Radius, UI Scale).
- [x] Integrar com o Hyprland Lua via arquivo isolado `~/.config/hypr/conf/visualfx.lua`.
- [ ] Criar Shaders customizados na pasta `shaders/`.

### Notas de Pesquisa:
- O Noctalia utiliza um objeto `Style` global para gerenciar dimensões e cores.
- O Hyprland agora utiliza configuração em Lua em `~/.config/hypr/conf/`.
- O script `bridge.sh` é legado; o motor oficial é `bridge.py`.
