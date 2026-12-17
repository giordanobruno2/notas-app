# 📚 Notas de Estudo — React Native + Expo

Este arquivo é meu **guia de apoio** enquanto aprendo React Native com Expo.
Ele resume o que construí, os conceitos e os exercícios para praticar.

> Projeto: **notas-app** — um app de notas/tarefas.

---

## 🧠 O modelo mental: o arquivo tem 2 mundos + 1 memória

Um componente (como o `App`) tem sempre a mesma estrutura:

| Parte | O que é | Onde fica no código |
|---|---|---|
| **Interface** | O que o usuário **vê e toca** | Dentro do `return ( ... )` |
| **Lógica** | O que o app **faz** (as regras) | As funções, **antes** do `return` |
| **Estado** | A **memória** da tela | `useState(...)` |
| **Efeito** | Coisa que roda em **certo momento** (ex.: ao abrir) | `useEffect(...)` |

**Regra de ouro:** tudo **antes** do `return` é o *cérebro*; tudo **dentro** do `return` é a *tela*.

### Traduzindo pro mundo do MQL5

| No React | No MQL5 |
|---|---|
| Interface (o `return`) | O que aparece desenhado no gráfico/painel |
| Lógica (as funções) | O código do robô (as regras) |
| Estado (`useState`) | As variáveis globais do EA |
| Efeito (`useEffect`) | O `OnInit` (roda em certo momento) |

---

## 🗺️ Mapa do `App.tsx`

```
LINHAS 1–19   → CAIXA DE FERRAMENTAS (imports + tipos)
LINHAS 21–64  → O CÉREBRO (a lógica)
   • 22–23  → MEMÓRIA (useState)
   • 25–38  → AO ABRIR (useEffect: lê do AsyncStorage)
   • 40–62  → AÇÕES (funções: salvar, adicionar, alternar, remover)
   • 64     → CÁLCULO (quantas pendentes)
LINHAS 66+    → A TELA (o `return` com JSX)
STYLES        → o VISUAL (cores, tamanhos, espaçamentos)
```

---

## 🔑 Conceitos aprendidos

- **Componente** — uma "peça" que retorna o que aparece na tela (`App`, `ItemNota`).
- **JSX** — parece HTML, mas é JavaScript (dentro do `return`).
- **Props** — passar dados do componente pai para o filho (`App` → `ItemNota`).
- **`useState`** — a **memória** da tela. Devolve `[valor, funçãoQueMuda]`.
  - Mudou o estado → **a tela se redesenha sozinha**.
- **`useEffect`** — roda código em certo momento (o `[]` = "só ao abrir").
  - Se o efeito precisa **esperar** algo (ler do `AsyncStorage`), a função assíncrona
    fica **dentro** dele, e o `return` desliga tudo se a tela sair antes da resposta.
- **`FlatList`** — desenha uma lista a partir de um array.
- **`StyleSheet` / Flexbox** — o visual (em objetos JS, parecido com CSS).
- **`AsyncStorage`** — guarda dados no celular (sobrevive ao fechar o app).
- **TypeScript (`type`)** — descreve o formato dos dados (avisa erros antes de rodar).

### Estado vs Persistência

```
useState      → memória (some quando o app fecha)
AsyncStorage  → guarda no celular (sobrevive ao fechar)
```

---

## 🧪 Exercícios para praticar

Do mais fácil ao mais difícil:

1. 🟢 **Cores** — trocar as cores do tema (procure `styles` no fim do arquivo).
2. 🟢 **Valor inicial** — mudar `useState("")` para `useState("Estudar React")` e ver o input já preenchido.
3. 🟢 **Título** — mudar o texto do `<Text style={styles.titulo}>`.
4. 🟡 **Contador** — mostrar o total de notas, além das pendentes.
5. 🟡 **Botão "limpar tudo"** — apagar todas as notas.
6. 🟡 **Prioridade** — adicionar alta/baixa em cada nota.
7. 🔴 **Filtro** — mostrar Todas / Pendentes / Concluídas.

---

## 💻 Trabalhar nos dois computadores (PC de casa + laptop)

Os dois são **Windows** e usam o **emulador Android** (não o celular).
O código viaja pelo **GitHub**; o resto do ambiente é montado por um script.

