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
LINHAS 21–60  → O CÉREBRO (a lógica)
   • 22–23  → MEMÓRIA (useState)
   • 25–27  → AO ABRIR (useEffect)
   • 29–58  → AÇÕES (funções: adicionar, alternar, remover)
   • 60     → CÁLCULO (quantas pendentes)
LINHAS 62+    → A TELA (o `return` com JSX)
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

## ▶️ Como continuar em outro computador

```bash
# 1. Baixar o projeto
git clone https://github.com/giordanobruno2/notas-app.git
cd notas-app

# 2. Instalar as dependências (precisa ter o Node.js instalado)
npm install

# 3. Rodar
npx expo start
```

- No **celular**: app **Expo Go** → escanear o QR code (mesmo Wi-Fi do PC).
- No **emulador Android**: rodar `npx expo start --localhost --android`.

### Ferramentas usadas
- **VS Code** + extensões: **Expo Tools**, **Prettier**, **Error Lens**
- **Node.js** (v24)

---

## 🌀 O ciclo de estudo (o mais importante!)

```
prever  →  editar  →  salvar (Ctrl+S)  →  observar no emulador  →  confirmar
```

Não decore: **entenda, teste e consulte a documentação** (`react.dev`, `docs.expo.dev`).
