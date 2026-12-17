import { useEffect, useState } from "react";
import {
  FlatList,
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
} from "react-native";
import AsyncStorage from "@react-native-async-storage/async-storage";
import { StatusBar } from "expo-status-bar";

type Nota = {
  id: string;
  texto: string;
  feita: boolean;
};

const CHAVE_STORAGE = "@notas-app:notas";

export default function App() {
  const [texto, setTexto] = useState("");
  const [notas, setNotas] = useState<Nota[]>([]);

  useEffect(() => {
    let ativo = true;

    (async () => {
      const salvo = await AsyncStorage.getItem(CHAVE_STORAGE);
      if (ativo && salvo) {
        setNotas(JSON.parse(salvo));
      }
    })();

    return () => {
      ativo = false;
    };
  }, []);

  async function salvarNotas(novas: Nota[]) {
    setNotas(novas);
    await AsyncStorage.setItem(CHAVE_STORAGE, JSON.stringify(novas));
  }

  function adicionarNota() {
    const limpo = texto.trim();
    if (!limpo) return;
    const nova: Nota = { id: String(Date.now()), texto: limpo, feita: false };
    salvarNotas([nova, ...notas]);
    setTexto("");
  }

  function alternarFeita(id: string) {
    const atualizadas = notas.map((n) =>
      n.id === id ? { ...n, feita: !n.feita } : n,
    );
    salvarNotas(atualizadas);
  }

  function removerNota(id: string) {
    salvarNotas(notas.filter((n) => n.id !== id));
  }

  const pendentes = notas.filter((n) => !n.feita).length;

  return (
    <View style={styles.container}>
      <StatusBar style="light" />

      <View style={styles.cabecalho}>
        <View style={styles.barra} />
        <Text style={styles.titulo}>Minhas Notas</Text>
        <Text style={styles.subtitulo}>
          {pendentes === 0
            ? "Tudo em dia 🎉"
            : `${pendentes} ${pendentes === 1 ? "pendente" : "pendentes"}`}
        </Text>
      </View>

      <View style={styles.linha}>
        <TextInput
          style={styles.input}
          placeholder="O que você precisa fazer?"
          placeholderTextColor="#64748b"
          value={texto}
          onChangeText={setTexto}
          onSubmitEditing={adicionarNota}
          returnKeyType="done"
        />
        <Pressable
          style={({ pressed }) => [
            styles.botao,
            pressed && styles.botaoPressionado,
          ]}
          onPress={adicionarNota}
        >
          <Text style={styles.botaoTexto}>+</Text>
        </Pressable>
      </View>

      <FlatList
        data={notas}
        keyExtractor={(item) => item.id}
        contentContainerStyle={styles.lista}
        ListEmptyComponent={
          <View style={styles.vazioBox}>
            <Text style={styles.vazioTitulo}>Nada por aqui ainda</Text>
            <Text style={styles.vazioTexto}>
              Adicione sua primeira nota acima 👆
            </Text>
          </View>
        }
        renderItem={({ item }) => (
          <ItemNota
            nota={item}
            aoAlternar={() => alternarFeita(item.id)}
            aoRemover={() => removerNota(item.id)}
          />
        )}
      />
    </View>
  );
}

type ItemNotaProps = {
  nota: Nota;
  aoAlternar: () => void;
  aoRemover: () => void;
};

function ItemNota({ nota, aoAlternar, aoRemover }: ItemNotaProps) {
  return (
    <View style={styles.item}>
      <Pressable onPress={aoAlternar} hitSlop={8}>
        <View style={[styles.check, nota.feita && styles.checkFeito]}>
          {nota.feita ? <Text style={styles.checkMark}>✓</Text> : null}
        </View>
      </Pressable>
      <Pressable style={styles.areaTexto} onPress={aoAlternar}>
        <Text style={[styles.itemTexto, nota.feita && styles.itemTextoFeito]}>
          {nota.texto}
        </Text>
      </Pressable>
      <Pressable onPress={aoRemover} hitSlop={10}>
        <Text style={styles.remover}>✕</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: "#0f172a",
    paddingTop: 72,
    paddingHorizontal: 20,
  },
  cabecalho: {
    marginBottom: 24,
  },
  barra: {
    width: 44,
    height: 5,
    borderRadius: 3,
    backgroundColor: "#10b981",
    marginBottom: 14,
  },
  titulo: {
    color: "#ffffff",
    fontSize: 34,
    fontWeight: "800",
    letterSpacing: -0.5,
  },
  subtitulo: {
    color: "#94a3b8",
    fontSize: 15,
    marginTop: 4,
  },
  linha: {
    flexDirection: "row",
    gap: 10,
    marginBottom: 24,
  },
  input: {
    flex: 1,
    backgroundColor: "#1e293b",
    borderRadius: 16,
    paddingHorizontal: 18,
    paddingVertical: 16,
    color: "#ffffff",
    fontSize: 16,
    borderWidth: 1,
    borderColor: "#334155",
  },
  botao: {
    backgroundColor: "#10b981",
    borderRadius: 16,
    width: 56,
    alignItems: "center",
    justifyContent: "center",
    shadowColor: "#10b981",
    shadowOpacity: 0.5,
    shadowRadius: 10,
    shadowOffset: { width: 0, height: 4 },
    elevation: 6,
  },
  botaoPressionado: {
    opacity: 0.75,
    transform: [{ scale: 0.96 }],
  },
  botaoTexto: {
    color: "#062e23",
    fontSize: 30,
    fontWeight: "800",
    lineHeight: 32,
  },
  lista: {
    gap: 12,
    paddingBottom: 40,
  },
  vazioBox: {
    alignItems: "center",
    marginTop: 60,
  },
  vazioTitulo: {
    color: "#ffffff",
    fontSize: 18,
    fontWeight: "600",
  },
  vazioTexto: {
    color: "#94a3b8",
    fontSize: 15,
    marginTop: 6,
  },
  item: {
    flexDirection: "row",
    alignItems: "center",
    backgroundColor: "#1e293b",
    borderRadius: 16,
    paddingVertical: 16,
    paddingHorizontal: 16,
    borderWidth: 1,
    borderColor: "#334155",
  },
  check: {
    width: 26,
    height: 26,
    borderRadius: 13,
    borderWidth: 2,
    borderColor: "#475569",
    alignItems: "center",
    justifyContent: "center",
    marginRight: 14,
  },
  checkFeito: {
    backgroundColor: "#10b981",
    borderColor: "#10b981",
  },
  checkMark: {
    color: "#062e23",
    fontSize: 15,
    fontWeight: "800",
  },
  areaTexto: {
    flex: 1,
  },
  itemTexto: {
    color: "#e2e8f0",
    fontSize: 16,
  },
  itemTextoFeito: {
    color: "#64748b",
    textDecorationLine: "line-through",
  },
  remover: {
    color: "#f87171",
    fontSize: 16,
    fontWeight: "700",
    paddingLeft: 12,
  },
});