### O ciclo do dia a dia

```bash
git pull                 # 1. SEMPRE começar baixando o que a outra máquina fez
npm run emulador         # 2. liga o emulador + abre o app (Fast Refresh)
#   ... editar -> Ctrl+S -> ver a mudança na hora ...
git add .
git commit -m "minha alteração"
git push                 # 3. SEMPRE terminar enviando
```

> **Regra de ouro:** `pull` antes de começar, `push` ao terminar.
> Se editar nas duas sem sincronizar, o Git vai pedir para resolver conflito.

### Montando o ambiente numa máquina nova (uma vez só)

Precisa de: **Node.js** (v20+), **Git** e **Android Studio** (com o *Android Virtual Device*).
Depois, com o projeto já clonado:

```bash
git clone https://github.com/giordanobruno2/notas-app.git
cd notas-app
npm run setup            # confere tudo, configura ANDROID_HOME/PATH e instala as deps
npm run emulador         # liga o emulador e abre o app
```

O `npm run setup` (`scripts/setup-ambiente.ps1`) é **idempotente** — pode rodar de novo
sem medo. Ele também aponta o que estiver faltando.

### Detalhes que valem saber

- **`ANDROID_HOME`**: sem essa variável o Expo não acha o emulador. O script configura
  (`%LOCALAPPDATA%\Android\Sdk`) e adiciona `platform-tools` (o `adb`) e `emulator` ao PATH.
- **Emulador (AVD)**: precisa existir um. No Android Studio:
  *More Actions → Virtual Device Manager → "+"* → escolha um **Pixel** e a imagem
  **Android 36 (Google Play, x86_64)**. Depois `emulator -list-avds` deve listar o nome.
- **Escolher qual emulador**: `npm run emulador -- -NomeAvd Medium_Phone_API_36.1`.
- **Só ligar o emulador**: `npm run emulador -- -SemExpo`.
- **Expo Go**: o CLI baixa e instala a versão certa no emulador automaticamente.
- **As notas (AsyncStorage) NÃO sincronizam**: elas ficam guardadas em cada dispositivo.
  O que sincroniza é só o **código**. Isso é o comportamento correto.
- **App preso em "Bundling ...%" ou "Reloading..."**: é o emulador não conseguindo
  alcançar o PC pela rede local (firewall/roteamento — bem comum no Windows). O
  `npm run emulador` já resolve sozinho: ele cria um túnel com
  `adb reverse tcp:8081 tcp:8081` e sobe o Expo com `--localhost`.
  Se você iniciar o Expo na mão, faça esses dois passos nessa ordem.
- **Fast Refresh parou de atualizar** (salvo o arquivo e a tela não muda): normalmente é
  o app com uma conexão antiga, de um servidor que já foi fechado. Recarregue:
  force o app a reabrir ou use o **Reload** no menu do Expo Go.
  Com o app carregado na sessão atual, o Ctrl+S atualiza na hora.
  (O `npm run emulador` já fecha e reabre o app por conta disso, então não deve
  acontecer logo de cara.)
- **"Port 8081 is being used by another process" / "Use port 8082 instead?"**:
  **nunca** aceite a 8082 — o túnel do adb aponta para a 8081, e mudar de porta
  quebra tudo. O `npm run emulador` já detecta esse Metro antigo e o encerra sozinho.
  Se você iniciar o Expo na mão e essa pergunta aparecer, responda `n` e feche a
  outra janela do Expo.
- **Usando o celular (Expo Go)**: aí não use `--localhost` (ele é só para o emulador).
  Rode `npm run android` ou `npx expo start` e escaneie o QR code, com celular e PC
  no mesmo Wi-Fi.

### Ferramentas usadas
- **VS Code** + extensões (já sugeridas em `.vscode/extensions.json`):
  **Expo Tools**, **Prettier**, **Error Lens**
- **Node.js** (v24) e **Git**
- **Android Studio** + emulador **Android 36**

---

## 🌀 O ciclo de estudo (o mais importante!)

```
prever  →  editar  →  salvar (Ctrl+S)  →  observar no emulador  →  confirmar
```

Não decore: **entenda, teste e consulte a documentação** (`react.dev`, `docs.expo.dev`).
