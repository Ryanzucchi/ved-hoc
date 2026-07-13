<div align="center">
  <h1>✨ VisualFX Plugin</h1>
  <p><b>Personalização Visual Avançada e Integração Hyprland para o Shell Noctalia</b></p>
  <p><i>Versão 0.1.0</i></p>
</div>

---

## 📖 Descrição

O **VisualFX** é um plugin de alto desempenho desenvolvido para o shell **Noctalia**, desenhado para elevar a experiência visual do seu ambiente de trabalho. Com uma interface de controle modular e integrações profundas, ele permite a customização completa do desktop, desde a opacidade e layout de janelas até a injeção de shaders personalizados em tempo real através do **Vitral Engine**.

Desenvolvido com foco na estabilidade e segurança, o VisualFX manipula as configurações do Hyprland de forma inteligente via abordagem `Lua-first`, garantindo que suas configurações originais sejam preservadas enquanto aplica efeitos visuais impressionantes de forma totalmente dinâmica.

---

## 🚀 Funcionalidades Principais

- 🎛️ **Painel de Controle Modular:** Uma interface rica baseada em abas para gerenciar configurações do Noctalia, Layouts de Janelas, Efeitos, Opacidade e Terminal.
- ⚡ **Vitral Engine (Shaders):** Motor avançado de shaders (`screen_shader` e Hypr-DarkWindow) com suporte a renderização customizada por janela.
- 🌉 **Integração Hyprland (Lua-first):** Motor Python (`bridge.py`) que sincroniza configurações dinamicamente, gerando módulos isolados como `visualfx.lua` sem substituir o `hyprland.lua` ou `hyprland.conf` principal do usuário.
- 🎯 **Widget de Barra Interativo:** Ponto de acesso rápido e elegante diretamente integrado à barra de tarefas do Noctalia.
- 🔄 **Sincronização Otimizada (Debounced):** Performance de alto nível no `Panel.qml` para agrupar e processar mudanças rápidas de interface (como arraste de sliders) antes de acionar a engine, economizando recursos do sistema.

---

## 🏗️ Arquitetura do Sistema

A arquitetura do VisualFX foi projetada em três camadas independentes que garantem fluidez e extrema modularidade:

1. **Camada de Interface (Frontend - QML):**
   - Responsável por toda a interação com o usuário (`Panel.qml`, `BarWidget.qml`, `Settings.qml`).
   - Implementa técnicas de *debouncing* para otimizar o fluxo de dados em interações contínuas.

2. **Camada de Processamento (Middleware - Bridge Python):**
   - O `bridge.py` atua como o maestro do sistema.
   - Traduz as requisições visuais do QML em lógicas complexas e comandos seguros direcionados ao Window Manager.

3. **Camada de Renderização (Backend - Hyprland/Vitral Engine):**
   - Geração dinâmica de configurações (`.lua` e legado `.conf`).
   - Injeção em tempo real de parâmetros visuais e compilação de matrizes de shaders da pasta `shaders/`.

```mermaid
graph TD
    A[Interface de Usuário QML] -->|Configurações & Sliders Debounced| B(Bridge Engine Python)
    B -->|Gera visualfx.lua| C{Hyprland WM}
    B -->|Carrega Shaders| D[Vitral Engine]
    C -->|Renderiza Layouts e Janelas| E[Desktop VisualFX]
    D -->|Aplica Filtros e Efeitos| E
```

---

## 📂 Estrutura de Arquivos

| Arquivo/Diretório | Descrição |
| :--- | :--- |
| 📄 `manifest.json` | Definições vitais, pontos de entrada do plugin e configurações padrão (default metadata). |
| 🖼️ `BarWidget.qml` | Componente visual fixo, perfeitamente integrado à barra superior. |
| ⚙️ `Settings.qml` | Contêiner unificado para as preferências principais. |
| 🎛️ `Panel.qml` | O coração visual: painel estendido com todos os controles de customização. |
| 🐍 `bridge.py` | Motor de comunicação e sincronização assíncrona. |
| 📜 `bridge.sh` | Fallback de compatibilidade (script shell legado). |
| 📁 `shaders/` | Repositório local de shaders GLSL utilizados pelo Vitral Engine. |
| 📁 `ui/` | Componentes QML secundários e assets de design. |

---

## 🗺️ Roadmap e Próximos Passos

- [x] Bar Widget clicável com design responsivo.
- [x] Integração *state-of-the-art* com Hyprland Lua via módulo `visualfx.lua`.
- [x] Motor de proteção contra sobrescrita de configurações essenciais do sistema.
- [ ] Implementação de injeção visual em tempo real no próprio Noctalia (Dynamic Border Radius & UI Scale).
- [ ] Expansão da biblioteca nativa de Shaders.

---
<div align="center">
  <p>Construído para <b>Noctalia</b> | Desenvolvido por Zucchi</p>
</div>
